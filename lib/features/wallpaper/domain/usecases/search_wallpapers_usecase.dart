import '../../../../core/utils/result.dart';
import '../entities/wallpaper_entity.dart';
import '../repositories/wallpaper_repository.dart';

class SearchWallpapersUseCase {
  const SearchWallpapersUseCase(this._repository);
  final WallpaperRepository _repository;

  Future<Result<List<WallpaperEntity>>> call({
    required String query,
    int page = 1,
  }) =>
      _repository.searchWallpapers(query: query, page: page);
}
