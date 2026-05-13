import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../../core/errors/app_exception.dart';
import '../models/subscription_model.dart';

// Play Store product IDs — must match what is configured in Google Play Console.
abstract final class SubscriptionProductIds {
  static const monthly = 'sub_monthly';
  static const yearly = 'sub_yearly';
  static const all = {monthly, yearly};
}

abstract interface class SubscriptionRemoteDataSource {
  Future<SubscriptionModel> getEntitlement();
  Stream<SubscriptionModel> watchEntitlement();
  Future<List<ProductDetails>> getProducts();
  Future<void> purchase(ProductDetails product);
  Future<void> restore();
  Future<void> verifyPurchase(PurchaseDetails details);
}

class SubscriptionRemoteDataSourceImpl
    implements SubscriptionRemoteDataSource {
  SubscriptionRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required InAppPurchase? iap,
  })  : _firestore = firestore,
        _auth = auth,
        _iap = iap;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final InAppPurchase? _iap;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _subDoc(String uid) =>
      _firestore.collection('users').doc(uid).collection('subscription').doc('current');

  @override
  Future<SubscriptionModel> getEntitlement() async {
    final uid = _uid;
    if (uid == null) return _emptyModel();
    try {
      final snap = await _subDoc(uid).get();
      if (!snap.exists || snap.data() == null) {
        return _emptyModel();
      }
      return SubscriptionModel.fromJson(snap.data()!);
    } on FirebaseException catch (e) {
      throw NetworkException(e.message ?? 'Firestore error.');
    }
  }

  @override
  Stream<SubscriptionModel> watchEntitlement() {
    final uid = _uid;
    if (uid == null) return Stream.value(_emptyModel());
    try {
      return _subDoc(uid).snapshots().map((snap) {
        if (!snap.exists || snap.data() == null) return _emptyModel();
        return SubscriptionModel.fromJson(snap.data()!);
      });
    } on FirebaseException catch (e) {
      throw NetworkException(e.message ?? 'Firestore stream error.');
    }
  }

  @override
  Future<List<ProductDetails>> getProducts() async {
    if (_iap == null) throw const NetworkException('Play Store unavailable.');
    final available = await _iap.isAvailable();
    if (!available) throw const NetworkException('Play Store unavailable.');

    final response = await _iap.queryProductDetails(SubscriptionProductIds.all);
    if (response.error != null) {
      throw NetworkException(response.error!.message);
    }
    return response.productDetails;
  }

  @override
  Future<void> purchase(ProductDetails product) async {
    if (_iap == null) throw const NetworkException('Play Store unavailable.');
    final available = await _iap.isAvailable();
    if (!available) throw const NetworkException('Play Store unavailable.');

    final param = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  @override
  Future<void> restore() async {
    if (_iap == null) throw const NetworkException('Play Store unavailable.');
    await _iap.restorePurchases();
  }

  @override
  Future<void> verifyPurchase(PurchaseDetails details) async {
    if (_iap == null) return;
    await _iap.completePurchase(details);
  }

  SubscriptionModel _emptyModel() => const SubscriptionModel(
        status: 'none',
        plan: null,
        expiresAt: null,
        renewsAt: null,
        storefront: null,
        isEntitled: false,
      );
}
