import '../../../../core/utils/result.dart';
import '../entities/wallpaper_target.dart';
import '../repositories/wallpaper_repository.dart';

class SetWallpaperUseCase {
  const SetWallpaperUseCase(this._repository);
  final WallpaperRepository _repository;

  Future<Result<bool>> call({
    required String imageUrl,
    required WallpaperTarget target,
  }) =>
      _repository.setWallpaper(imageUrl: imageUrl, target: target);
}
