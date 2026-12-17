import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/screens/about_screen.dart';
import 'package:movielog/screens/login_screen.dart';
import 'package:movielog/view_models/about_view_model.dart';

import 'test_app.dart';

Future<void> openAbout(WidgetTester tester) async {
  await tester.tap(find.text('마이').last);
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('앱 정보'));
  await tester.pumpAndSettle();
}

void main() {
  group('AboutViewModel', () {
    test('package_info_plus에서 읽은 버전 문구를 보여 준다', () async {
      final service = FakeAppInfoService(label: '1.0.0 (1)');
      final viewModel = AboutViewModel(service);
      expect(viewModel.versionLabel, AboutViewModel.loadingLabel);

      await viewModel.load();

      expect(viewModel.versionLabel, '1.0.0 (1)');
      expect(service.calls, 1);
    });

    test('버전을 읽지 못하면 화면 오류 대신 문구만 바꾼다', () async {
      final viewModel = AboutViewModel(FakeAppInfoService(fail: true));

      await viewModel.load();

      expect(viewModel.versionLabel, AboutViewModel.failedLabel);
    });

    test('읽는 중에 화면을 벗어나도(dispose) 늦은 결과가 오류를 내지 않는다', () async {
      final service = FakeAppInfoService()..gate = Completer<void>();
      final viewModel = AboutViewModel(service);
      var notified = 0;
      viewModel.addListener(() => notified++);

      final pending = viewModel.load();
      viewModel.dispose();
      service.gate!.complete();
      await pending;

      expect(notified, 0);
    });
  });

  group('앱 정보 화면', () {
    testWidgets('마이페이지 ⓘ → 앱 정보(버전·TMDB 출처) → 뒤로가기로 마이페이지', (tester) async {
      final app = TestApp(token: 'saved');
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      await openAbout(tester);

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('앱 정보'), findsOneWidget);
      expect(find.text('MovieLog'), findsOneWidget);
      expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
      expect(find.text(AboutScreen.tmdbNotice), findsOneWidget);
      expect(find.bySemanticsLabel('TMDB 로고'), findsOneWidget);
      // 자식 화면이므로 하단 NavigationBar가 보이지 않습니다.
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byTooltip('뒤로 가기'));
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsNothing);
      expect(find.text('내 프로필'), findsOneWidget);
    });

    testWidgets('버전을 읽지 못해도 TMDB 출처는 그대로 보인다', (tester) async {
      final app = TestApp(
        token: 'saved',
        appInfo: FakeAppInfoService(fail: true),
      );
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      await openAbout(tester);

      expect(find.text('버전 ${AboutViewModel.failedLabel}'), findsOneWidget);
      expect(find.text(AboutScreen.tmdbNotice), findsOneWidget);
    });

    testWidgets('로그아웃하면 앱 정보 등 보호 화면에 다시 들어갈 수 없다', (tester) async {
      final app = TestApp(token: 'saved');
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      await openAbout(tester);
      await tester.tap(find.byTooltip('뒤로 가기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      go(tester, AboutScreen.routePath);
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  // 릴리스 빌드에서만 드러나는 설정 누락을 테스트 단계에서 먼저 잡습니다.
  group('릴리스 설정', () {
    // Windows에서 CRLF로 저장된 파일도 같은 기준으로 비교합니다.
    String read(String path) =>
        File(path).readAsStringSync().replaceAll('\r\n', '\n');

    test('pubspec: 버전 1.0.0+1, 아이콘·Splash는 dev_dependencies, .env는 asset', () {
      final pubspec = read('pubspec.yaml');
      expect(pubspec, contains('\nversion: 1.0.0+1\n'));
      expect(pubspec, contains('image_path: "assets/icon/app_icon.png"'));
      expect(pubspec, contains('remove_alpha_ios: true'));
      expect(pubspec, contains('color: "#FAF9F5"'));
      expect(pubspec, contains('  - .env\n'));
      expect(pubspec, contains('  - assets/logos/\n'));

      final dev = pubspec.substring(pubspec.indexOf('dev_dependencies:'));
      expect(dev, contains('flutter_launcher_icons:'));
      expect(dev, contains('flutter_native_splash:'));
      final deps = pubspec.substring(0, pubspec.indexOf('dev_dependencies:'));
      expect(deps, contains('package_info_plus:'));
      expect(deps, isNot(contains('flutter_launcher_icons')));
    });

    test('Android: 앱 이름 MovieLog, INTERNET 권한, com.example이 남아 있지 않다', () {
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      expect(manifest, contains('android:label="MovieLog"'));
      expect(manifest, contains('android.permission.INTERNET'));

      final gradle = read('android/app/build.gradle.kts');
      expect(gradle, contains('namespace = "com.makeus.movielog"'));
      expect(gradle, contains('applicationId = "com.makeus.movielog.app"'));
      expect(gradle, isNot(contains('com.example')));

      final activity = File(
        'android/app/src/main/kotlin/com/makeus/movielog/MainActivity.kt',
      );
      expect(activity.existsSync(), isTrue);
      expect(
        activity.readAsStringSync(),
        startsWith('package com.makeus.movielog\n'),
      );
      expect(
        Directory('android/app/src/main/kotlin/com/example').existsSync(),
        isFalse,
      );
    });

    test('서명키·key.properties·.env는 Git에서 제외된다', () {
      final gitignore = read('.gitignore');
      for (final rule in [
        '.env',
        'android/key.properties',
        '*.jks',
        '*.keystore',
      ]) {
        expect(gitignore.split(RegExp(r'\r?\n')), contains(rule));
      }
    });

    test('About 화면 에셋과 앱 아이콘 원본이 있다', () {
      expect(File('assets/logos/tmdb_logo.png').existsSync(), isTrue);
      expect(File('assets/logos/movielog_logo.png').existsSync(), isTrue);
      expect(File('assets/icon/app_icon.png').existsSync(), isTrue);
      expect(File('assets/icon/app_icon_foreground.png').existsSync(), isTrue);
    });
  });
}
