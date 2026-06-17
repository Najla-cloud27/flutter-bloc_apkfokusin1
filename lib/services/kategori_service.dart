import 'package:dio/dio.dart';

class KategoriService {
  final Dio dio = Dio();

  Future getKategori() async {
    final response =
        await dio.get('http://fokusin.najlahaura.my.id/api/kategori');
    return response.data;
  }
}
