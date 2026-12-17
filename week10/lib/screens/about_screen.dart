import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('앱 정보'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16),

              Text(
                'MovieLog',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                '영화 정보를 검색하고 평점과 즐겨찾기를 관리하는 학습용 애플리케이션입니다.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),

              SizedBox(height: 40),

              Text(
                '데이터 출처',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 16),

              Text(
                'TMDB (The Movie Database)',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 12),

              Text(
                'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                ),
              ),

              SizedBox(height: 40),

              Text(
                '앱 버전',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 12),

              Text(
                '1.0.0',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}