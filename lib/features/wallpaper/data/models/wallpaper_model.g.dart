// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallpaper_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WallpaperModelImpl _$$WallpaperModelImplFromJson(Map<String, dynamic> json) =>
    _$WallpaperModelImpl(
      id: json['id'] as String,
      description: json['description'] as String?,
      altDescription: json['alt_description'] as String?,
      urls: WallpaperUrlsModel.fromJson(json['urls'] as Map<String, dynamic>),
      user: WallpaperUserModel.fromJson(json['user'] as Map<String, dynamic>),
      likes: (json['likes'] as num).toInt(),
      color: json['color'] as String,
    );

Map<String, dynamic> _$$WallpaperModelImplToJson(
  _$WallpaperModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'description': instance.description,
  'alt_description': instance.altDescription,
  'urls': instance.urls,
  'user': instance.user,
  'likes': instance.likes,
  'color': instance.color,
};

_$WallpaperUrlsModelImpl _$$WallpaperUrlsModelImplFromJson(
  Map<String, dynamic> json,
) => _$WallpaperUrlsModelImpl(
  thumb: json['thumb'] as String,
  regular: json['regular'] as String,
  full: json['full'] as String,
);

Map<String, dynamic> _$$WallpaperUrlsModelImplToJson(
  _$WallpaperUrlsModelImpl instance,
) => <String, dynamic>{
  'thumb': instance.thumb,
  'regular': instance.regular,
  'full': instance.full,
};

_$WallpaperUserModelImpl _$$WallpaperUserModelImplFromJson(
  Map<String, dynamic> json,
) => _$WallpaperUserModelImpl(
  name: json['name'] as String,
  username: json['username'] as String,
);

Map<String, dynamic> _$$WallpaperUserModelImplToJson(
  _$WallpaperUserModelImpl instance,
) => <String, dynamic>{'name': instance.name, 'username': instance.username};
