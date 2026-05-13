// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$SubscriptionEntity {
  SubscriptionStatus get status => throw _privateConstructorUsedError;
  SubscriptionPlan? get plan => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;
  DateTime? get renewsAt =>
      throw _privateConstructorUsedError; // 'google' — only storefront supported in v1
  String? get storefront => throw _privateConstructorUsedError;
  bool get isEntitled => throw _privateConstructorUsedError;

  /// Create a copy of SubscriptionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SubscriptionEntityCopyWith<SubscriptionEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SubscriptionEntityCopyWith<$Res> {
  factory $SubscriptionEntityCopyWith(
    SubscriptionEntity value,
    $Res Function(SubscriptionEntity) then,
  ) = _$SubscriptionEntityCopyWithImpl<$Res, SubscriptionEntity>;
  @useResult
  $Res call({
    SubscriptionStatus status,
    SubscriptionPlan? plan,
    DateTime? expiresAt,
    DateTime? renewsAt,
    String? storefront,
    bool isEntitled,
  });
}

/// @nodoc
class _$SubscriptionEntityCopyWithImpl<$Res, $Val extends SubscriptionEntity>
    implements $SubscriptionEntityCopyWith<$Res> {
  _$SubscriptionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SubscriptionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? plan = freezed,
    Object? expiresAt = freezed,
    Object? renewsAt = freezed,
    Object? storefront = freezed,
    Object? isEntitled = null,
  }) {
    return _then(
      _value.copyWith(
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as SubscriptionStatus,
            plan: freezed == plan
                ? _value.plan
                : plan // ignore: cast_nullable_to_non_nullable
                      as SubscriptionPlan?,
            expiresAt: freezed == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            renewsAt: freezed == renewsAt
                ? _value.renewsAt
                : renewsAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            storefront: freezed == storefront
                ? _value.storefront
                : storefront // ignore: cast_nullable_to_non_nullable
                      as String?,
            isEntitled: null == isEntitled
                ? _value.isEntitled
                : isEntitled // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SubscriptionEntityImplCopyWith<$Res>
    implements $SubscriptionEntityCopyWith<$Res> {
  factory _$$SubscriptionEntityImplCopyWith(
    _$SubscriptionEntityImpl value,
    $Res Function(_$SubscriptionEntityImpl) then,
  ) = __$$SubscriptionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    SubscriptionStatus status,
    SubscriptionPlan? plan,
    DateTime? expiresAt,
    DateTime? renewsAt,
    String? storefront,
    bool isEntitled,
  });
}

/// @nodoc
class __$$SubscriptionEntityImplCopyWithImpl<$Res>
    extends _$SubscriptionEntityCopyWithImpl<$Res, _$SubscriptionEntityImpl>
    implements _$$SubscriptionEntityImplCopyWith<$Res> {
  __$$SubscriptionEntityImplCopyWithImpl(
    _$SubscriptionEntityImpl _value,
    $Res Function(_$SubscriptionEntityImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SubscriptionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? plan = freezed,
    Object? expiresAt = freezed,
    Object? renewsAt = freezed,
    Object? storefront = freezed,
    Object? isEntitled = null,
  }) {
    return _then(
      _$SubscriptionEntityImpl(
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as SubscriptionStatus,
        plan: freezed == plan
            ? _value.plan
            : plan // ignore: cast_nullable_to_non_nullable
                  as SubscriptionPlan?,
        expiresAt: freezed == expiresAt
            ? _value.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        renewsAt: freezed == renewsAt
            ? _value.renewsAt
            : renewsAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        storefront: freezed == storefront
            ? _value.storefront
            : storefront // ignore: cast_nullable_to_non_nullable
                  as String?,
        isEntitled: null == isEntitled
            ? _value.isEntitled
            : isEntitled // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$SubscriptionEntityImpl extends _SubscriptionEntity {
  const _$SubscriptionEntityImpl({
    required this.status,
    required this.plan,
    required this.expiresAt,
    required this.renewsAt,
    required this.storefront,
    required this.isEntitled,
  }) : super._();

  @override
  final SubscriptionStatus status;
  @override
  final SubscriptionPlan? plan;
  @override
  final DateTime? expiresAt;
  @override
  final DateTime? renewsAt;
  // 'google' — only storefront supported in v1
  @override
  final String? storefront;
  @override
  final bool isEntitled;

  @override
  String toString() {
    return 'SubscriptionEntity(status: $status, plan: $plan, expiresAt: $expiresAt, renewsAt: $renewsAt, storefront: $storefront, isEntitled: $isEntitled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubscriptionEntityImpl &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.plan, plan) || other.plan == plan) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.renewsAt, renewsAt) ||
                other.renewsAt == renewsAt) &&
            (identical(other.storefront, storefront) ||
                other.storefront == storefront) &&
            (identical(other.isEntitled, isEntitled) ||
                other.isEntitled == isEntitled));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    status,
    plan,
    expiresAt,
    renewsAt,
    storefront,
    isEntitled,
  );

  /// Create a copy of SubscriptionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubscriptionEntityImplCopyWith<_$SubscriptionEntityImpl> get copyWith =>
      __$$SubscriptionEntityImplCopyWithImpl<_$SubscriptionEntityImpl>(
        this,
        _$identity,
      );
}

abstract class _SubscriptionEntity extends SubscriptionEntity {
  const factory _SubscriptionEntity({
    required final SubscriptionStatus status,
    required final SubscriptionPlan? plan,
    required final DateTime? expiresAt,
    required final DateTime? renewsAt,
    required final String? storefront,
    required final bool isEntitled,
  }) = _$SubscriptionEntityImpl;
  const _SubscriptionEntity._() : super._();

  @override
  SubscriptionStatus get status;
  @override
  SubscriptionPlan? get plan;
  @override
  DateTime? get expiresAt;
  @override
  DateTime? get renewsAt; // 'google' — only storefront supported in v1
  @override
  String? get storefront;
  @override
  bool get isEntitled;

  /// Create a copy of SubscriptionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubscriptionEntityImplCopyWith<_$SubscriptionEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
