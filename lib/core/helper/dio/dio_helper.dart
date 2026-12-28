import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_keys.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioHelper {
  static late Dio dio;

  /// Called once when the server no longer accepts the saved sign-in.
  static void Function()? onSessionExpired;

  static Future<void> forgetSession() async {
    CachedVariables.token = null;
    CachedVariables.userId = null;
    await CacheHelper.deleteData(key: CachedKeys.token);
    await CacheHelper.deleteData(key: CachedKeys.userId);
  }

  static Future<bool?>? _renewal;
  static String? _replacedToken;

  /// Exchanges the saved token for a new one. True: done. False: the server
  /// refused it. Null: the server could not answer, so nothing is known.
  static Future<bool?> _renew(String token) async {
    try {
      final response = await dio.post(EndPoints.refreshToken,
          options: Options(headers: {'Authorization': 'Bearer $token'}));
      final status = response.statusCode ?? 500;
      if (status >= 500 || status == 429) return null;
      final body = response.data;
      final renewed =
          body is Map && body['data'] is Map ? body['data']['token'] : null;
      if (status != 200 || renewed is! String) return false;
      // The player may have signed out meanwhile.
      if (CachedVariables.token != token) return null;
      _replacedToken = token;
      CachedVariables.token = renewed;
      await CacheHelper.setData(key: CachedKeys.token, value: renewed);
      return true;
    } on DioException {
      return null;
    }
  }

  static Future<void> _checkSession(
      Response response, ResponseInterceptorHandler handler) async {
    final request = response.requestOptions;
    final token = CachedVariables.token;
    final sent = '${request.headers['Authorization']}';
    if (response.statusCode != 401 ||
        token == null ||
        request.path == EndPoints.refreshToken) {
      return handler.next(response);
    }
    final current = sent.endsWith(token);
    if (request.path == EndPoints.logout) {
      if (current) await forgetSession();
      return handler.next(response);
    }
    final retried = request.extra['retried'] == true;
    bool? renewed;
    if (current && !retried) {
      // Parallel requests share one renewal.
      renewed = await (_renewal ??=
          _renew(token).whenComplete(() => _renewal = null));
    } else if (!retried && _replacedToken != null) {
      // Sent just before the token was renewed.
      if (sent.endsWith(_replacedToken!)) renewed = true;
    }
    final fresh = CachedVariables.token;
    if (renewed == true && fresh != null) {
      try {
        final data = request.data;
        return handler.resolve(await dio.fetch(request.copyWith(
          data: data is FormData ? data.clone() : data,
          headers: {...request.headers, 'Authorization': 'Bearer $fresh'},
          extra: {...request.extra, 'retried': true},
        )));
      } on DioException catch (error) {
        return handler.reject(error);
      }
    }
    // Only the sign-in in use counts, so parallel requests report it once.
    if ((renewed == false || retried) &&
        CachedVariables.token == token &&
        current) {
      await forgetSession();
      onSessionExpired?.call();
    }
    handler.next(response);
  }

  /// These carry sign-in codes and tokens, so they are never logged.
  static const _private = {
    EndPoints.login,
    EndPoints.register,
    EndPoints.verifyCode,
    EndPoints.socialLogin,
    EndPoints.refreshToken,
  };

  static init() {
    dio = Dio(BaseOptions(
      baseUrl: EndPoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      receiveDataWhenStatusError: true,
      followRedirects: false,
      validateStatus: (status) => true,
    ));
    dio.interceptors.add(InterceptorsWrapper(onResponse: _checkSession));
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(
          // Headers hold the player's token.
          requestHeader: false,
          filter: (options, _) => !_private.contains(options.path),
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90));
    }
  }

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
    String? lang,
    String? token,
  }) async {
    try {
      dio.options.headers = {
        if (token != null) 'Authorization': 'Bearer $token',
        "Accept": "application/json",
        "lang": lang ?? CachedVariables.lang ?? 'ar',
        if (token != null) 'fcm-token': await CachedVariables.fcmToken
      };
      return await dio.get(url,
          queryParameters: query,
          options: Options(
            validateStatus: (_) => true,
            contentType: Headers.jsonContentType,
            responseType: ResponseType.json,
          ));
    } catch (error) {
      rethrow;
    }
  }

  static Future<Response> postData(
      {required String url,
      Map<String, dynamic>? query,
      dynamic data,
      String? lang,
      String? token,
      Map<String, dynamic>? headers,
      CancelToken? cancelToken}) async {
    try {
      dio.options.headers = headers ??
          {
            if (token != null) 'Authorization': 'Bearer $token',
            "lang": lang ?? CachedVariables.lang ?? 'ar',
            if (token != null) 'fcm-token': await CachedVariables.fcmToken,
            "Accept": "application/json",
            "Content-Type": "application/json",
          };
      return await dio.post(url,
          queryParameters: query,
          data: data,
          cancelToken: cancelToken,
          options: Options(
            validateStatus: (_) => true,
            contentType: Headers.jsonContentType,
            responseType: ResponseType.json,
          ));
    } catch (error) {
      rethrow;
    }
  }

  static Future<Response> putData({
    required String url,
    dynamic? data,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    try {
      dio.options.headers = {
        'Authorization': 'Bearer $token',
      };
      Response response = await dio.put(
        url,
        data: data,
        queryParameters: query,
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  static Future<Response> deleteData({
    required String url,
    Map<String, dynamic>? query,
    dynamic data,
    String? token,
  }) async {
    try {
      dio.options.headers = {
        'Authorization': '$token',
        "Accept": "application/json",
        "Content-Type": "application/json",
      };
      final response =
          await dio.delete(url, queryParameters: query, data: data);

      return response;
    } catch (error) {
      rethrow;
    }
  }
}
