import 'package:fokusin_app1/core/network/api_client.dart';
import 'package:fokusin_app1/core/network/api_endpoints.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

class KategoriRepository {
  final ApiClient _client = ApiClient.instance;

  Future<List<KategoriModel>> getAll() async {
    final response = await _client.dio.get(ApiEndpoints.kategori);
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => KategoriModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<KategoriModel> getById(int id) async {
    final response = await _client.dio.get(ApiEndpoints.kategoriById(id));
    final data = response.data as Map<String, dynamic>;
    return KategoriModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<KategoriModel> create(KategoriModel kategori) async {
    final response = await _client.dio.post(
      ApiEndpoints.kategori,
      data: kategori.toJson(),
    );
    final data = response.data as Map<String, dynamic>;
    return KategoriModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<KategoriModel> update(int id, KategoriModel kategori) async {
    final response = await _client.dio.put(
      ApiEndpoints.kategoriById(id),
      data: kategori.toJson(),
    );
    final data = response.data as Map<String, dynamic>;
    return KategoriModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.dio.delete(ApiEndpoints.kategoriById(id));
  }
}
