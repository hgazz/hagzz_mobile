import 'package:bookit/features/session/view/payment_web_view_screen/geidea_payment_screen.dart';
import 'package:bookit/features/session/view_model/session_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// The card page is a native view, so tests stand in for it.
class _FakeWebView extends WebViewPlatform {
  _Navigation? navigation;
  Uri? opened;

  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      _Controller(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      navigation = _Navigation(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _View(params);
}

class _Controller extends PlatformWebViewController {
  _Controller(super.params, this.platform) : super.implementation();
  final _FakeWebView platform;
  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}
  @override
  Future<void> loadRequest(LoadRequestParams params) async =>
      platform.opened = params.uri;
}

class _Navigation extends PlatformNavigationDelegate {
  _Navigation(super.params) : super.implementation();
  late NavigationRequestCallback ask;
  @override
  Future<void> setOnNavigationRequest(
          NavigationRequestCallback onRequest) async =>
      ask = onRequest;
  late PageEventCallback started;
  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async =>
      started = onPageStarted;
}

class _View extends PlatformWebViewWidget {
  _View(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const Text('card page');
}

class _Cubit extends SessionCubit {
  int asked = 0;
  @override
  Future<GeideaResult> confirmGeideaPayment(String reference,
      {int attempts = 5, Duration wait = const Duration(seconds: 2)}) async {
    asked++;
    await Future.delayed(const Duration(milliseconds: 10));
    return GeideaResult.paid;
  }
}

class _NoTexts extends AssetLoader {
  const _NoTexts();
  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async => {};
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  late _FakeWebView web;
  late _Cubit cubit;
  GeideaResult? result;

  Future<void> open(WidgetTester tester) async {
    result = null;
    cubit = _Cubit();
    WebViewPlatform.instance = web = _FakeWebView();
    await tester.pumpWidget(EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'unused',
        assetLoader: const _NoTexts(),
        child: Builder(
            builder: (context) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: Builder(
                    builder: (context) => TextButton(
                        onPressed: () async => result =
                            await Navigator.of(context).push<GeideaResult>(
                                MaterialPageRoute(
                                    builder: (_) => GeideaPaymentScreen(
                                        payment: const GeideaPayment(
                                            'r', 'https://pay/x'),
                                        cubit: cubit))),
                        child: const Text('open')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(web.opened.toString(), 'https://pay/x');
    expect(find.text('card page'), findsOneWidget);
  }

  NavigationRequest to(String url) =>
      NavigationRequest(url: url, isMainFrame: true);

  testWidgets('a return page Android never asked about is still noticed',
      (tester) async {
    await open(tester);
    web.navigation!.started('https://bank.example/otp');
    expect(cubit.asked, 0);
    web.navigation!.started('https://api/api/geidea/return?x=1');
    web.navigation!.started('https://api/api/geidea/return?x=1');
    await tester.pumpAndSettle();
    expect(cubit.asked, 1);
    expect(result, GeideaResult.paid);
  });

  testWidgets('the bank pages open, the return page asks the server once',
      (tester) async {
    await open(tester);
    expect(await web.navigation!.ask(to('https://bank.example/otp')),
        NavigationDecision.navigate);
    expect(cubit.asked, 0);
    for (var i = 0; i < 2; i++) {
      expect(await web.navigation!.ask(to('https://api/api/geidea/return?x=1')),
          NavigationDecision.prevent);
    }
    await tester.pump();
    expect(find.text('card page'), findsNothing);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect((result, cubit.asked), (GeideaResult.paid, 1));
  });

  for (final close in ['button', 'back']) {
    testWidgets('leaving with the $close still asks the server',
        (tester) async {
      await open(tester);
      close == 'button'
          ? await tester.tap(find.byType(CloseButton))
          : await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
      expect((result, cubit.asked), (GeideaResult.paid, 1));
    });
  }
}
