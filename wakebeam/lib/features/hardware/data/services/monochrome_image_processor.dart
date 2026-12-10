import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../../core/constants/api_constants.dart';

class ProcessedWallpaper {
  const ProcessedWallpaper({
    required this.binaryData,
    required this.previewPng,
    required this.frameCount,
    required this.delayMs,
    required this.wasClamped,
    required this.originalFrameCount,
  });

  final Uint8List binaryData;
  final Uint8List previewPng;
  final int frameCount;
  final int delayMs;
  final bool wasClamped;
  final int originalFrameCount;
}

class MonochromeImageProcessor {
  MonochromeImageProcessor._();

  static ProcessedWallpaper process({
    required Uint8List sourceBytes,
    required int threshold,
    required bool invert,
  }) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) {
      throw const FormatException('Format gambar/GIF tidak didukung.');
    }

    final totalFrames = decoded.frames.length;
    final wasClamped = totalFrames > ApiConstants.maxWallpaperFrames;
    final frameCount = wasClamped ? ApiConstants.maxWallpaperFrames : totalFrames;

    final firstDelay = decoded.frames.first.frameDuration;
    final delayMs = firstDelay > 0 ? firstDelay : 125;

    final outBytes = Uint8List(
      frameCount * ApiConstants.wallpaperBytesPerFrame,
    );
    Uint8List? previewPng;

    for (var f = 0; f < frameCount; f++) {
      final resized = img.copyResize(
        decoded.frames[f],
        width: ApiConstants.wallpaperWidth,
        height: ApiConstants.wallpaperHeight,
        interpolation: img.Interpolation.average,
      );

      final frameOffset = f * ApiConstants.wallpaperBytesPerFrame;
      img.Image? previewImg;
      if (f == 0) {
        previewImg = img.Image(
          width: ApiConstants.wallpaperWidth,
          height: ApiConstants.wallpaperHeight,
        );
      }

      for (var y = 0; y < ApiConstants.wallpaperHeight; y++) {
        for (var xByte = 0; xByte < ApiConstants.wallpaperWidth ~/ 8; xByte++) {
          var byteVal = 0;
          for (var bit = 0; bit < 8; bit++) {
            final x = xByte * 8 + bit;
            final pixel = resized.getPixel(x, y);
            final luma = img.getLuminance(pixel);
            var isLit = luma >= threshold;
            if (invert) isLit = !isLit;

            if (isLit) {
              byteVal |= (0x80 >> bit);
            }
            if (previewImg != null) {
              final c = isLit ? 255 : 0;
              previewImg.setPixelRgb(x, y, c, c, c);
            }
          }
          outBytes[frameOffset + y * 16 + xByte] = byteVal;
        }
      }

      if (previewImg != null) {
        previewPng = Uint8List.fromList(img.encodePng(previewImg));
      }
    }

    return ProcessedWallpaper(
      binaryData: outBytes,
      previewPng: previewPng ?? Uint8List(0),
      frameCount: frameCount,
      delayMs: delayMs,
      wasClamped: wasClamped,
      originalFrameCount: totalFrames,
    );
  }
}
