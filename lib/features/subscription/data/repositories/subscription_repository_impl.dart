import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/entities/subscription_product.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_local_datasource.dart';
import '../datasources/subscription_remote_datasource.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  const SubscriptionRepositoryImpl({
    required SubscriptionRemoteDataSource remote,
    required SubscriptionLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final SubscriptionRemoteDataSource _remote;
  final SubscriptionLocalDataSource _local;

  // URL that opens the user's Google Play subscription management page.
  static const _playManageUrl =
      'https://play.google.com/store/account/subscriptions';

  @override
  Future<Result<SubscriptionEntity>> getEntitlement() async {
    try {
      final model = await _remote.getEntitlement();
      await _local.cacheEntitlement(model);
      return Success(model.toEntity());
    } on AppException catch (e) {
      // Remote failed — try the local cache.
      try {
        final cached = await _local.getCachedEntitlement();
        return Success(cached.toEntity());
      } on CacheException {
        return Err(Failure.network(message: e.message));
      }
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Stream<SubscriptionEntity> watchEntitlement() {
    return _remote.watchEntitlement().map((m) => m.toEntity());
  }

  @override
  Future<Result<List<SubscriptionProduct>>> getProducts() async {
    try {
      final details = await _remote.getProducts();
      final products = details.map(_toProduct).toList();
      return Success(products);
    } on AppException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> purchase(SubscriptionProduct product) async {
    try {
      final details = await _remote.getProducts();
      final match = details.firstWhere(
        (d) => d.id == product.id,
        orElse: () => throw ServerException('Product not found: ${product.id}'),
      );
      await _remote.purchase(match);
      return const Success(null);
    } on AppException catch (e) {
      return Err(Failure.server(message: e.message));
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> restore() async {
    try {
      await _remote.restore();
      return const Success(null);
    } on AppException catch (e) {
      return Err(Failure.server(message: e.message));
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> verifyPurchase(dynamic purchaseDetails) async {
    try {
      await _remote.verifyPurchase(purchaseDetails as PurchaseDetails);
      return const Success(null);
    } on AppException catch (e) {
      return Err(Failure.server(message: e.message));
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> cancel() async {
    try {
      final uri = Uri.parse(_playManageUrl);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return Err(
          const Failure.unexpected(message: 'Could not open Play Store.'),
        );
      }
      return const Success(null);
    } catch (e) {
      return Err(Failure.unexpected(message: e.toString()));
    }
  }

  SubscriptionProduct _toProduct(ProductDetails d) {
    final plan = d.id == SubscriptionProductIds.yearly
        ? SubscriptionPlan.yearly
        : SubscriptionPlan.monthly;
    return SubscriptionProduct(
      id: d.id,
      plan: plan,
      title: d.title,
      description: d.description,
      price: d.price,
      currencyCode: d.currencyCode,
      rawPrice: d.rawPrice,
    );
  }
}
