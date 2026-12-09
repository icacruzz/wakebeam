import 'package:audioplayers/audioplayers.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  Future<void> playAsset(String assetPath) async {
    await stop();
    await _player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.alarm,
          audioFocus: AndroidAudioFocus.gainTransient,
        ),
      ),
    );
    await _player.setVolume(1.0);
    final normalized =
        assetPath.startsWith('assets/') ? assetPath.substring(7) : assetPath;
    await _player.play(AssetSource(normalized));
    _isPlaying = true;
  }

  Future<void> playFile(String filePath) async {
    await stop();
    await _player.play(DeviceFileSource(filePath));
    _isPlaying = true;
  }

  Future<void> stop() async {
    await _player.stop();
    _isPlaying = false;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
