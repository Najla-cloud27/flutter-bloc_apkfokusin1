import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio;

  AuthService({Dio? dio}) : _dio = dio ?? Dio();

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      'http://fokusin.najlahaura.my.id/api/register',
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      'http://fokusin.najlahaura.my.id/api/login',
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }
}
