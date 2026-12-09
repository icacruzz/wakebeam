import 'package:flutter/services.dart';

class DefaultAudioTrack {
  const DefaultAudioTrack({
    required this.assetPath,
    required this.rawName,
    required this.displayName,
  });

  final String assetPath;
  final String rawName;
  final String displayName;
}

class DefaultAudioHelper {
  DefaultAudioHelper._();

  static Future<List<DefaultAudioTrack>> loadDefaultAudios() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final audioAssets = manifest
        .listAssets()
        .where((key) =>
            key.startsWith('assets/audio/') &&
            (key.endsWith('.mp3') || key.endsWith('.wav') || key.endsWith('.ogg')))
        .toList()
      ..sort();

    return audioAssets.map((assetPath) {
      final fileName = assetPath.split('/').last;
      final rawName = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;
      final displayName = rawName
          .split('_')
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');

      return DefaultAudioTrack(
        assetPath: assetPath,
        rawName: rawName,
        displayName: displayName,
      );
    }).toList();
  }
}
