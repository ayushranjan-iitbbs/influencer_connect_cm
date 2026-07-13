// ⚠️ TEMPLATE ONLY — DO NOT USE AS-IS.
// Run:  flutterfire configure
// That generates lib/firebase_options.dart with your real project values.
// (This template exists so the repo compiles before you run the CLI; replace it.)
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: 'YOUR_API_KEY',
        appId: 'YOUR_APP_ID',
        messagingSenderId: 'YOUR_SENDER_ID',
        projectId: 'YOUR_PROJECT_ID',
        storageBucket: 'YOUR_BUCKET.appspot.com',
      );
}
