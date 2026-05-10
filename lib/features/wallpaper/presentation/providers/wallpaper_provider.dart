import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../data/repositories/wallpaper_repository_impl.dart';
import '../../domain/entities/wallpaper_entity.dart';
import '../../domain/usecases/get_wallpapers_usecase.dart';
import '../../domain/usecases/search_wallpapers_usecase.dart';

part 'wallpaper_provider.g.dart';

@riverpod
class WallpaperNotifier extends _$WallpaperNotifier {
  static const _perPage = 20;

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  Future<List<WallpaperEntity>> build() async {
    _currentPage = 1;
    _hasMore = true;
    return _load(1);
  }

  Future<List<WallpaperEntity>> _load(int page) async {
    final result = await GetWallpapersUseCase(
      ref.read(wallpaperRepositoryProvider),
    ).call(page: page);
    return switch (result) {
      Success(:final data) => data,
      Err(:final failure) => throw Exception(_mapFailureMessage(failure)),
    };
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore) return;
    final current = state.valueOrNull;
    if (current == null) return;

    _isLoadingMore = true;
    try {
      final next = await _load(_currentPage + 1);
      _currentPage++;
      if (next.length < _perPage) _hasMore = false;
      state = AsyncData([...current, ...next]);
    } catch (_) {
      // Keep current list on pagination error
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  String _mapFailureMessage(Failure failure) => switch (failure) {
        NetworkFailure(:final message) => message,
        ServerFailure(:final message) => message,
        CacheFailure(:final message) => message,
        UnauthorizedFailure(:final message) => message,
        UnexpectedFailure(:final message) => message,
      };
}

@riverpod
class WallpaperSearchNotifier extends _$WallpaperSearchNotifier {
  @override
  Future<List<WallpaperEntity>> build() async => [];

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    final result = await SearchWallpapersUseCase(
      ref.read(wallpaperRepositoryProvider),
    ).call(query: query.trim());
    state = switch (result) {
      Success(:final data) => AsyncData(data),
      Err(:final failure) => AsyncError(
          Exception(_mapFailureMessage(failure)),
          StackTrace.current,
        ),
    };
  }

  void clear() => state = const AsyncData([]);

  String _mapFailureMessage(Failure failure) => switch (failure) {
        NetworkFailure(:final message) => message,
        ServerFailure(:final message) => message,
        CacheFailure(:final message) => message,
        UnauthorizedFailure(:final message) => message,
        UnexpectedFailure(:final message) => message,
      };
}
