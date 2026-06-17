/// Semua endpoint menggunakan path relatif karena baseUrl sudah di-set di ApiClient.
/// baseUrl: http://fokusin.najlahaura.my.id
class ApiEndpoints {
  // Auth
  static const String register = '/api/register';
  static const String login = '/api/login';
  static const String googleLogin = '/api/auth/google';
  static const String logout = '/api/logout';
  static const String user = '/api/user';
  static const String updateUser = '/api/user/update'; // POST untuk update profil

  // Kategori
  static const String kategori = '/api/kategori';
  static String kategoriById(int id) => '/api/kategori/$id';

  // Tugas
  static const String tugas = '/api/tugas';
  static String tugasById(int id) => '/api/tugas/$id';

  // Progres
  static const String progres = '/api/progres';
}
