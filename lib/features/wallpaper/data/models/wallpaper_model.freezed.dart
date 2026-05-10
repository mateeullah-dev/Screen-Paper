// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallpaper_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

WallpaperModel _$WallpaperModelFromJson(Map<String, dynamic> json) {
  return _WallpaperModel.fromJson(json);
}

/// @nodoc
mixin _$WallpaperModel {
  String get id => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'alt_description')
  String? get altDescription => throw _privateConstructorUsedError;
  WallpaperUrlsModel get urls => throw _privateConstructorUsedError;
  WallpaperUserModel get user => throw _privateConstructorUsedError;
  int get likes => throw _privateConstructorUsedError;
  String get color => throw _privateConstructorUsedError;

  /// Serializes this WallpaperModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WallpaperModelCopyWith<WallpaperModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WallpaperModelCopyWith<$Res> {
  factory $WallpaperModelCopyWith(
    WallpaperModel value,
    $Res Function(WallpaperModel) then,
  ) = _$WallpaperModelCopyWithImpl<$Res, WallpaperModel>;
  @useResult
  $Res call({
    String id,
    String? description,
    @JsonKey(name: 'alt_description') String? altDescription,
    WallpaperUrlsModel urls,
    WallpaperUserModel user,
    int likes,
    String color,
  });

  $WallpaperUrlsModelCopyWith<$Res> get urls;
  $WallpaperUserModelCopyWith<$Res> get user;
}

/// @nodoc
class _$WallpaperModelCopyWithImpl<$Res, $Val extends WallpaperModel>
    implements $WallpaperModelCopyWith<$Res> {
  _$WallpaperModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? description = freezed,
    Object? altDescription = freezed,
    Object? urls = null,
    Object? user = null,
    Object? likes = null,
    Object? color = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            altDescription: freezed == altDescription
                ? _value.altDescription
                : altDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            urls: null == urls
                ? _value.urls
                : urls // ignore: cast_nullable_to_non_nullable
                      as WallpaperUrlsModel,
            user: null == user
                ? _value.user
                : user // ignore: cast_nullable_to_non_nullable
                      as WallpaperUserModel,
            likes: null == likes
                ? _value.likes
                : likes // ignore: cast_nullable_to_non_nullable
                      as int,
            color: null == color
                ? _value.color
                : color // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WallpaperUrlsModelCopyWith<$Res> get urls {
    return $WallpaperUrlsModelCopyWith<$Res>(_value.urls, (value) {
      return _then(_value.copyWith(urls: value) as $Val);
    });
  }

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WallpaperUserModelCopyWith<$Res> get user {
    return $WallpaperUserModelCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$WallpaperModelImplCopyWith<$Res>
    implements $WallpaperModelCopyWith<$Res> {
  factory _$$WallpaperModelImplCopyWith(
    _$WallpaperModelImpl value,
    $Res Function(_$WallpaperModelImpl) then,
  ) = __$$WallpaperModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? description,
    @JsonKey(name: 'alt_description') String? altDescription,
    WallpaperUrlsModel urls,
    WallpaperUserModel user,
    int likes,
    String color,
  });

  @override
  $WallpaperUrlsModelCopyWith<$Res> get urls;
  @override
  $WallpaperUserModelCopyWith<$Res> get user;
}

/// @nodoc
class __$$WallpaperModelImplCopyWithImpl<$Res>
    extends _$WallpaperModelCopyWithImpl<$Res, _$WallpaperModelImpl>
    implements _$$WallpaperModelImplCopyWith<$Res> {
  __$$WallpaperModelImplCopyWithImpl(
    _$WallpaperModelImpl _value,
    $Res Function(_$WallpaperModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? description = freezed,
    Object? altDescription = freezed,
    Object? urls = null,
    Object? user = null,
    Object? likes = null,
    Object? color = null,
  }) {
    return _then(
      _$WallpaperModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        altDescription: freezed == altDescription
            ? _value.altDescription
            : altDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        urls: null == urls
            ? _value.urls
            : urls // ignore: cast_nullable_to_non_nullable
                  as WallpaperUrlsModel,
        user: null == user
            ? _value.user
            : user // ignore: cast_nullable_to_non_nullable
                  as WallpaperUserModel,
        likes: null == likes
            ? _value.likes
            : likes // ignore: cast_nullable_to_non_nullable
                  as int,
        color: null == color
            ? _value.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$WallpaperModelImpl implements _WallpaperModel {
  const _$WallpaperModelImpl({
    required this.id,
    this.description,
    @JsonKey(name: 'alt_description') this.altDescription,
    required this.urls,
    required this.user,
    required this.likes,
    required this.color,
  });

  factory _$WallpaperModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WallpaperModelImplFromJson(json);

  @override
  final String id;
  @override
  final String? description;
  @override
  @JsonKey(name: 'alt_description')
  final String? altDescription;
  @override
  final WallpaperUrlsModel urls;
  @override
  final WallpaperUserModel user;
  @override
  final int likes;
  @override
  final String color;

  @override
  String toString() {
    return 'WallpaperModel(id: $id, description: $description, altDescription: $altDescription, urls: $urls, user: $user, likes: $likes, color: $color)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WallpaperModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.altDescription, altDescription) ||
                other.altDescription == altDescription) &&
            (identical(other.urls, urls) || other.urls == urls) &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.likes, likes) || other.likes == likes) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    description,
    altDescription,
    urls,
    user,
    likes,
    color,
  );

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WallpaperModelImplCopyWith<_$WallpaperModelImpl> get copyWith =>
      __$$WallpaperModelImplCopyWithImpl<_$WallpaperModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$WallpaperModelImplToJson(this);
  }
}

