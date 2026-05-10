// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/wallpaper_entity.dart';

part 'wallpaper_model.freezed.dart';
part 'wallpaper_model.g.dart';

@freezed
class WallpaperModel with _$WallpaperModel {
  const factory WallpaperModel({
    required String id,
    String? description,
    @JsonKey(name: 'alt_description') String? altDescription,
    required WallpaperUrlsModel urls,
    required WallpaperUserModel user,
    required int likes,
    required String color,
  }) = _WallpaperModel;

  factory WallpaperModel.fromJson(Map<String, dynamic> json) =>
      _$WallpaperModelFromJson(json);
}

@freezed
class WallpaperUrlsModel with _$WallpaperUrlsModel {
  const factory WallpaperUrlsModel({
    required String thumb,
    required String regular,
    required String full,
  }) = _WallpaperUrlsModel;

  factory WallpaperUrlsModel.fromJson(Map<String, dynamic> json) =>
      _$WallpaperUrlsModelFromJson(json);
}

@freezed
class WallpaperUserModel with _$WallpaperUserModel {
  const factory WallpaperUserModel({
    required String name,
    required String username,
  }) = _WallpaperUserModel;

  factory WallpaperUserModel.fromJson(Map<String, dynamic> json) =>
      _$WallpaperUserModelFromJson(json);
}

extension WallpaperModelX on WallpaperModel {
  WallpaperEntity toEntity() => WallpaperEntity(
        id: id,
        description: description ?? altDescription ?? '',
        thumbUrl: urls.thumb,
        regularUrl: urls.regular,
        fullUrl: urls.full,
        photographerName: user.name,
        photographerUsername: user.username,
        color: color,
        likes: likes,
      );
}
