import 'package:bookit/core/design/formats.dart';
import 'package:bookit/features/session/view_model/session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Geidea's card page. However the player leaves it, the server is asked
/// whether the money arrived: what the page says is never trusted.
class GeideaPaymentScreen extends StatefulWidget {
  const GeideaPaymentScreen(
      {super.key, required this.payment, required this.cubit});

  final GeideaPayment payment;
  final SessionCubit cubit;

  /// Where Geidea sends the player when the payment is over.
  static bool isReturn(String url) =>
      Uri.tryParse(url)?.path.endsWith('/geidea/return') ?? false;

  @override
  State<GeideaPaymentScreen> createState() => _GeideaPaymentScreenState();
}

class _GeideaPaymentScreenState extends State<GeideaPaymentScreen> {
  bool _checking = false;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          if (!GeideaPaymentScreen.isReturn(request.url)) {
            return NavigationDecision.navigate;
          }
          _finish(attempts: 6);
          return NavigationDecision.prevent;
        },
        // Android does not ask about pages reached by a submitted form.
        onPageStarted: (url) {
          if (GeideaPaymentScreen.isReturn(url)) _finish(attempts: 6);
        },
      ))
      ..loadRequest(Uri.parse(widget.payment.url));
  }

  Future<void> _finish({required int attempts}) async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await widget.cubit
        .confirmGeideaPayment(widget.payment.reference, attempts: attempts);
    if (mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish(attempts: 2);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.t('payment')),
          leading: CloseButton(onPressed: () => _finish(attempts: 2)),
        ),
        body: _checking
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(context.t('pay.checking')),
                  ],
                ),
              )
            : WebViewWidget(controller: _controller),
      ),
    );
  }
}
