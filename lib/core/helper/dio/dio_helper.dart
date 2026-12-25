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

  static Future<void> _checkSession(
      Response response, ResponseInterceptorHandler handler) async {
    final token = CachedVariables.token;
    final sent = response.requestOptions.headers['Authorization'];
    // Only the sign-in in use counts, so parallel requests report it once.
    if (response.statusCode == 401 &&
        token != null &&
        '$sent'.endsWith(token)) {
      await forgetSession();
      if (response.requestOptions.path != EndPoints.logout) {
        onSessionExpired?.call();
      }
    }
    handler.next(response);
  }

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
          requestHeader: true,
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
