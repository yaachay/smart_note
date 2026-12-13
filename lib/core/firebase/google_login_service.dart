import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';

class GoogleLoginService {
  GoogleLoginService(this._firebaseAuth, this._googleSignIn);

  final firebase_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  static bool get isSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  Stream<firebase_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  Future<firebase_auth.User?> signInWithGoogle() async {
    if (kIsWeb) {
      final result = await _firebaseAuth.signInWithPopup(
        firebase_auth.GoogleAuthProvider(),
      );
      return result.user;
    }

    await (_initialization ??= _googleSignIn.initialize());

    try {
      final googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google Sign-In did not return an ID token.');
      }

      final credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final result = await _firebaseAuth.signInWithCredential(credential);
      return result.user;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (kIsWeb) {
      await _firebaseAuth.signOut();
      return;
    }

    await (_initialization ??= _googleSignIn.initialize());
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}
