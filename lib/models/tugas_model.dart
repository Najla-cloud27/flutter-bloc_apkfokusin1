class TugasModel {
  final int id;
  final int kategoriId;
  final String judul;
  final String status;
  final String? tenggatWaktu;
  final int? durasiMenit;
  final bool? pengulangan;
  final String? hariKustom;
  final String? createdAt;

  TugasModel({
    required this.id,
    required this.kategoriId,
    required this.judul,
    required this.status,
    this.tenggatWaktu,
    this.durasiMenit,
    this.pengulangan,
    this.hariKustom,
    this.createdAt,
  });

  bool get isSelesai => status == 'selesai';
  bool get isPending => status == 'pending';

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _toIntNullable(dynamic value) {
    if (value is int?) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? _toBoolNullable(dynamic value) {
    if (value is bool?) return value;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    if (value is int) return value == 1;
    return null;
  }

  factory TugasModel.fromJson(Map<String, dynamic> json) {
    return TugasModel(
      id: _toInt(json['id']),
      kategoriId: _toInt(json['kategori_id']),
      judul: json['judul'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      tenggatWaktu: json['tenggat_waktu'] as String?,
      durasiMenit: _toIntNullable(json['durasi_menit']),
      pengulangan: _toBoolNullable(json['pengulangan']),
      hariKustom: json['hari_kustom'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kategori_id': kategoriId,
      'judul': judul,
      'status': status,
      'tenggat_waktu': tenggatWaktu,
      'durasi_menit': durasiMenit,
      'pengulangan': pengulangan,
      'hari_kustom': hariKustom,
    };
  }
}
