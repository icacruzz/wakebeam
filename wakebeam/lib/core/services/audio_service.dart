import 'package:audioplayers/audioplayers.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  Future<void> playAsset(String assetPath) async {
    await stop();
    await _player.play(AssetSource(assetPath));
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
