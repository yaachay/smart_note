import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/firebase/firebase_initializer.dart';
import 'package:smart_note/core/firebase/firebase_providers.dart';
import 'package:smart_note/core/firebase/google_login_service.dart';
import 'package:smart_note/core/storage/storage.dart';

import 'user.dart';

const _currentUserKey = 'current_user';

class AuthService {
  const AuthService(this._googleLoginService, this._usersBox);

  final GoogleLoginService _googleLoginService;
  final Box<User> _usersBox;

  Stream<User?> get authStateChanges =>
      _googleLoginService.authStateChanges.asyncMap(_saveFirebaseUser);

  Future<User?> signInWithGoogle() async {
    final firebaseUser = await _googleLoginService.signInWithGoogle();
    if (firebaseUser == null) return null;

    final user = _fromFirebaseUser(firebaseUser);
    await _usersBox.put(_currentUserKey, user);
    return user;
  }

  Future<void> signOut() async {
    await _googleLoginService.signOut();
    await _usersBox.delete(_currentUserKey);
  }

  Future<User?> _saveFirebaseUser(firebase_auth.User? firebaseUser) async {
    if (firebaseUser == null) {
      await _usersBox.delete(_currentUserKey);
      return null;
    }

    final user = _fromFirebaseUser(firebaseUser);
    await _usersBox.put(_currentUserKey, user);
    return user;
  }

  User _fromFirebaseUser(firebase_auth.User firebaseUser) {
    return User(
      userId: firebaseUser.uid,
      userName: firebaseUser.displayName,
      userEmail: firebaseUser.email,
      photoURL: firebaseUser.photoURL,
      createdAt:
          firebaseUser.metadata.creationTime?.toUtc() ?? DateTime.now().toUtc(),
    );
  }
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    ref.watch(googleLoginServiceProvider),
    ref.watch(usersBoxProvider),
  ),
);

final authStateProvider = StreamProvider<User?>((ref) {
  if (!GoogleLoginService.isSupported || !FirebaseInitializer.isInitialized) {
    return Stream.value(null);
  }
  return ref.watch(authServiceProvider).authStateChanges;
});
