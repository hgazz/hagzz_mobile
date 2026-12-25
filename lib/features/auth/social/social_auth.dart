import 'dart:convert';
import 'dart:math';

import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:bookit/features/auth/model/local_model/cached_data_model/cached_data_model.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Client IDs from Google Cloud. They are public, not secrets. The Google
/// button stays hidden on a platform until its ID is filled in.
///
/// The iOS one also needs its reversed form in ios/Runner/Info.plist, and the
/// server lists the accepted IDs in GOOGLE_CLIENT_IDS.
abstract final class GoogleClientIds {
  static const ios = '';

  /// Android asks for a token on behalf of the "web" client.
  static const web = '';
}

enum SocialProvider {
  google('Google'),
  apple('Apple');

  const SocialProvider(this.label);

  final String label;
}

class SocialCredential {
  const SocialCredential({required this.idToken, this.nonce, this.name});

  final String idToken;
  final String? nonce;
  final String? name;
}

/// A Google or Apple account waiting for the player to confirm their phone.
class PendingLink {
  PendingLink({required this.provider, required this.token, this.name})
      : _created = DateTime.now();

  final SocialProvider provider;
  final String token;
  final String? name;
  final DateTime _created;

  // The server accepts it for an hour.
  bool get isExpired =>
      DateTime.now().difference(_created) > const Duration(minutes: 55);
}

class SocialSignInResult {
  const SocialSignInResult.signedIn(CachedDataModel this.account, this.language)
      : needsPhone = false;
  const SocialSignInResult.needsPhone()
      : account = null,
        language = null,
        needsPhone = true;

  final CachedDataModel? account;
  final String? language;
  final bool needsPhone;
}

class SocialSignInException implements Exception {
  const SocialSignInException([this.message]);

  /// Written by the server in the player's language, when there is one.
  final String? message;
}

class SocialAuth {
  SocialAuth({
    Future<SocialCredential?> Function(SocialProvider)? credential,
    Set<SocialProvider>? providers,
  })  : _credential = credential ?? _askProvider,
        _providers = providers;

  static SocialAuth instance = SocialAuth();

  /// Shown on the phone and register screens, so it is never linked silently.
  static final pending = ValueNotifier<PendingLink?>(null);

  static PendingLink? get activeLink {
    final link = pending.value;
    return link == null || link.isExpired ? null : link;
  }

  final Future<SocialCredential?> Function(SocialProvider) _credential;
  final Set<SocialProvider>? _providers;

  Set<SocialProvider> get providers =>
      _providers ??
      switch (defaultTargetPlatform) {
        TargetPlatform.iOS => {
            SocialProvider.apple,
            if (GoogleClientIds.ios.isNotEmpty) SocialProvider.google,
          },
        TargetPlatform.android => {
            if (GoogleClientIds.web.isNotEmpty) SocialProvider.google,
          },
        _ => const {},
      };

  /// Null when the player closes the Google or Apple sheet.
  Future<SocialSignInResult?> signIn(SocialProvider provider) async {
    try {
      final credential = await _credential(provider);
      if (credential == null) return null;
      final response =
          await DioHelper.postData(url: EndPoints.socialLogin, data: {
        'provider': provider.name,
        'id_token': credential.idToken,
        if (credential.nonce != null) 'nonce': credential.nonce,
        'fcm_token': await CachedVariables.fcmToken,
      });
      final body = response.data;
      if (response.statusCode != 200) {
        // Only these answers carry a message meant for the player.
        final written = const [401, 502].contains(response.statusCode);
        throw SocialSignInException(
            written && body is Map ? body['message'] as String? : null);
      }
      final data = body['data'];
      if (data['needs_phone'] == true) {
        pending.value = PendingLink(
          provider: provider,
          token: data['link_token'],
          name: credential.name ?? data['name'],
        );
        return const SocialSignInResult.needsPhone();
      }
      pending.value = null;
      return SocialSignInResult.signedIn(
        CachedDataModel(token: data['token'], userId: '${data['user']['id']}'),
        data['user']['language'],
      );
    } on SocialSignInException {
      rethrow;
    } catch (error) {
      debugPrint('Social sign-in failed: $error');
      throw const SocialSignInException();
    }
  }

  static Future<void>? _googleReady;

  static Future<SocialCredential?> _askProvider(SocialProvider provider) =>
      switch (provider) {
        SocialProvider.google => _askGoogle(),
        SocialProvider.apple => _askApple(),
      };

  static Future<SocialCredential?> _askGoogle() async {
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        clientId: isIos ? GoogleClientIds.ios : null,
        serverClientId: isIos ? null : GoogleClientIds.web,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw const SocialSignInException();
      return SocialCredential(idToken: token, name: account.displayName);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  static Future<SocialCredential?> _askApple() async {
    final random = Random.secure();
    final nonce =
        base64UrlEncode(List.generate(24, (_) => random.nextInt(256)));
    try {
      final account = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.fullName,
          AppleIDAuthorizationScopes.email,
        ],
        nonce: sha256.convert(utf8.encode(nonce)).toString(),
      );
      final token = account.identityToken;
      if (token == null) throw const SocialSignInException();
      // Apple shares the name only the first time.
      final name = [account.givenName, account.familyName]
          .whereType<String>()
          .join(' ')
          .trim();
      return SocialCredential(
          idToken: token, nonce: nonce, name: name.isEmpty ? null : name);
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }
}
