import 'package:ntp/ntp.dart';

import '../constants/api_constants.dart';

class NtpService {
  NtpService._();
  static final NtpService instance = NtpService._();

  /// Returns the current NTP offset in milliseconds.
  /// Positive = device clock is behind, Negative = device clock is ahead.
  Future<int> getOffset() async {
    try {
      final offset = await NTP.getNtpOffset(
        localTime: DateTime.now(),
        lookUpAddress: ApiConstants.ntpServer,
        timeout: ApiConstants.ntpTimeout,
      );
      return offset;
    } catch (e) {
      return 0;
    }
  }

  /// Returns the precise NTP-corrected DateTime.
  Future<DateTime> getNtpTime() async {
    try {
      return await NTP.now(lookUpAddress: ApiConstants.ntpServer);
    } catch (e) {
      return DateTime.now();
    }
  }
}
