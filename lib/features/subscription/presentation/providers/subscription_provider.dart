import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/result.dart';
import '../../data/datasources/subscription_local_datasource.dart';
import '../../data/datasources/subscription_remote_datasource.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/entities/subscription_product.dart';
import '../../domain/usecases/cancel_subscription_usecase.dart';
import '../../domain/usecases/get_subscription_products_usecase.dart';
import '../../domain/usecases/get_subscription_usecase.dart';
import '../../domain/usecases/purchase_subscription_usecase.dart';
import '../../domain/usecases/restore_purchase_usecase.dart';

part 'subscription_provider.g.dart';

// ---------------------------------------------------------------------------
// Infrastructure providers
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
SubscriptionRepositoryImpl subscriptionRepository(Ref ref) {
  InAppPurchase? iap;
  try {
    iap = InAppPurchase.instance;
  } catch (_) {
    // IAP plugin not available on this device/environment.
  }
  final remote = SubscriptionRemoteDataSourceImpl(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
    iap: iap,
  );
  final local = SubscriptionLocalDataSourceImpl(ref.watch(localStorageProvider));
  return SubscriptionRepositoryImpl(remote: remote, local: local);
}

// ---------------------------------------------------------------------------
// Main notifier
// ---------------------------------------------------------------------------

@riverpod
class SubscriptionNotifier extends _$SubscriptionNotifier {
  late final GetSubscriptionUseCase _getSubscription;
  late final GetSubscriptionProductsUseCase _getProducts;
  late final PurchaseSubscriptionUseCase _purchase;
  late final RestorePurchaseUseCase _restore;
  late final CancelSubscriptionUseCase _cancel;

  @override
  Future<SubscriptionState> build() async {
    final repo = ref.watch(subscriptionRepositoryProvider);
    _getSubscription = GetSubscriptionUseCase(repo);
    _getProducts = GetSubscriptionProductsUseCase(repo);
    _purchase = PurchaseSubscriptionUseCase(repo);
    _restore = RestorePurchaseUseCase(repo);
    _cancel = CancelSubscriptionUseCase(repo);

    // Keep entitlement in sync via Firestore real-time stream.
    final sub = repo.watchEntitlement().listen((entity) {
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncData(current.copyWith(entity: entity));
      }
    });
    ref.onDispose(sub.cancel);

    // Load initial state.
    return _loadState();
  }

  Future<SubscriptionState> _loadState() async {
    final repo = ref.read(subscriptionRepositoryProvider);
    final entitlementResult = await _getSubscription();
    final productsResult = await _getProducts();

    final entity = switch (entitlementResult) {
      Success(:final data) => data,
      Err() => SubscriptionEntity.empty,
    };

    final products = switch (productsResult) {
      Success(:final data) => data,
      Err() => <SubscriptionProduct>[],
    };

    // Listen to IAP purchase updates (guard: plugin may be unavailable).
    try {
      final iapSub = InAppPurchase.instance.purchaseStream.listen(
        (purchases) => _handlePurchaseUpdates(purchases, repo),
      );
      ref.onDispose(iapSub.cancel);
    } catch (_) {
      // IAP not available on this device.
    }

    return SubscriptionState(entity: entity, products: products);
  }

  void _handlePurchaseUpdates(
    List<PurchaseDetails> purchases,
    SubscriptionRepositoryImpl repo,
  ) {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        repo.verifyPurchase(purchase);
        // Firestore stream will update entitlement automatically.
      } else if (purchase.status == PurchaseStatus.error) {
        state = AsyncError(
          purchase.error?.message ?? 'Purchase failed.',
          StackTrace.current,
        );
      }
    }
  }

  Future<void> purchase(SubscriptionProduct product) async {
    state = const AsyncLoading();
    final result = await _purchase(product);
    if (result case Err(:final failure)) {
      state = AsyncError(failure.toString(), StackTrace.current);
    }
    // On success, the IAP stream + Firestore stream update state automatically.
  }

  Future<void> restore() async {
    state = const AsyncLoading();
    final result = await _restore();
    if (result case Err(:final failure)) {
      state = AsyncError(failure.toString(), StackTrace.current);
    } else {
      // Reload after restore so UI reflects the recovered entitlement.
      state = AsyncData(await _loadState());
    }
  }

  Future<void> cancel() async {
    await _cancel();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _loadState());
  }
}

// ---------------------------------------------------------------------------
// Convenience provider — consumed by ad widgets
// ---------------------------------------------------------------------------

@riverpod
bool isSubscribed(Ref ref) {
  final sub = ref.watch(subscriptionNotifierProvider);
  return sub.valueOrNull?.entity.isEntitled ?? false;
}

// ---------------------------------------------------------------------------
// State class
// ---------------------------------------------------------------------------

class SubscriptionState {
  const SubscriptionState({
    required this.entity,
    required this.products,
  });

  final SubscriptionEntity entity;
  final List<SubscriptionProduct> products;

  bool get isEntitled => entity.isEntitled;

  SubscriptionState copyWith({
    SubscriptionEntity? entity,
    List<SubscriptionProduct>? products,
  }) =>
      SubscriptionState(
        entity: entity ?? this.entity,
        products: products ?? this.products,
      );
}
