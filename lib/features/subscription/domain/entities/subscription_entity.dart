import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_entity.freezed.dart';

enum SubscriptionStatus { none, trial, active, grace, expired, cancelled }

enum SubscriptionPlan { monthly, yearly }

@freezed
class SubscriptionEntity with _$SubscriptionEntity {
  const factory SubscriptionEntity({
    required SubscriptionStatus status,
    required SubscriptionPlan? plan,
    required DateTime? expiresAt,
    required DateTime? renewsAt,
    // 'google' — only storefront supported in v1
    required String? storefront,
    required bool isEntitled,
  }) = _SubscriptionEntity;

  const SubscriptionEntity._();

  static SubscriptionEntity get empty => const SubscriptionEntity(
        status: SubscriptionStatus.none,
        plan: null,
        expiresAt: null,
        renewsAt: null,
        storefront: null,
        isEntitled: false,
      );
}
