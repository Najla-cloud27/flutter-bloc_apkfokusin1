import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:fokusin_app1/core/network/api_client.dart';
import 'package:fokusin_app1/core/network/api_endpoints.dart';
import 'package:fokusin_app1/models/user_model.dart';

class AuthRepository {
  final ApiClient _client = ApiClient.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _client.dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final userData = data['user'] as Map<String, dynamic>;
    await _client.saveToken(token);
    await _client.saveUser(userData);
    return data;
  }

  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final response = await _client.dio.post(
      ApiEndpoints.googleLogin,
      data: {'id_token': idToken},
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final userData = data['user'] as Map<String, dynamic>;
    await _client.saveToken(token);
    await _client.saveUser(userData);
    return data;
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await _client.dio.post(
      ApiEndpoints.register,
      data: {'name': name, 'email': email, 'password': password},
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final userData = data['user'] as Map<String, dynamic>;
    await _client.saveToken(token);
    await _client.saveUser(userData);
    return data;
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiEndpoints.logout);
    } catch (_) {}
    await _client.clearAuth();
  }

  Future<UserModel?> getCurrentUser() async {
    // Ambil cache dulu sebagai fallback
    final cached = await _client.getUser();
    try {
      final response = await _client.dio.get(ApiEndpoints.user);
      final data = response.data as Map<String, dynamic>;
      final userData = data.containsKey('data')
          ? data['data'] as Map<String, dynamic>
          : data;
      final user = UserModel.fromJson(userData);
      // Jika API tidak return email, ambil dari cache
      if (user.email.isEmpty && cached != null) {
        final cachedEmail = cached['email'] as String? ?? '';
        final merged = UserModel(
          id: user.id,
          name: user.name,
          email: cachedEmail,
          googleId: user.googleId,
          avatar: user.avatar,
        );
        await _client.saveUser(merged.toJson());
        return merged;
      }
      await _client.saveUser(user.toJson());
      return user;
    } catch (_) {
      if (cached != null) return UserModel.fromJson(cached);
      return null;
    }
  }

  Future<UserModel> updateProfile({String? name, String? avatar}) async {
    // Ambil cache untuk fallback email jika response tidak mengandungnya
    final cached = await _client.getUser();

    final payload = <String, dynamic>{};
    payload['name'] = name ?? (cached != null ? cached['name'] : '');
    if (cached != null && cached['email'] != null) {
      payload['email'] = cached['email'];
    }
    if (avatar != null) payload['avatar'] = avatar;

    final response = await _client.dio.put(
      ApiEndpoints.user,
      data: payload,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    final respData = response.data as Map<String, dynamic>;
    // Handle berbagai format response: {data: {...}}, {user: {...}}, atau langsung {id, name, email}
    final Map<String, dynamic> userData = respData.containsKey('data')
        ? respData['data'] as Map<String, dynamic>
        : respData.containsKey('user')
        ? respData['user'] as Map<String, dynamic>
        : respData;

    final user = UserModel.fromJson(userData);

    // Jika response tidak mengandung email, merge dengan email dari cache
    final finalUser = user.email.isEmpty && cached != null
        ? user.copyWith(email: cached['email'] as String? ?? '')
        : user;

    await _client.saveUser(finalUser.toJson());
    return finalUser;
  }

  Future<UserModel> uploadAvatar(List<int> bytes, String filename) async {
    final cached = await _client.getUser();
    
    String finalFilename = filename.isNotEmpty ? filename : 'avatar.jpg';
    if (!finalFilename.toLowerCase().endsWith('.jpg') && 
        !finalFilename.toLowerCase().endsWith('.png') && 
        !finalFilename.toLowerCase().endsWith('.jpeg')) {
      finalFilename += '.jpg';
    }

    final formData = FormData.fromMap({
      if (cached != null && cached['name'] != null) 'name': cached['name'],
      if (cached != null && cached['email'] != null) 'email': cached['email'],
      'avatar': MultipartFile.fromBytes(
        bytes,
        filename: finalFilename,
        contentType: MediaType('image', 'jpeg'),
      ),
    });

    final response = await _client.dio.post(
      ApiEndpoints.updateUser,
      data: formData,
    );

    final respData = response.data as Map<String, dynamic>;
    final Map<String, dynamic> userData = respData.containsKey('data')
        ? respData['data'] as Map<String, dynamic>
        : respData.containsKey('user')
        ? respData['user'] as Map<String, dynamic>
        : respData;

    final user = UserModel.fromJson(userData);

    final finalUser = user.email.isEmpty && cached != null
        ? user.copyWith(email: cached['email'] as String? ?? '')
        : user;

    await _client.saveUser(finalUser.toJson());
    return finalUser;
  }

  Future<bool> isLoggedIn() async {
    return await _client.isAuthenticated();
  }

  Future<String?> getToken() async {
    return await _client.getToken();
  }
}
