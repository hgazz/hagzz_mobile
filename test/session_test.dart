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

/// Accepts only the new token, and hands it out for the old one.
class _Renewing implements HttpClientAdapter {
  int renewals = 0;
  int status = 200;
  String accepted = 'new';

  @override
  Future<ResponseBody> fetch(RequestOptions options, _, __) async {
    final sent = options.headers['Authorization'];
    var answer = sent == 'Bearer $accepted' ? 200 : 401;
    if (options.path == 'refresh-token') {
      renewals++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      answer = sent == 'Bearer old' ? status : 401;
    }
    return ResponseBody.fromString('{"data":{"token":"new"}}', answer,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType]
        });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var expired = 0;
  final saved = <String, String>{};

  void serve(int? status) {
    DioHelper.init();
    DioHelper.dio.httpClientAdapter = _Adapter(status);
  }

  setUpAll(CacheHelper.init);

  setUp(() {
    expired = 0;
    saved
      ..clear()
      ..['token'] = 'old';
    DioHelper.onSessionExpired = () => expired++;
    CachedVariables.token = 'old';
    CachedVariables.fcmToken = 'device';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (call) async {
      final arguments = call.arguments as Map;
      if (call.method == 'write') saved[arguments['key']] = arguments['value'];
      if (call.method == 'delete') saved.remove(arguments['key']);
      return null;
    });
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

  group('renewing', () {
    late _Renewing server;
    setUp(() {
      DioHelper.init();
      DioHelper.dio.httpClientAdapter = server = _Renewing();
    });

    test('an ended session is renewed once and the requests repeated',
        () async {
      final answers = await Future.wait([
        DioHelper.getData(url: 'a', token: 'old'),
        DioHelper.postData(url: 'b', token: 'old', data: {'x': 1}),
      ]);
      expect(answers.map((a) => a.statusCode), [200, 200]);
      expect(server.renewals, 1);
      expect(CachedVariables.token, 'new');
      expect(saved['token'], 'new');
      expect(expired, 0);
    });

    test('a late answer to the old token is repeated with the new one',
        () async {
      await DioHelper.getData(url: 'a', token: 'old');
      final late = await DioHelper.getData(url: 'b', token: 'old');
      expect(late.statusCode, 200);
      expect(server.renewals, 1);
    });

    test('a form is sent again whole', () async {
      final answer = await DioHelper.postData(
          url: 'form', token: 'old', data: FormData.fromMap({'name': 'x'}));
      expect(answer.statusCode, 200);
    });

    test('a server that cannot renew now does not sign the player out',
        () async {
      server.status = 503;
      final answer = await DioHelper.getData(url: 'a', token: 'old');
      expect(answer.statusCode, 401);
      expect(CachedVariables.token, 'old');
      expect(expired, 0);
    });

    test('a new token that is refused too ends the session', () async {
      server.accepted = 'other';
      await DioHelper.getData(url: 'a', token: 'old');
      expect(server.renewals, 1);
      expect(CachedVariables.token, isNull);
      expect(saved.containsKey('token'), isFalse);
      expect(expired, 1);
    });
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
