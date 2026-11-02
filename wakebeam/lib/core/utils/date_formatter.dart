class DateFormatter {
  DateFormatter._();

  static String formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatTimeFull(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  static String formatHour(DateTime dt) => dt.hour.toString().padLeft(2, '0');
  static String formatMinute(DateTime dt) => dt.minute.toString().padLeft(2, '0');
  static String formatSecond(DateTime dt) => dt.second.toString().padLeft(2, '0');

  static String formatDate(DateTime dt) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final day = days[dt.weekday - 1];
    final month = months[dt.month - 1];
    return '$day, ${dt.day} $month ${dt.year}';
  }

  static String formatDateShort(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  /// Format NTP offset in human-readable form.
  static String formatOffset(int offsetMs) {
    if (offsetMs == 0) return 'Sinkron';
    final sign = offsetMs > 0 ? '+' : '';
    final secs = (offsetMs / 1000).toStringAsFixed(2);
    return '$sign${secs}s';
  }
}