abstract class _WallpaperModel implements WallpaperModel {
  const factory _WallpaperModel({
    required final String id,
    final String? description,
    @JsonKey(name: 'alt_description') final String? altDescription,
    required final WallpaperUrlsModel urls,
    required final WallpaperUserModel user,
    required final int likes,
    required final String color,
  }) = _$WallpaperModelImpl;

  factory _WallpaperModel.fromJson(Map<String, dynamic> json) =
      _$WallpaperModelImpl.fromJson;

  @override
  String get id;
  @override
  String? get description;
  @override
  @JsonKey(name: 'alt_description')
  String? get altDescription;
  @override
  WallpaperUrlsModel get urls;
  @override
  WallpaperUserModel get user;
  @override
  int get likes;
  @override
  String get color;

  /// Create a copy of WallpaperModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WallpaperModelImplCopyWith<_$WallpaperModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

WallpaperUrlsModel _$WallpaperUrlsModelFromJson(Map<String, dynamic> json) {
  return _WallpaperUrlsModel.fromJson(json);
}

/// @nodoc
mixin _$WallpaperUrlsModel {
  String get thumb => throw _privateConstructorUsedError;
  String get regular => throw _privateConstructorUsedError;
  String get full => throw _privateConstructorUsedError;

  /// Serializes this WallpaperUrlsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WallpaperUrlsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WallpaperUrlsModelCopyWith<WallpaperUrlsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WallpaperUrlsModelCopyWith<$Res> {
  factory $WallpaperUrlsModelCopyWith(
    WallpaperUrlsModel value,
    $Res Function(WallpaperUrlsModel) then,
  ) = _$WallpaperUrlsModelCopyWithImpl<$Res, WallpaperUrlsModel>;
  @useResult
  $Res call({String thumb, String regular, String full});
}

/// @nodoc
class _$WallpaperUrlsModelCopyWithImpl<$Res, $Val extends WallpaperUrlsModel>
    implements $WallpaperUrlsModelCopyWith<$Res> {
  _$WallpaperUrlsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WallpaperUrlsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thumb = null,
    Object? regular = null,
    Object? full = null,
  }) {
    return _then(
      _value.copyWith(
            thumb: null == thumb
                ? _value.thumb
                : thumb // ignore: cast_nullable_to_non_nullable
                      as String,
            regular: null == regular
                ? _value.regular
                : regular // ignore: cast_nullable_to_non_nullable
                      as String,
            full: null == full
                ? _value.full
                : full // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$WallpaperUrlsModelImplCopyWith<$Res>
    implements $WallpaperUrlsModelCopyWith<$Res> {
  factory _$$WallpaperUrlsModelImplCopyWith(
    _$WallpaperUrlsModelImpl value,
    $Res Function(_$WallpaperUrlsModelImpl) then,
  ) = __$$WallpaperUrlsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String thumb, String regular, String full});
}

/// @nodoc
class __$$WallpaperUrlsModelImplCopyWithImpl<$Res>
    extends _$WallpaperUrlsModelCopyWithImpl<$Res, _$WallpaperUrlsModelImpl>
    implements _$$WallpaperUrlsModelImplCopyWith<$Res> {
  __$$WallpaperUrlsModelImplCopyWithImpl(
    _$WallpaperUrlsModelImpl _value,
    $Res Function(_$WallpaperUrlsModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of WallpaperUrlsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thumb = null,
    Object? regular = null,
    Object? full = null,
  }) {
    return _then(
      _$WallpaperUrlsModelImpl(
        thumb: null == thumb
            ? _value.thumb
            : thumb // ignore: cast_nullable_to_non_nullable
                  as String,
        regular: null == regular
            ? _value.regular
            : regular // ignore: cast_nullable_to_non_nullable
                  as String,
        full: null == full
            ? _value.full
            : full // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$WallpaperUrlsModelImpl implements _WallpaperUrlsModel {
  const _$WallpaperUrlsModelImpl({
    required this.thumb,
    required this.regular,
    required this.full,
  });

  factory _$WallpaperUrlsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WallpaperUrlsModelImplFromJson(json);

  @override
  final String thumb;
  @override
  final String regular;
  @override
  final String full;

  @override
  String toString() {
    return 'WallpaperUrlsModel(thumb: $thumb, regular: $regular, full: $full)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WallpaperUrlsModelImpl &&
            (identical(other.thumb, thumb) || other.thumb == thumb) &&
            (identical(other.regular, regular) || other.regular == regular) &&
            (identical(other.full, full) || other.full == full));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, thumb, regular, full);

  /// Create a copy of WallpaperUrlsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WallpaperUrlsModelImplCopyWith<_$WallpaperUrlsModelImpl> get copyWith =>
      __$$WallpaperUrlsModelImplCopyWithImpl<_$WallpaperUrlsModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$WallpaperUrlsModelImplToJson(this);
  }
}

abstract class _WallpaperUrlsModel implements WallpaperUrlsModel {
  const factory _WallpaperUrlsModel({
    required final String thumb,
    required final String regular,
    required final String full,
  }) = _$WallpaperUrlsModelImpl;

  factory _WallpaperUrlsModel.fromJson(Map<String, dynamic> json) =
      _$WallpaperUrlsModelImpl.fromJson;

  @override
  String get thumb;
  @override
  String get regular;
  @override
  String get full;

  /// Create a copy of WallpaperUrlsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WallpaperUrlsModelImplCopyWith<_$WallpaperUrlsModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

WallpaperUserModel _$WallpaperUserModelFromJson(Map<String, dynamic> json) {
  return _WallpaperUserModel.fromJson(json);
}

/// @nodoc
mixin _$WallpaperUserModel {
  String get name => throw _privateConstructorUsedError;
  String get username => throw _privateConstructorUsedError;

  /// Serializes this WallpaperUserModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WallpaperUserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WallpaperUserModelCopyWith<WallpaperUserModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WallpaperUserModelCopyWith<$Res> {
  factory $WallpaperUserModelCopyWith(
    WallpaperUserModel value,
    $Res Function(WallpaperUserModel) then,
  ) = _$WallpaperUserModelCopyWithImpl<$Res, WallpaperUserModel>;
  @useResult
  $Res call({String name, String username});
}

/// @nodoc
class _$WallpaperUserModelCopyWithImpl<$Res, $Val extends WallpaperUserModel>
    implements $WallpaperUserModelCopyWith<$Res> {
  _$WallpaperUserModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WallpaperUserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? name = null, Object? username = null}) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            username: null == username
                ? _value.username
                : username // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$WallpaperUserModelImplCopyWith<$Res>
    implements $WallpaperUserModelCopyWith<$Res> {
  factory _$$WallpaperUserModelImplCopyWith(
    _$WallpaperUserModelImpl value,
    $Res Function(_$WallpaperUserModelImpl) then,
  ) = __$$WallpaperUserModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String name, String username});
}

