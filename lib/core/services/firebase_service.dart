import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../firebase_options.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _initialized = false;
  bool get isReady => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      if (options.apiKey == 'YOUR_ANDROID_API_KEY' ||
          options.projectId == 'belajarku-demo') {
        _initialized = false;
        return;
      }

      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }

      await FirebaseAuth.instance.setLanguageCode('id');

      try {
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
      } catch (_) {

      }
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  FirebaseAuth? get auth => _initialized ? FirebaseAuth.instance : null;
  FirebaseFirestore? get firestore =>
      _initialized ? FirebaseFirestore.instance : null;
}
