import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/auth/social/account_language.dart';
import 'package:bookit/features/profile/view_model/profile_cubit/profile_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late BuildContext context;
  late List<Object?> sent;
  late int status;

  Future<void> start(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (_) async => null);
    await CacheHelper.init();
    sent = [];
    status = 200;
    DioHelper.init();
    DioHelper.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(onRequest: (options, handler) {
        sent.add(options.data);
        handler.resolve(Response(
            requestOptions: options,
            statusCode: status,
            data: {'message': ''}));
      }));
    CachedVariables.token = 'token';
    CachedVariables.lang = 'en';
    await tester.pumpWidget(BlocProvider(
        create: (_) => ProfileCubit(),
        child: Builder(builder: (c) {
          context = c;
          return const SizedBox();
        })));
  }

  tearDown(() {
    pickedLanguage = null;
    CachedVariables.token = null;
    CachedVariables.lang = null;
  });

  testWidgets('the language picked before signing in is kept and saved',
      (tester) async {
    await start(tester);
    pickedLanguage = 'en';
    await tester.runAsync(() async {
      await applyAccountLanguage(context, 'ar');
      expect(CachedVariables.lang, 'en');
      await syncAccountLanguage(context, 'ar');
    });
    expect(CachedVariables.lang, 'en');
    expect(sent, [
      {'lang': 'en'}
    ]);
    expect(pickedLanguage, isNull);
  });

  testWidgets('it is tried again when saving fails', (tester) async {
    await start(tester);
    pickedLanguage = 'en';
    status = 500;
    await tester.runAsync(() => syncAccountLanguage(context, 'ar'));
    expect(CachedVariables.lang, 'en');
    expect(pickedLanguage, 'en');
  });

  testWidgets('without a pick the account language is followed',
      (tester) async {
    await start(tester);
    await tester.runAsync(() => syncAccountLanguage(context, 'ar'));
    expect(CachedVariables.lang, 'ar');
    expect(sent, isEmpty);
  });
}
