import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/features/auth/view_model/auth_cubit/auth_cubit.dart';
import 'package:bookit/features/profile/view/widgets/delete_account/delete_account.dart';
import 'package:bookit/features/profile/view/widgets/delete_account_validation_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('one tap on delete account asks before deleting', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await EasyLocalization.ensureInitialized();
      await tester.pumpWidget(EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/lang',
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          child: BlocProvider(
            create: (_) => AuthCubit(),
            child: Builder(
              builder: (context) => MaterialApp(
                theme: buildAppTheme(),
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: const Scaffold(body: DeleteAccountWidget()),
              ),
            ),
          ),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();
    expect(
        find.byType(DeleteAccountAndSignOutValidationWidget), findsOneWidget);
    expect(find.text('Yes, Delete'), findsOneWidget);
  });
}
