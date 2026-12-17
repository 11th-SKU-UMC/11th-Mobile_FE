# 10주차 릴리스 점검 기록

빌드 성공 / 설치 성공 / 실행 성공 / 기능 검증 성공을 나눠 기록합니다. 확인하지 않은 단계는 `미검증`으로 적습니다.

## 앱 정보

| 항목 | 값 | 위치 |
| --- | --- | --- |
| 앱 표시명 | MovieLog | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |
| 버전 | 1.0.0+1 (versionName 1.0.0, versionCode 1) | `pubspec.yaml` |
| Android namespace | com.makeus.movielog | `android/app/build.gradle.kts`, `MainActivity.kt` 경로·package |
| Android applicationId | com.makeus.movielog.app | `android/app/build.gradle.kts` |
| iOS Bundle ID | com.makeus.movielog.app (RunnerTests: `.RunnerTests`) | `ios/Runner.xcodeproj/project.pbxproj` |
| INTERNET 권한 | main Manifest에 선언 | `AndroidManifest.xml` |
| 앱 아이콘 | `flutter_launcher_icons` (원본 `assets/icon/app_icon.png`, 1024×1024) | `mipmap-*`, `AppIcon.appiconset` |
| 어댑티브 아이콘 (Challenge B) | 배경 `#FAF9F5`, 전경 `assets/icon/app_icon_foreground.png` | `mipmap-anydpi-v26/ic_launcher.xml` |
| 네이티브 Splash | `flutter_native_splash` (배경 `#FAF9F5`, 이미지 = 앱 아이콘, `android_12` 별도) | `drawable*/launch_background.xml`, `values-v31/styles.xml`, `LaunchScreen.storyboard` |

## 실행 흐름

```txt
OS 네이티브 Splash(flutter_native_splash) → Flutter 엔진 시작 → main() → 8주차 세션 확인 SplashScreen(/start) → 홈 또는 로그인
```

- Android 11 이하·iOS: `color` + `image`(앱 아이콘 원본)
- Android 12 이상: `android_12.color` + 런처 아이콘(시스템이 원형으로 잘라 표시)

## 검증 결과

| 단계 | 결과 | 증거 / 비고 |
| --- | --- | --- |
| `flutter analyze` | 성공 | No issues found |
| `flutter test` | 성공 | 133개 통과 (`test/week10_test.dart`: About 화면·릴리스 설정 점검 포함) |
| `.env` Git 제외 | 성공 | `git check-ignore -v .env` → `.gitignore` 규칙, `git ls-files .env` 결과 없음 |
| `.env` asset 포함 | 성공 | release APK 안에 `assets/flutter_assets/.env` 존재 (값은 확인·기록하지 않음) |
| upload keystore · `key.properties` Git 제외 | 성공 | keystore는 프로젝트 밖에 보관, `android/key.properties`는 `.gitignore` 대상 |
| `flutter build apk --release` | 성공 | `build/app/outputs/flutter-apk/app-release.apk` (55.7MB) |
| APK 서명 확인 | 성공 | `apksigner verify --print-certs` v2 서명, 인증서 SHA-256이 upload keystore(`keytool -list -v`) 지문과 일치 |
| 에뮬레이터 설치 | 성공 | Pixel 8 에뮬레이터 (Android 17 / API 37), `adb install -r` Success |
| 앱 실행 | 성공 | 네이티브 Splash → 로그인 화면 진입, 크래시 로그 없음 |
| 로그인 → 홈 → 검색 → 상세 → 즐겨찾기 등록/해제 → 마이페이지 → 앱 정보 → 로그아웃 → 보호 화면 차단 | 미검증 | 실제 계정으로 직접 진행 필요 (위젯 테스트로는 같은 흐름 확인) |
| 앱 정보 화면 (버전·TMDB 출처) | 미검증(실기기) | 위젯 테스트로 `버전 1.0.0 (1)`, TMDB 문구·로고, 뒤로가기 확인 |
| `flutter build appbundle --release` | 미검증 | 이번 주 Required 범위 아님 |
| iOS 무서명 빌드·시뮬레이터 (Challenge A) | 미검증 | Windows 환경이라 Xcode 사용 불가 |
| Play 내부 테스트 / TestFlight | 미검증 | 계정 권한 없음 (미션 범위 아님) |

## 트러블슈팅

```txt
문제 상황: 릴리스 설정 테스트에서 pubspec.yaml의 'version: 1.0.0+1' 줄을 찾지 못함
실행한 명령: flutter test test/week10_test.dart
사용한 플랫폼/기기: Windows 11
오류 메시지: does not contain '\nversion: 1.0.0+1\n'
확인한 파일: pubspec.yaml
원인: Windows에서 파일이 CRLF 줄바꿈으로 저장되어 '\n' 기준 비교가 실패
수정 내용: 테스트에서 파일을 읽을 때 '\r\n'을 '\n'으로 정규화
다시 실행한 명령: flutter test
결과: 전체 통과
남은 미검증: 없음
```

```txt
문제 상황: 어댑티브 아이콘 로고가 지나치게 작게 보일 수 있음
실행한 명령: dart run flutter_launcher_icons
사용한 플랫폼/기기: Windows 11, Pixel 8 에뮬레이터
오류 메시지: 없음 (생성된 ic_launcher.xml 확인 중 발견)
확인한 파일: android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
원인: flutter_launcher_icons가 전경 이미지에 16% inset을 추가로 적용하는데, 전경 원본에도 여백을 크게 두어 로고가 이중으로 줄어듦
수정 내용: inset을 고려해 전경 원본의 로고를 키움 (inset 적용 후 대각선 60%, 원형 안전 영역 61% 이내)
다시 실행한 명령: dart run flutter_launcher_icons, flutter build apk --release
결과: 아이콘 재생성 및 APK 재빌드 성공, 서명 지문 동일
남은 미검증: 실기기 홈 화면에서 여러 아이콘 모양으로 잘림 여부 확인
```

## 비고

- TMDB 로고(`assets/logos/tmdb_logo.png`)는 TMDB 공식 로고(blue short) SVG를 색상·비율 변경 없이 PNG로 변환해 사용했습니다.
- `.env`의 TMDB Read Access Token은 APK 안에 그대로 포함되므로 release APK를 공유하면 토큰도 함께 전달됩니다. 실제 서비스에서는 서버를 거쳐 호출해야 합니다.
- 캡처·PR에는 토큰, JWT, 비밀번호, keystore 경로, 개인 이메일을 노출하지 않습니다.
