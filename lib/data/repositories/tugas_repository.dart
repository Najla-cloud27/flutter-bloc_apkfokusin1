import 'package:fokusin_app1/core/network/api_client.dart';
import 'package:fokusin_app1/core/network/api_endpoints.dart';
import 'package:fokusin_app1/models/tugas_model.dart';

class TugasRepository {
  final ApiClient _client = ApiClient.instance;

  Future<List<TugasModel>> getAll() async {
    final response = await _client.dio.get(ApiEndpoints.tugas);
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => TugasModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TugasModel>> getByKategori(int kategoriId) async {
    final all = await getAll();
    return all.where((t) => t.kategoriId == kategoriId).toList();
  }

  Future<TugasModel> create(TugasModel tugas) async {
    final response = await _client.dio.post(
      ApiEndpoints.tugas,
      data: tugas.toJson(),
    );
    final data = response.data as Map<String, dynamic>;
    return TugasModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<TugasModel> update(int id, Map<String, dynamic> data) async {
    final response = await _client.dio.put(
      ApiEndpoints.tugasById(id),
      data: data,
    );
    final result = response.data as Map<String, dynamic>;
    return TugasModel.fromJson(result['data'] as Map<String, dynamic>);
  }

  /// Menandai tugas sebagai selesai. Hanya mengirim status=selesai.
  Future<void> toggleSelesai(int id) async {
    await _client.dio.put(
      ApiEndpoints.tugasById(id),
      data: {'status': 'selesai'},
    );
  }

  /// Toggle status tugas antara 'selesai' dan 'pending'.
  /// Gunakan method ini agar bisa undo status selesai.
  Future<void> toggleStatus(int id, {required String status}) async {
    assert(
      status == 'selesai' || status == 'pending',
      'status harus "selesai" atau "pending"',
    );
    await _client.dio.put(ApiEndpoints.tugasById(id), data: {'status': status});
  }

  Future<void> delete(int id) async {
    await _client.dio.delete(ApiEndpoints.tugasById(id));
  }
}
