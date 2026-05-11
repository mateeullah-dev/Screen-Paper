import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../../domain/entities/user_entity.dart';

extension FirebaseUserMapper on firebase_auth.User {
  UserEntity toEntity() => UserEntity(
        id: uid,
        name: displayName ?? '',
        email: email ?? '',
        emailVerified: emailVerified,
        avatarUrl: photoURL,
      );
}
