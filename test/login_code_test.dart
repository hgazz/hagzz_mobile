import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/auth/view_model/enter_phone_cubit/enter_phone_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<EnterPhoneState> login(int status) async {
    DioHelper.init();
    DioHelper.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(Response(
              requestOptions: options, statusCode: status, data: const {}))));
    CachedVariables.fcmToken = 'device';
    final cubit = EnterPhoneCubit();
    await cubit.login();
    return cubit.state;
  }

  test('a code that could not be sent is reported', () async {
    expect(await login(200), isA<LoginSuccessState>());
    expect(await login(400), isA<UserNotFoundState>());
    // The button used to stay loading for ever.
    expect(await login(502), isA<LoginErrorState>());
    expect(await login(429), isA<LoginErrorState>());
  });
}
