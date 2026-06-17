class ProgresModel {
  final int id;
  final String judul;
  final String? tanggal;
  final int total;
  final int selesai;

  ProgresModel({
    required this.id,
    required this.judul,
    this.tanggal,
    required this.total,
    required this.selesai,
  });

  double get persentase => total > 0 ? selesai / total : 0.0;

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory ProgresModel.fromJson(Map<String, dynamic> json) {
    return ProgresModel(
      id: _toInt(json['id']),
      judul: json['judul'] as String? ?? '',
      tanggal: json['tanggal'] as String?,
      total: _toInt(json['total']),
      selesai: _toInt(json['selesai']),
    );
  }
}
