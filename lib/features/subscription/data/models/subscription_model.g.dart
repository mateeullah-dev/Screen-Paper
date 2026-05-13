// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SubscriptionModelImpl _$$SubscriptionModelImplFromJson(
  Map<String, dynamic> json,
) => _$SubscriptionModelImpl(
  status: json['status'] as String,
  plan: json['plan'] as String?,
  expiresAt: json['expiresAt'] as String?,
  renewsAt: json['renewsAt'] as String?,
  storefront: json['storefront'] as String?,
  isEntitled: json['isEntitled'] as bool,
);

Map<String, dynamic> _$$SubscriptionModelImplToJson(
  _$SubscriptionModelImpl instance,
) => <String, dynamic>{
  'status': instance.status,
  'plan': instance.plan,
  'expiresAt': instance.expiresAt,
  'renewsAt': instance.renewsAt,
  'storefront': instance.storefront,
  'isEntitled': instance.isEntitled,
};
