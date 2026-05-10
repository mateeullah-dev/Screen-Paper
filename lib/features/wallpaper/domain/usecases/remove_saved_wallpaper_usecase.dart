import '../../../../core/utils/result.dart';
import '../repositories/wallpaper_repository.dart';

class RemoveSavedWallpaperUseCase {
  const RemoveSavedWallpaperUseCase(this._repository);
  final WallpaperRepository _repository;

  Future<Result<bool>> call(String id) =>
      _repository.removeSavedWallpaper(id);
}
