import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';

String firebaseAuthErrorWithConfig(FirebaseAuthException error) {
  final options = Firebase.app().options;
  return '${error.message ?? error.code}\n'
      'Firebase API key: ${options.apiKey}\n'
      'Firebase project ID: ${options.projectId}';
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email + password.
  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  /// Sign up with email + password. Optionally creates the user profile doc.
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    UserModel? profile,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (profile != null) {
      await _db
          .collection('users')
          .doc(cred.user!.uid)
          .set(profile.toMap())
          .timeout(const Duration(seconds: 10));
    }
    return cred;
  }

  /// Sign in with phone via SMS OTP.
  Future<void> signInWithPhone(String phone, Function(String) codeSent,
      void Function(PhoneAuthCredential) completed,
      Function(FirebaseAuthException) failed) {
    return _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: completed,
      verificationFailed: failed,
      codeSent: (verificationId, _) => codeSent(verificationId),
      codeAutoRetrievalTimeout: (verificationId) => codeSent(verificationId),
    );
  }

  Future<UserCredential> confirmPhoneSignIn(
      String verificationId, String smsCode) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() => _auth.signOut();

  /// Deletes the Firebase Auth account.
  Future<void> deleteAuthAccount() async {
    await _auth.currentUser?.delete();
  }

  /// Re-authenticate required before account deletion.
  Future<void> reauthenticateWithEmail(
      String email, String password) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user signed in');
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }
}
