import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  late final Dio dio;
  static ApiClient? _instance;

  ApiClient._() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://fokusin.najlahaura.my.id',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          debugPrint('[API] ${options.method} ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            '[API] ${response.statusCode} ${response.requestOptions.path}',
          );
          handler.next(response);
        },
        onError: (error, handler) async {
          debugPrint(
            '[API] ERROR ${error.response?.statusCode} ${error.requestOptions.path}: ${error.message}',
          );
          if (error.response?.statusCode == 401) {
            await clearAuth();
            final isGetRequest = error.requestOptions.method == 'GET';
            final hasIdInPath = RegExp(
              r'/\d+$',
            ).hasMatch(error.requestOptions.path);
            if (isGetRequest && !hasIdInPath) {
              handler.resolve(
                Response(
                  requestOptions: error.requestOptions,
                  statusCode: 200,
                  data: <String, dynamic>{'data': <dynamic>[]},
                ),
              );
            } else {
              handler.reject(
                DioException(
                  requestOptions: error.requestOptions,
                  message: 'Sesi berakhir',
                  type: DioExceptionType.unknown,
                ),
              );
            }
            return;
          }
          handler.next(error);
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (o) => debugPrint('[API] $o'),
        ),
      );
    }
  }

  static ApiClient get instance {
    _instance ??= ApiClient._();
    return _instance!;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
