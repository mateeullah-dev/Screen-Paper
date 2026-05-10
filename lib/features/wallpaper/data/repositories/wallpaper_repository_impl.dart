import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_wallpaper_manager/flutter_wallpaper_manager.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/wallpaper_entity.dart';
import '../../domain/entities/wallpaper_target.dart';
import '../../domain/repositories/wallpaper_repository.dart';
import '../datasources/wallpaper_local_datasource.dart';
import '../datasources/wallpaper_remote_datasource.dart';
import '../models/wallpaper_model.dart';

part 'wallpaper_repository_impl.g.dart';

@riverpod
WallpaperRepository wallpaperRepository(Ref ref) {
  return WallpaperRepositoryImpl(
    remoteDataSource: ref.watch(wallpaperRemoteDataSourceProvider),
    localDataSource: ref.watch(wallpaperLocalDataSourceProvider),
  );
}

class WallpaperRepositoryImpl implements WallpaperRepository {
  const WallpaperRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });
  final WallpaperRemoteDataSource remoteDataSource;
  final WallpaperLocalDataSource localDataSource;

  @override
  Future<Result<List<WallpaperEntity>>> getWallpapers({int page = 1}) async {
    try {
      final models = await remoteDataSource.getWallpapers(page: page);
      return Success(models.map((m) => m.toEntity()).toList());
    } on UnauthorizedException catch (e) {
      return Err(Failure.unauthorized(message: e.message));
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<List<WallpaperEntity>>> searchWallpapers({
    required String query,
    int page = 1,
  }) async {
    try {
      final models = await remoteDataSource.searchWallpapers(
        query: query,
        page: page,
      );
      return Success(models.map((m) => m.toEntity()).toList());
    } on UnauthorizedException catch (e) {
      return Err(Failure.unauthorized(message: e.message));
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<bool>> setWallpaper({
    required String imageUrl,
    required WallpaperTarget target,
  }) async {
    if (!Platform.isAndroid) {
      return const Err(
        Failure.unexpected(
          message: 'Setting wallpaper is only supported on Android.',
        ),
      );
    }
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode != 200) throw const ServerException();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/wallpaper_set.jpg');
      await file.writeAsBytes(response.bodyBytes);

      final location = switch (target) {
        WallpaperTarget.homeScreen => WallpaperManager.HOME_SCREEN,
        WallpaperTarget.lockScreen => WallpaperManager.LOCK_SCREEN,
        WallpaperTarget.both => WallpaperManager.BOTH_SCREEN,
      };

      final ok = await WallpaperManager.setWallpaperFromFile(
        file.path,
        location,
      );

      if (await file.exists()) await file.delete();

      return ok ? const Success(true) : const Err(Failure.unexpected());
    } on AppException catch (e) {
      return Err(Failure.unexpected(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Result<List<WallpaperEntity>> getSavedWallpapers() {
    try {
      return Success(localDataSource.getSavedWallpapers());
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<bool>> saveWallpaper(WallpaperEntity wallpaper) async {
    try {
      await localDataSource.saveWallpaper(wallpaper);
      return const Success(true);
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<bool>> removeSavedWallpaper(String id) async {
    try {
      await localDataSource.removeSavedWallpaper(id);
      return const Success(true);
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }
}
