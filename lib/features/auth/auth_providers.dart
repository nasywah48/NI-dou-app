import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

bool _googleReady = false;

Future<void> _initGoogle() async {
  if (_googleReady) return;
  await GoogleSignIn.instance.initialize();
  _googleReady = true;
}

class AuthActions {
  AuthActions(this._auth);
  final FirebaseAuth _auth;

  Future<void> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const AuthFailure('Email dan kata sandi wajib diisi.');
    }
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(switch (e.code) {
        'invalid-email' => 'Format email tidak valid.',
        'user-disabled' => 'Akun ini dinonaktifkan.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'network-request-failed' => 'Tidak ada koneksi internet.',
        _ => 'Email atau kata sandi salah.',
      });
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return;
      }
      await _initGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure('Login Google gagal: token tidak ditemukan.');
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      debugPrint('GOOGLE LOGIN ERROR: ${e.code} | ${e.description}');
      throw AuthFailure('Login Google gagal (${e.code.name}).');
    } on FirebaseAuthException catch (e) {
      debugPrint('GOOGLE LOGIN ERROR: ${e.code} | ${e.message}');
      throw AuthFailure(switch (e.code) {
        'network-request-failed' => 'Tidak ada koneksi internet.',
        'account-exists-with-different-credential' =>
          'Email ini sudah terdaftar dengan cara login lain.',
        _ => 'Login Google gagal (${e.code}).',
      });
    }
  }
  
  Future<void> signOut() => _auth.signOut();
}

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authActionsProvider = Provider<AuthActions>(
  (ref) => AuthActions(ref.watch(firebaseAuthProvider)),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(authStateProvider).asData?.value,
);

final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider)?.uid,
);

final studentNameProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  final name = user?.displayName;
  if (name != null && name.trim().isNotEmpty) return name;
  final email = user?.email;
  if (email != null && email.contains('@')) return email.split('@').first;
  return 'Siswa';
});

final studentEmailProvider = Provider<String>(
  (ref) => ref.watch(currentUserProvider)?.email ?? '',
);