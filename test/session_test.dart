import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/auth/view_model/auth_cubit/auth_cubit.dart';
import 'package:bookit/features/auth/view_model/auth_cubit/auth_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status);

  /// Null: the server cannot be reached.
  final int? status;

  @override
  Future<ResponseBody> fetch(options, _, __) async {
    if (status == null) throw const FormatException('offline');
    return ResponseBody.fromString('{"status":$status}', status!, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType]
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var expired = 0;

  void serve(int? status) {
    DioHelper.init();
    DioHelper.dio.httpClientAdapter = _Adapter(status);
  }

  setUpAll(CacheHelper.init);

  setUp(() {
    expired = 0;
    DioHelper.onSessionExpired = () => expired++;
    CachedVariables.token = 'old';
    CachedVariables.fcmToken = 'device';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (_) async => null);
  });

  test('an ended session is forgotten and reported once', () async {
    serve(401);
    await Future.wait([
      DioHelper.getData(url: 'a', token: 'old'),
      DioHelper.getData(url: 'b', token: 'old'),
    ]);
    expect(CachedVariables.token, isNull);
    expect(expired, 1);
  });

  test('other answers keep the player signed in', () async {
    serve(500);
    await DioHelper.getData(url: 'a', token: 'old');
    serve(401);
    await DioHelper.postData(url: 'social-login', data: {});
    expect(CachedVariables.token, 'old');
    expect(expired, 0);
  });

  for (final status in [200, 401, null]) {
    test('signing out works when the server answers $status', () async {
      serve(status);
      final cubit = AuthCubit();
      await cubit.logout();
      expect(cubit.state, isA<LogoutSuccessState>());
      expect(CachedVariables.token, isNull);
      expect(expired, 0);
    });
  }
}
