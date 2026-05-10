import '../../../../core/utils/result.dart';
import '../entities/wallpaper_entity.dart';
import '../repositories/wallpaper_repository.dart';

class GetSavedWallpapersUseCase {
  const GetSavedWallpapersUseCase(this._repository);
  final WallpaperRepository _repository;

  Result<List<WallpaperEntity>> call() => _repository.getSavedWallpapers();
}
