import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallpaper_entity.freezed.dart';

@freezed
class WallpaperEntity with _$WallpaperEntity {
  const factory WallpaperEntity({
    required String id,
    required String description,
    required String thumbUrl,
    required String regularUrl,
    required String fullUrl,
    required String photographerName,
    required String photographerUsername,
    required String color,
    required int likes,
  }) = _WallpaperEntity;
}
