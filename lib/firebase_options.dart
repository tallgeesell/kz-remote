import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// 공개 소스에는 Firebase 설정이 없다. 직접 쓰려면 `flutterfire configure`로 다시 만든다.
class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform => null;
}
