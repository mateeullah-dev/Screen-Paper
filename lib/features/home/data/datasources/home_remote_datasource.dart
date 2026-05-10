import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/home_model.dart';

part 'home_remote_datasource.g.dart';

abstract interface class HomeRemoteDataSource {
  Future<List<HomeModel>> getHomeData();
}

@riverpod
HomeRemoteDataSource homeRemoteDataSource(Ref ref) {
  return HomeRemoteDataSourceImpl(ref.watch(apiClientProvider));
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<HomeModel>> getHomeData() async {
    try {
      final response = await _dio.get('/home');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => HomeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw const UnauthorizedException();
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const NetworkException();
      }
      throw const ServerException();
    }
  }
}
