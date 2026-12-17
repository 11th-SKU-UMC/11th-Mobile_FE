import 'package:go_router/go_router.dart';

import '../screens/start_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/movie_list_screen.dart';
import '../screens/movie_detail_screen.dart';
import '../screens/my_page_screen.dart';
import '../screens/my_ratings_screen.dart';
import '../screens/login_screen.dart';
import '../screens/my_favorites_screen.dart';
import '../screens/movie_search_screen.dart';
import '../screens/about_screen.dart';

import '../data/models/tmdb_movie_dto.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../view_models/my_ratings_view_model.dart';

import '../data/services/rating_api_service.dart';
import '../view_models/movie_detail_view_model.dart';
import '../view_models/learning_member_session.dart';
import '../view_models/my_favorites_view_model.dart';
import '../view_models/movie_search_view_model.dart';

import '../data/services/tmdb_movie_service.dart';
import '../data/services/favorite_api_service.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (context, state) => const StartScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/movies',
        builder: (context, state) => const MovieListScreen(),
      ),

      GoRoute(
        path: '/movies/search',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (context) => MovieSearchViewModel(
              context.read<TmdbMovieService>(),
            ),
            child: const MovieSearchScreen(),
          );
        },
      ),

      GoRoute(
        path: '/movies/:movieId',
        builder: (context, state) {
          final movieId = int.tryParse(
            state.pathParameters['movieId'] ?? '',
          );

          final movie = state.extra is TmdbMovieDto
              ? state.extra as TmdbMovieDto
              : null;

          if (movieId == null || movieId < 1) {
            return const Scaffold(
              body: Center(
                child: Text('영화 ID가 올바르지 않습니다.'),
              ),
            );
          }

          if (movie == null) {
            return const Scaffold(
              body: Center(
                child: Text('영화 정보를 불러오지 못했습니다.'),
              ),
            );
          }

          return ChangeNotifierProvider(
            create: (context) => MovieDetailViewModel(
              context.read<RatingApiService>(),
              context.read<FavoriteApiService>(),
              context.read<LearningMemberSession>().memberId,
              movie,
            )..loadFavorite(),
            child: MovieDetailScreen(
              movieId: movieId,
              movie: movie,
            ),
          );
        },
      ),
      GoRoute(
        path: '/my',
        builder: (context, state) =>
            const MyPageScreen(),
      ),

      GoRoute(
        path: '/my/ratings',
        builder: (context, state) {

          final memberId =
            context.read<LearningMemberSession>().memberId;

          if (memberId == null) {
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              body: const Center(
                child: Text('학습용 회원가입이 필요합니다.'),
              ),
            );
          }

          return ChangeNotifierProvider(
            create: (context) =>
                MyRatingsViewModel(
              ratingApiService:
                  context.read<RatingApiService>(),
              tmdbMovieService:
                  context.read<TmdbMovieService>(),
              memberId: memberId,
            )..loadRatings(),
            child: const MyRatingsScreen(),
          );
        },
      ),

      GoRoute(
        path: '/my/favorites',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (context) =>
                MyFavoritesViewModel(
                  context.read<FavoriteApiService>(),
                  context.read<TmdbMovieService>(),
                )..loadFavorites(),
            child: const MyFavoritesScreen(),
          );
        },
      ),

      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),

      GoRoute(
          path: '/login',
          builder: (context, state) =>
              const LoginScreen(),
        ),
    ],
  );
}
