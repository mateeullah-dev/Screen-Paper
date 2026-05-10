import '../../../../core/utils/result.dart';
import '../entities/wallpaper_entity.dart';
import '../repositories/wallpaper_repository.dart';

class GetWallpapersUseCase {
  const GetWallpapersUseCase(this._repository);
  final WallpaperRepository _repository;

  Future<Result<List<WallpaperEntity>>> call({int page = 1}) =>
      _repository.getWallpapers(page: page);
}
