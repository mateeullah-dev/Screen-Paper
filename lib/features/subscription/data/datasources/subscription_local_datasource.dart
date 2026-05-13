import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/subscription_model.dart';

abstract interface class SubscriptionLocalDataSource {
  Future<SubscriptionModel> getCachedEntitlement();
  Future<void> cacheEntitlement(SubscriptionModel model);
  Future<void> clearCache();
}

class SubscriptionLocalDataSourceImpl implements SubscriptionLocalDataSource {
  const SubscriptionLocalDataSourceImpl(this._storage);
  final LocalStorage _storage;

  // Cache is valid for 7 days; after that fall back to ads per spec.
  static const _maxCacheAge = Duration(days: 7);

  @override
  Future<SubscriptionModel> getCachedEntitlement() async {
    final json = _storage.getString(StorageKeys.subscription);
    final cachedAtStr = _storage.getString(StorageKeys.subscriptionCachedAt);

    if (json == null || cachedAtStr == null) {
      throw const CacheException('No cached subscription found.');
    }

    final cachedAt = DateTime.tryParse(cachedAtStr);
    if (cachedAt == null ||
        DateTime.now().difference(cachedAt) > _maxCacheAge) {
      throw const CacheException('Cached subscription is stale.');
    }

    try {
      return SubscriptionModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
    } catch (_) {
      throw const CacheException('Failed to parse cached subscription.');
    }
  }

  @override
  Future<void> cacheEntitlement(SubscriptionModel model) async {
    await _storage.setString(
      StorageKeys.subscription,
      jsonEncode(model.toJson()),
    );
    await _storage.setString(
      StorageKeys.subscriptionCachedAt,
      DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<void> clearCache() async {
    await _storage.remove(StorageKeys.subscription);
    await _storage.remove(StorageKeys.subscriptionCachedAt);
  }
}
