class Helpers {
  static String formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0) return '${h}jam ${m}menit';
    return '${m}menit';
  }
}
