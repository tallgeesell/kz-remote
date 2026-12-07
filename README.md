# KZ remote

PS5·PS4 리모트 플레이 앱 (Android · iOS, Flutter). Remote play app for PS5/PS4 on Android and iOS.

- 스토어: Google Play `com.tataku.kzplay` · App Store "KZ remote"
- 개인정보처리방침·고객지원: https://kzremote.pages.dev/

## 라이선스 / License

GNU Affero General Public License v3.0 (AGPL-3.0). See [LICENSE](LICENSE) if present and the upstream
[chiaki-ng](https://github.com/streetpea/chiaki-ng) project, on which the remote-play engine is based.

KZ remote is an unofficial app and is not affiliated with Sony Interactive Entertainment.
"PlayStation", "PS5", "PS4", "DualSense" and "DUALSHOCK" are trademarks of Sony Interactive Entertainment Inc.

## 빌드 / Build

```sh
git clone --recursive <this repo>
cd third_party/chiaki-ng && git apply ../../patches/chiaki-ng-kzplay.patch && cd ../..   # KZ remote 수정분 / our changes
flutter pub get
zsh native/ios/build_xcframework.sh && flutter clean   # iOS만: 원격 플레이 엔진(KzPlayCore.xcframework) 먼저 빌드 / iOS only, build the engine first
flutter run
```

- 필요 도구 / Requirements: Flutter, Xcode, CMake, Ninja (`brew install cmake ninja`), Android NDK(안드로이드 빌드 시 Gradle이 자동으로 엔진을 빌드합니다).

- 운영 설정값(`lib/core/secrets.dart`, Firebase 설정, AdMob ID)은 공개 소스에서 비워져 있습니다.
  비어 있으면 기기 보고·건의 접수·통계가 꺼지고 광고는 구글 테스트 광고로 나옵니다.
  Production config (Supabase RPC, Firebase, AdMob IDs) is blank in the public source; the app runs without it.
- 서명 키(`android/key.properties`, `upload-keystore.jks`)는 포함되지 않습니다. Signing keys are not included.
