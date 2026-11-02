import '../../../../core/services/ntp_service.dart';

class NtpRepository {
  final NtpService _service = NtpService.instance;

  Future<int> fetchOffset() => _service.getOffset();
  Future<DateTime> fetchNtpTime() => _service.getNtpTime();
}
