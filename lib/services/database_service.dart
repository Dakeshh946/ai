import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../models/run_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------- users ----------
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db
        .collection('users')
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 10));
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  Future<void> createUser(UserModel user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap())
        .timeout(const Duration(seconds: 10));
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  Stream<UserModel> userStream(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((d) => UserModel.fromDoc(d));

  // ---------- parental consent ----------
  Future<void> requestParentalConsent(String uid, String parentContact) async {
    await _db.collection('users').doc(uid).update({
      'consentStatus': 'waiting',
      'consentResendCount': FieldValue.increment(1),
    });
    await _db.collection('parentalConsentRequests').add({
      'uid': uid,
      'parentContact': parentContact,
      'status': 'waiting',
      'requestedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setConsentVerified(String uid) async {
    await _db.collection('users').doc(uid).update({
      'consentStatus': 'verified',
      'consentVerifiedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setConsentRejected(String uid) async {
    await _db.collection('users').doc(uid).update({
      'consentStatus': 'rejected',
      'consentRejectedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resendConsentRequest(String uid, String parentContact) async {
    final user = await getUser(uid);
    if (user == null) return;
    if (user.consentResendCount >= 3) {
      throw Exception('Resend limit reached');
    }
    await requestParentalConsent(uid, parentContact);
  }

  // ---------- runs ----------
  Future<void> createRun(RunModel run) async {
    await _db.collection('runs').add(run.toMap()..remove('id'));
  }

  Stream<List<RunModel>> userRuns(String uid) =>
      _db
          .collection('runs')
          .where('uid', isEqualTo: uid)
          .where('deletedAt', isNull: true)
          .orderBy('recordedAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((d) => RunModel.fromDoc(d)).toList());

  Future<void> softDeleteRun(String runId) async {
    await _db.collection('runs').doc(runId).update({
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- account deletion ----------
  Future<void> deleteAccountData(String uid) async {
    // Soft-delete user's runs (rules forbid hard delete)
    final runs = await _db.collection('runs').where('uid', isEqualTo: uid).get();
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final videoDirectoryPath =
        p.join(documentsDirectory.path, 'race_videos', uid);
    for (final doc in runs.docs) {
      final videoPath =
          (doc.data()['videoPath'] ?? doc.data()['videoStoragePath']) as String?;
      final normalizedVideoPath =
          videoPath == null ? null : p.normalize(videoPath);
      if (normalizedVideoPath != null &&
          p.isWithin(videoDirectoryPath, normalizedVideoPath)) {
        final videoFile = File(normalizedVideoPath);
        if (await videoFile.exists()) await videoFile.delete();
      }
      await doc.reference.update({'deletedAt': FieldValue.serverTimestamp()});
    }
    // Delete consent request
    final consents = await _db
        .collection('parentalConsentRequests')
        .where('uid', isEqualTo: uid)
        .get();
    for (final doc in consents.docs) {
      await doc.reference.delete();
    }
    // Soft-delete user doc (rules forbid hard delete on users)
    await _db.collection('users').doc(uid).update({
      'accountDeletedAt': FieldValue.serverTimestamp(),
    });
  }
}
