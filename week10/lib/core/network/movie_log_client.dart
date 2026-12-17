import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_token_storage.dart';

const String _baseUrl = 'https://workbook.devnoco.com';

Dio createPublicMovieLogClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'accept': 'application/json',
      },
    ),
  );

  _allowWorkbookExpiredCertificate(dio);
  _addLogInterceptor(dio);

  return dio;
}

Dio createAuthMovieLogClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'accept': 'application/json',
      },
    ),
  );

  _allowWorkbookExpiredCertificate(dio);

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken =
            await SecureTokenStorage.readAccessToken();

        if (accessToken != null &&
            accessToken.isNotEmpty) {
          options.headers['Authorization'] =
              'Bearer $accessToken';
        }

        handler.next(options);
      },
    ),
  );

  _addLogInterceptor(dio);

  return dio;
}

/// TEMPORARY:
/// workbook.devnoco.com의 만료된 인증서 때문에
/// 10주차 릴리스 테스트를 진행하기 위한 임시 우회.
/// 테스트 완료 후 반드시 제거할 것.
void _allowWorkbookExpiredCertificate(Dio dio) {
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();

      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        return host == 'workbook.devnoco.com';
      };

      return client;
    },
  );
}

void _addLogInterceptor(Dio dio) {
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: true,
      ),
    );
  }
}