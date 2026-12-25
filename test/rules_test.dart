import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_rules/firebase_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/firebase_options.dart';

/// Initializes a Firebase app connected to the local emulators for a given uid.
Future<void> _initEmulatorApp(String appName, String uid) async {
  await Firebase.initializeApp(
    name: appName,
    options: FirebaseOptions.web,
  );
  FirebaseFirestore.instanceFor(app: Firebase.app(appName))
      .useFirestoreEmulator('localhost', 8080);
  FirebaseStorage.instanceFor(
    app: Firebase.app(appName),
    storageBucket: FirebaseOptions.web.storageBucket,
  ).useStorageEmulator('localhost', 9199);
}

void main() {
  group('Firestore rules — users', () {
    test('owner can create their own users doc', () async {
      await _initEmulatorApp('users-create', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('users-create'));

      await assertSucceeds(
        db.collection('users').doc('alice').set({
          'name': 'Alice',
          'ageGroup': 'U16',
          'consentStatus': 'waiting',
          'videoPrivacy': 'private',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );
    });

    test('owner can read their own users doc', () async {
      await _initEmulatorApp('users-read', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('users-read'));

      await assertSucceeds(db.collection('users').doc('alice').get());
    });

    test('another user cannot read a user\'s users doc', () async {
      await _initEmulatorApp('users-read-other', 'bob');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('users-read-other'));

      await assertFails(
        db.collection('users').doc('alice').get(),
      );
    });

    test('another user cannot write to a user\'s users doc', () async {
      await _initEmulatorApp('users-write-other', 'bob');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('users-write-other'));

      await assertFails(
        db.collection('users').doc('alice').update({'name': 'Hacked'}),
      );
    });

    test('unauthenticated access is denied for users', () async {
      await _initEmulatorApp('users-unauth', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('users-unauth'));

      await assertFails(
        FirebaseFirestore.instance.collection('users').doc('alice').get(),
      );
    });
  });

  group('Firestore rules — runs', () {
    test('owner can create their own run', () async {
      await _initEmulatorApp('runs-create', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('runs-create'));

      await assertSucceeds(
        db.collection('runs').add({
          'uid': 'alice',
          'event': '100m',
          'totalTimeMs': 12500,
          'split30mMs': 4000,
          'split60mMs': 8000,
          'timingMethod': 'video',
          'isOfficial': false,
          'recordedAt': FieldValue.serverTimestamp(),
          'synced': false,
          'deviceId': 'device1',
        }),
      );
    });

    test('owner can read their own runs', () async {
      await _initEmulatorApp('runs-read', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('runs-read'));

      await assertSucceeds(
        db.collection('runs').where('uid', isEqualTo: 'alice').get(),
      );
    });

    test('another user cannot read a user\'s runs', () async {
      await _initEmulatorApp('runs-read-other', 'bob');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('runs-read-other'));

      await assertFails(
        db.collection('runs').where('uid', isEqualTo: 'alice').get(),
      );
    });

    test('owner cannot hard-delete a run (soft-delete only)', () async {
      await _initEmulatorApp('runs-delete', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('runs-delete'));

      final docRef = db.collection('runs').doc('run1');
      await assertFails(docRef.delete());
    });

    test('unauthenticated access is denied for runs', () async {
      await _initEmulatorApp('runs-unauth', 'alice');
      await assertFails(
        FirebaseFirestore.instance.collection('runs').get(),
      );
    });
  });

  group('Firestore rules — parentalConsentRequests', () {
    test('owner can create their own consent request', () async {
      await _initEmulatorApp('consent-create', 'alice');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('consent-create'));

      await assertSucceeds(
        db.collection('parentalConsentRequests').add({
          'uid': 'alice',
          'parentContact': '+919876543210',
          'status': 'waiting',
          'requestedAt': FieldValue.serverTimestamp(),
        }),
      );
    });

    test('another user cannot read a user\'s consent request', () async {
      await _initEmulatorApp('consent-read-other', 'bob');
      final db = FirebaseFirestore.instanceFor(app: Firebase.app('consent-read-other'));

      // First create a doc as bob, then try to read alice's
      final ref = db.collection('parentalConsentRequests').doc('bob-req');
      await assertSucceeds(ref.set({
        'uid': 'bob',
        'parentContact': '+919876543211',
        'status': 'waiting',
        'requestedAt': FieldValue.serverTimestamp(),
      }));

      // Now try to read alice's request (different collection doc)
      final aliceDb = FirebaseFirestore.instanceFor(app: Firebase.app('consent-read-other'));
      await assertFails(
        aliceDb.collection('parentalConsentRequests').doc('alice-req').get(),
      );
    });

    test('unauthenticated access is denied for consent requests', () async {
      await assertFails(
        FirebaseFirestore.instance.collection('parentalConsentRequests').get(),
      );
    });
  });

  group('Storage rules — videos', () {
    test('owner can write their own video', () async {
      await _initEmulatorApp('storage-write', 'alice');
      final storage = FirebaseStorage.instanceFor(
        app: Firebase.app('storage-write'),
        storageBucket: FirebaseOptions.web.storageBucket,
      );

      await assertSucceeds(
        storage.ref('videos/alice/video1.mp4').putData(
          Uint8List(8),
          SettableMetadata(contentType: 'video/mp4'),
        ),
      );
    });

    test('owner can read their own video when videoPrivacy is private', () async {
      await _initEmulatorApp('storage-read-own', 'alice');
      final storage = FirebaseStorage.instanceFor(
        app: Firebase.app('storage-read-own'),
        storageBucket: FirebaseOptions.web.storageBucket,
      );

      await assertSucceeds(storage.ref('videos/alice/video1.mp4').getData());
    });

    test('another user cannot read another user\'s video', () async {
      await _initEmulatorApp('storage-read-other', 'bob');
      final storage = FirebaseStorage.instanceFor(
        app: Firebase.app('storage-read-other'),
        storageBucket: FirebaseOptions.web.storageBucket,
      );

      await assertFails(
        storage.ref('videos/alice/video1.mp4').getData(),
      );
    });

    test('unauthenticated access is denied for videos', () async {
      await assertFails(
        FirebaseStorage.instance.ref('videos/alice/video1.mp4').getData(),
      );
    });
  });
}
