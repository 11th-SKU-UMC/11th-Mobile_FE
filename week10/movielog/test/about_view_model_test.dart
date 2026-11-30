import 'package:flutter_test/flutter_test.dart';

import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/view_models/about_view_model.dart';

/// package_info_plus 대신 정해 둔 값을 돌려주는 가짜 Service입니다.
class _FakeAppInfoService implements AppInfoService {
  _FakeAppInfoService({this.label, this.error});

  final String? label;
  final Object? error;

  @override
  Future<String> getVersionLabel() async {
    if (error != null) throw error!;
    return label!;
  }
}

void main() {
  group('AboutViewModel', () {
    test('읽기 전에는 "확인 중..."을 보여 준다', () {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.0.0 (1)'));
      expect(vm.versionLabel, '확인 중...');
      vm.dispose();
    });

    test('load()가 성공하면 버전 문구로 바뀌고 화면에 알린다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.0.0 (1)'));
      var notified = 0;
      vm.addListener(() => notified++);

      await vm.load();

      expect(vm.versionLabel, '1.0.0 (1)');
      expect(notified, 1);
      vm.dispose();
    });

    test('버전을 읽지 못해도 예외 없이 "확인할 수 없음"으로 바뀐다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(error: Exception('fail')));

      await vm.load();

      expect(vm.versionLabel, '확인할 수 없음');
      vm.dispose();
    });

    test('읽는 도중 dispose돼도 notifyListeners 오류가 나지 않는다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.0.0 (1)'));

      final loading = vm.load();
      vm.dispose();

      await expectLater(loading, completes);
    });
  });
}
