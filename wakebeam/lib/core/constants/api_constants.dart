class ApiConstants {
  ApiConstants._();

  // NTP Server
  static const String ntpServer = 'pool.ntp.org';
  static const int ntpLookupCount = 5;
  static const Duration ntpTimeout = Duration(seconds: 5);
}