/// @nodoc
class __$$WallpaperUserModelImplCopyWithImpl<$Res>
    extends _$WallpaperUserModelCopyWithImpl<$Res, _$WallpaperUserModelImpl>
    implements _$$WallpaperUserModelImplCopyWith<$Res> {
  __$$WallpaperUserModelImplCopyWithImpl(
    _$WallpaperUserModelImpl _value,
    $Res Function(_$WallpaperUserModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of WallpaperUserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? name = null, Object? username = null}) {
    return _then(
      _$WallpaperUserModelImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _value.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$WallpaperUserModelImpl implements _WallpaperUserModel {
  const _$WallpaperUserModelImpl({required this.name, required this.username});

  factory _$WallpaperUserModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WallpaperUserModelImplFromJson(json);

  @override
  final String name;
  @override
  final String username;

  @override
  String toString() {
    return 'WallpaperUserModel(name: $name, username: $username)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WallpaperUserModelImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.username, username) ||
                other.username == username));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, username);

  /// Create a copy of WallpaperUserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WallpaperUserModelImplCopyWith<_$WallpaperUserModelImpl> get copyWith =>
      __$$WallpaperUserModelImplCopyWithImpl<_$WallpaperUserModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$WallpaperUserModelImplToJson(this);
  }
}

abstract class _WallpaperUserModel implements WallpaperUserModel {
  const factory _WallpaperUserModel({
    required final String name,
    required final String username,
  }) = _$WallpaperUserModelImpl;

  factory _WallpaperUserModel.fromJson(Map<String, dynamic> json) =
      _$WallpaperUserModelImpl.fromJson;

  @override
  String get name;
  @override
  String get username;

  /// Create a copy of WallpaperUserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WallpaperUserModelImplCopyWith<_$WallpaperUserModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
