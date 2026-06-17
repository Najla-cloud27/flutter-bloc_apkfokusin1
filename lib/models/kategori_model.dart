class KategoriModel {
  final int id;
  final String namaKategori;
  final String warna;
  final String? icon;

  KategoriModel({
    required this.id,
    required this.namaKategori,
    required this.warna,
    this.icon,
  });

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: _toInt(json['id']),
      namaKategori: json['nama_kategori'] as String? ?? '',
      warna: json['warna'] as String? ?? '#229EFF',
      icon: json['icon'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_kategori': namaKategori,
      'warna': warna,
      'icon': icon,
    };
  }
}
