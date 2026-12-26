import 'package:firebase_core/firebase_core.dart';

/// Placeholder Firebase configuration for CI analysis.
///
/// Replace these values with your real Firebase project configuration
/// before building or running the app. Do not commit real API keys or
/// credentials to this file.
class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    authDomain: 'ghost-race-dev.firebaseapp.com',
    projectId: 'ghost-race-dev',
    storageBucket: 'ghost-race-dev.appspot.com',
    messagingSenderId: 'YOUR_SENDER_ID',
    appId: 'YOUR_APP_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-sNAMQStGBHTtLmg27eT1dPTAaiRMZG0',
    appId: '1:966047126447:android:1017d38ecaf9c887ce555a',
    messagingSenderId: '966047126447',
    projectId: 'aiii-7bf2b',
    storageBucket: 'aiii-7bf2b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:ios:YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'ghost-race-dev',
    storageBucket: 'ghost-race-dev.appspot.com',
  );
}
