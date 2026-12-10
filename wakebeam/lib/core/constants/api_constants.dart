class ApiConstants {
  ApiConstants._();

  // NTP Server
  static const String ntpServer = 'pool.ntp.org';
  static const int ntpLookupCount = 5;
  static const Duration ntpTimeout = Duration(seconds: 5);

  // WakeBeam Hardware Wi-Fi Local REST API
  static const String defaultHardwareUrl = 'http://wakebeam.local';
  static const Duration hardwareTimeout = Duration(seconds: 4);
  static const int maxWallpaperFrames = 16;
  static const int wallpaperWidth = 128;
  static const int wallpaperHeight = 64;
  static const int wallpaperBytesPerFrame = 1024;
}
