import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user_entity.dart';

part 'auth_user_model.freezed.dart';
part 'auth_user_model.g.dart';

@freezed
class AuthUserModel with _$AuthUserModel {
  const factory AuthUserModel({
    required String id,
    required String name,
    required String email,
    required bool emailVerified,
    String? avatarUrl,
  }) = _AuthUserModel;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) =>
      _$AuthUserModelFromJson(json);
}

extension AuthUserModelX on AuthUserModel {
  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email,
        emailVerified: emailVerified,
        avatarUrl: avatarUrl,
      );
}
