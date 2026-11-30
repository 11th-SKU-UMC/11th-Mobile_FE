import 'package:flutter_test/flutter_test.dart';

import 'package:movielog/router/app_router.dart';
import 'package:movielog/view_models/auth_view_model.dart';

// 3주차의 "ProfileScreen 통계 표시" 테스트는 8주차 이후 앱이 /start(세션 확인)에서
// 시작하고 로그인 후에야 마이페이지가 보이게 바뀌어 더 이상 맞지 않습니다.
// 10주차에는 릴리스 전에 꼭 지켜야 하는 "인증 상태별 화면 이동 규칙"을 검증합니다.
void main() {
  group('AppRouter.authRedirect', () {
    test('세션 확인 중이거나 확인 실패면 /start 에 머문다', () {
      for (final status in [
        AuthStatus.initializing,
        AuthStatus.retryRequired,
      ]) {
        expect(AppRouter.authRedirect(status, '/start'), isNull);
        expect(AppRouter.authRedirect(status, '/home'), '/start');
        expect(AppRouter.authRedirect(status, '/login'), '/start');
      }
    });

    test('로그아웃 또는 로그인 요청 중에는 공개 화면만 허용한다', () {
      for (final status in [
        AuthStatus.signedOut,
        AuthStatus.authenticating,
      ]) {
        expect(AppRouter.authRedirect(status, '/login'), isNull);
        expect(AppRouter.authRedirect(status, '/signup'), isNull);
        expect(AppRouter.authRedirect(status, '/home'), '/login');
        expect(AppRouter.authRedirect(status, '/my/about'), '/login');
        expect(AppRouter.authRedirect(status, '/start'), '/login');
      }
    });

    test('로그인된 상태에서는 시작·로그인·회원가입 화면을 홈으로 보낸다', () {
      expect(AppRouter.authRedirect(AuthStatus.signedIn, '/start'), '/home');
      expect(AppRouter.authRedirect(AuthStatus.signedIn, '/login'), '/home');
      expect(AppRouter.authRedirect(AuthStatus.signedIn, '/signup'), '/home');
      expect(AppRouter.authRedirect(AuthStatus.signedIn, '/my'), isNull);
      expect(AppRouter.authRedirect(AuthStatus.signedIn, '/my/about'), isNull);
    });
  });

  group('AppRouter.indexFromLocation', () {
    test('경로에 맞는 하단 탭 번호를 돌려준다', () {
      expect(AppRouter.indexFromLocation('/home'), 0);
      expect(AppRouter.indexFromLocation('/movies'), 1);
      expect(AppRouter.indexFromLocation('/movies/123'), 1);
      expect(AppRouter.indexFromLocation('/my'), 2);
      expect(AppRouter.indexFromLocation('/my/about'), 2);
    });
  });
}
