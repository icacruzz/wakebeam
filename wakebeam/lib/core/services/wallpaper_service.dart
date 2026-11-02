import 'package:async_wallpaper/async_wallpaper.dart';

class WallpaperService {
  WallpaperService._();
  static final WallpaperService instance = WallpaperService._();

  /// Sets wallpaper from a local file path using async_wallpaper 3.x API.
  /// [location]: 0 = Home Screen, 1 = Lock Screen, 2 = Both (default)
  Future<String> setWallpaperFromFile(String filePath, {int location = 2}) async {
    try {
      final target = location == 0
          ? WallpaperTarget.home
          : location == 1
              ? WallpaperTarget.lock
              : WallpaperTarget.both;

      final result = await AsyncWallpaper.applyWallpaper(
        StaticWallpaperRequest(
          source: WallpaperSource.filePath(filePath),
          target: target,
        ),
      );

      // WallpaperOperationResult — check status
      return result.status.name == 'success'
          ? 'Wallpaper berhasil diterapkan'
          : 'Gagal menerapkan wallpaper: ${result.errorMessage ?? result.status.name}';
    } catch (e) {
      return 'Error: $e';
    }
  }
}
