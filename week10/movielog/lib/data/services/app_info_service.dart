import 'package:package_info_plus/package_info_plus.dart';

/// 설치된 앱의 버전 정보를 읽습니다.
///
/// `pubspec.yaml`의 `version: 1.0.0+1`이 빌드할 때 Android versionName/versionCode,
/// iOS CFBundleShortVersionString/CFBundleVersion으로 들어가고, 실행 중에는 이 값을 읽어 옵니다.
class AppInfoService {
  /// 예: `1.0.0 (1)`
  Future<String> getVersionLabel() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }
}
