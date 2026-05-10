import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/wallpaper_entity.dart';

part 'wallpaper_local_datasource.g.dart';

@riverpod
WallpaperLocalDataSource wallpaperLocalDataSource(Ref ref) {
  return WallpaperLocalDataSource(ref.watch(localStorageProvider));
}

class WallpaperLocalDataSource {
  const WallpaperLocalDataSource(this._storage);
  final LocalStorage _storage;

  List<WallpaperEntity> getSavedWallpapers() {
    final raw = _storage.getString(StorageKeys.savedWallpapers);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => _fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveWallpaper(WallpaperEntity wallpaper) async {
    final current = getSavedWallpapers();
    if (current.any((e) => e.id == wallpaper.id)) return;
    final updated = [...current, wallpaper];
    await _storage.setString(
      StorageKeys.savedWallpapers,
      jsonEncode(updated.map(_toMap).toList()),
    );
  }

  Future<void> removeSavedWallpaper(String id) async {
    final current = getSavedWallpapers();
    final updated = current.where((e) => e.id != id).toList();
    await _storage.setString(
      StorageKeys.savedWallpapers,
      jsonEncode(updated.map(_toMap).toList()),
    );
  }

  Map<String, dynamic> _toMap(WallpaperEntity e) => {
        'id': e.id,
        'description': e.description,
        'thumbUrl': e.thumbUrl,
        'regularUrl': e.regularUrl,
        'fullUrl': e.fullUrl,
        'photographerName': e.photographerName,
        'photographerUsername': e.photographerUsername,
        'color': e.color,
        'likes': e.likes,
      };

  WallpaperEntity _fromMap(Map<String, dynamic> m) => WallpaperEntity(
        id: m['id'] as String,
        description: m['description'] as String,
        thumbUrl: m['thumbUrl'] as String,
        regularUrl: m['regularUrl'] as String,
        fullUrl: m['fullUrl'] as String,
        photographerName: m['photographerName'] as String,
        photographerUsername: m['photographerUsername'] as String,
        color: m['color'] as String,
        likes: m['likes'] as int,
      );
}
