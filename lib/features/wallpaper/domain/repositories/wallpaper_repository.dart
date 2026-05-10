import '../../../../core/utils/result.dart';
import '../entities/wallpaper_entity.dart';
import '../entities/wallpaper_target.dart';

abstract interface class WallpaperRepository {
  Future<Result<List<WallpaperEntity>>> getWallpapers({int page = 1});
  Future<Result<List<WallpaperEntity>>> searchWallpapers({
    required String query,
    int page = 1,
  });
  Future<Result<bool>> setWallpaper({
    required String imageUrl,
    required WallpaperTarget target,
  });

  Result<List<WallpaperEntity>> getSavedWallpapers();
  Future<Result<bool>> saveWallpaper(WallpaperEntity wallpaper);
  Future<Result<bool>> removeSavedWallpaper(String id);
}
