import 'package:fokusin_app1/core/network/api_client.dart';
import 'package:fokusin_app1/core/network/api_endpoints.dart';
import 'package:fokusin_app1/models/progres_model.dart';
import 'package:fokusin_app1/models/tugas_model.dart';

class ProgresRepository {
  final ApiClient _client = ApiClient.instance;

  /// Fetch lama — ambil semua progres dari endpoint /api/progres (fallback).
  Future<List<ProgresModel>> getAll() async {
    final response = await _client.dio.get(ApiEndpoints.progres);
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => ProgresModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Hitung progres berdasarkan tanggal (client-side).
  ///
  /// Logika:
  /// 1. Fetch semua tugas milik user.
  /// 2. Kelompokkan per tanggal:
  ///    - Tugas dengan tenggat_waktu → grup berdasarkan tanggal tenggat
  ///    - Tugas tanpa tenggat, dengan created_at → grup berdasarkan tanggal dibuat
  ///    - Tugas dengan pengulangan = true → grup ke hari ini
  /// 3. Hitung total & selesai per tanggal.
  /// 4. Urutkan dari tanggal terbaru.
  Future<List<ProgresModel>> getByDate() async {
    final semuaTugas = await _fetchTugas();

    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    // Kelompokkan tugas per tanggal
    final Map<String, List<TugasModel>> tugasPerTanggal = {};

    for (final tugas in semuaTugas) {
      String? dateKey;

      if (tugas.pengulangan == true) {
        // Tugas berulang → grup ke hari ini
        dateKey = todayStr;
      } else if (tugas.tenggatWaktu != null) {
        final dt = DateTime.tryParse(tugas.tenggatWaktu!);
        if (dt != null) {
          dateKey =
              '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        }
      } else if (tugas.createdAt != null) {
        final dt = DateTime.tryParse(tugas.createdAt!);
        if (dt != null) {
          dateKey =
              '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        }
      }

      if (dateKey != null) {
        tugasPerTanggal.putIfAbsent(dateKey, () => []).add(tugas);
      }
    }

    if (tugasPerTanggal.isEmpty) return [];

    // Buat ProgresModel per tanggal
    final result = <ProgresModel>[];
    int fakeId = 1;

    for (final entry in tugasPerTanggal.entries) {
      final tgl = entry.key;
      final listTugas = entry.value;
      final total = listTugas.length;
      final selesai = listTugas.where((t) => t.isSelesai).length;

      result.add(ProgresModel(
        id: fakeId++,
        judul: tgl,
        tanggal: tgl,
        total: total,
        selesai: selesai,
      ));
    }

    // Urutkan dari tanggal terbaru
    result.sort((a, b) => (b.tanggal ?? '').compareTo(a.tanggal ?? ''));

    return result;
  }

  Future<List<TugasModel>> _fetchTugas() async {
    final response = await _client.dio.get(ApiEndpoints.tugas);
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => TugasModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

}
