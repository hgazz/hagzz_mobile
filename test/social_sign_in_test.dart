import 'dart:io';

import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/auth/social/social_auth.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [status] and [body] and keeps what was sent.
class _Server extends Interceptor {
  _Server(this.status, this.body);

  final int status;
  final Object body;
  Map? sent;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    sent = options.data as Map;
    handler.resolve(
        Response(requestOptions: options, statusCode: status, data: body));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _Server serve(int status, Object body) {
    final server = _Server(status, body);
    DioHelper.init();
    DioHelper.dio.interceptors
      ..clear()
      ..add(server);
    return server;
  }

  SocialAuth auth([SocialCredential? credential]) =>
      SocialAuth(credential: (_) async => credential);

  setUp(() {
    SocialAuth.pending.value = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (_) async => null);
  });

  const apple = SocialCredential(idToken: 'id', nonce: 'n', name: 'Sara');

  test('a new account waits for the phone number', () async {
    final server = serve(200, {
      'data': {'needs_phone': true, 'link_token': 'link', 'name': null}
    });
    final result = await auth(apple).signIn(SocialProvider.apple);
    expect(result!.needsPhone, isTrue);
    expect(SocialAuth.activeLink!.token, 'link');
    expect(SocialAuth.activeLink!.name, 'Sara');
    expect(server.sent!['provider'], 'apple');
    expect(server.sent!['nonce'], 'n');
  });

  test('a linked account signs in directly', () async {
    serve(200, {
      'data': {
        'token': 'jwt',
        'user': {'id': 7, 'language': 'en'}
      }
    });
    final result = await auth(apple).signIn(SocialProvider.apple);
    expect(result!.account!.token, 'jwt');
    expect(result.account!.userId, '7');
    expect(SocialAuth.activeLink, isNull);
  });

  test('closing the sheet is not an error', () async {
    serve(500, '');
    expect(await auth().signIn(SocialProvider.google), isNull);
  });

  test('only messages meant for the player are kept', () async {
    Future<String?> message(int status, Object body) async {
      serve(status, body);
      try {
        await auth(apple).signIn(SocialProvider.apple);
      } on SocialSignInException catch (error) {
        return error.message;
      }
      fail('Expected an error');
    }

    expect(await message(401, {'message': 'حاول'}), 'حاول');
    expect(await message(404, {'message': 'error 404'}), isNull);
    expect(await message(500, '<html>'), isNull);
  });

  test('the Google client ID comes with its return address', () {
    if (GoogleClientIds.ios.isEmpty) return;
    final reversed = GoogleClientIds.ios.split('.').reversed.join('.');
    expect(File('ios/Runner/Info.plist').readAsStringSync(),
        contains('<string>$reversed</string>'));
  });
}
