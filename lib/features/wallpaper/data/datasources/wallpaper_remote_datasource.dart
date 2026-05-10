import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/wallpaper_model.dart';

part 'wallpaper_remote_datasource.g.dart';

abstract interface class WallpaperRemoteDataSource {
  Future<List<WallpaperModel>> getWallpapers({int page = 1});
  Future<List<WallpaperModel>> searchWallpapers({
    required String query,
    int page = 1,
  });
}

@riverpod
WallpaperRemoteDataSource wallpaperRemoteDataSource(Ref ref) {
  return WallpaperRemoteDataSourceImpl();
}

class WallpaperRemoteDataSourceImpl implements WallpaperRemoteDataSource {
  static const _perPage = 20;

  Map<String, String> get _headers => {
        'Authorization':
            'Client-ID ${dotenv.env['UNSPLASH_ACCESS_KEY'] ?? ''}',
        'Accept-Version': 'v1',
      };

  @override
  Future<List<WallpaperModel>> getWallpapers({int page = 1}) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.unsplashBaseUrl}/photos',
      ).replace(queryParameters: {
        'page': '$page',
        'per_page': '$_perPage',
        'order_by': 'popular',
      });
      final response = await http.get(uri, headers: _headers);
      _checkStatus(response.statusCode);
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => WallpaperModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<List<WallpaperModel>> searchWallpapers({
    required String query,
    int page = 1,
  }) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.unsplashBaseUrl}/search/photos',
      ).replace(queryParameters: {
        'query': query,
        'page': '$page',
        'per_page': '$_perPage',
      });
      final response = await http.get(uri, headers: _headers);
      _checkStatus(response.statusCode);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final list = body['results'] as List<dynamic>;
      return list
          .map((e) => WallpaperModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }

  void _checkStatus(int statusCode) {
    if (statusCode == 401) throw const UnauthorizedException();
    if (statusCode >= 500) throw const ServerException();
    if (statusCode != 200) throw const ServerException();
  }
}
