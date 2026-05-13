import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/subscription_entity.dart';

part 'subscription_model.freezed.dart';
part 'subscription_model.g.dart';

@freezed
class SubscriptionModel with _$SubscriptionModel {
  const factory SubscriptionModel({
    required String status,
    required String? plan,
    required String? expiresAt,
    required String? renewsAt,
    required String? storefront,
    required bool isEntitled,
  }) = _SubscriptionModel;

  const SubscriptionModel._();

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);

  SubscriptionEntity toEntity() => SubscriptionEntity(
        status: _parseStatus(status),
        plan: _parsePlan(plan),
        expiresAt: expiresAt != null ? DateTime.tryParse(expiresAt!) : null,
        renewsAt: renewsAt != null ? DateTime.tryParse(renewsAt!) : null,
        storefront: storefront,
        isEntitled: isEntitled,
      );

  static SubscriptionStatus _parseStatus(String s) =>
      SubscriptionStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => SubscriptionStatus.none,
      );

  static SubscriptionPlan? _parsePlan(String? s) {
    if (s == null) return null;
    return SubscriptionPlan.values.firstWhere(
      (e) => e.name == s,
      orElse: () => SubscriptionPlan.monthly,
    );
  }
}
