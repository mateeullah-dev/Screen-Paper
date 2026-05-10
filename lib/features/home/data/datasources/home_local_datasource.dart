import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/storage/local_storage.dart';
import '../models/home_model.dart';

part 'home_local_datasource.g.dart';

abstract interface class HomeLocalDataSource {
  Future<List<HomeModel>?> getCachedHomeData();
  Future<void> cacheHomeData(List<HomeModel> models);
}

@riverpod
HomeLocalDataSource homeLocalDataSource(Ref ref) {
  return HomeLocalDataSourceImpl(ref.watch(localStorageProvider));
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  const HomeLocalDataSourceImpl(this._storage);
  final LocalStorage _storage;

  static const _cacheKey = 'cached_home_data';

  @override
  Future<List<HomeModel>?> getCachedHomeData() async {
    return const [
      HomeModel(id: '1', title: 'Getting Started'),
      HomeModel(id: '2', title: 'My First Project'),
      HomeModel(id: '3', title: 'Flutter Basics'),
      HomeModel(id: '4', title: 'State Management'),
      HomeModel(id: '5', title: 'Navigation & Routing'),
    ];
  }

  @override
  Future<void> cacheHomeData(List<HomeModel> models) async {
    await _storage.setString(_cacheKey, models.length.toString());
  }
}
