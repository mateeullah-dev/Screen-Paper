import '../../../../core/utils/result.dart';
import '../entities/wallpaper_entity.dart';
import '../repositories/wallpaper_repository.dart';

class SaveWallpaperUseCase {
  const SaveWallpaperUseCase(this._repository);
  final WallpaperRepository _repository;

  Future<Result<bool>> call(WallpaperEntity wallpaper) =>
      _repository.saveWallpaper(wallpaper);
}
