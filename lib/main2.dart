// lib/main.dart

import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 동일 레벨의 main_screen.dart Import
import 'main_screen.dart';

void main() => runApp(const MyApp());

// --- NEWSAPP WIDGET (로그인 상태 관리) ---
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _NewsAppState();
}

class _NewsAppState extends State<MyApp> {
  // ★ 로그인 상태를 관리하는 변수 (임시)
  bool _isLoggedIn = false;

  // 로그인 성공/실패 시 호출될 콜백 함수
  void _setLoggedIn(bool value) {
    setState(() {
      _isLoggedIn = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '돈구라미',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            scrolledUnderElevation: 0),
        textTheme: TextTheme(
          headlineSmall: TextStyle(
              color: Colors.grey.shade800,
              fontWeight: FontWeight.bold,
              fontSize: 20),
          titleLarge: TextStyle(
              color: Colors.grey.shade800,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
      ),
      // ★ 로그인 상태에 따라 보여줄 화면 분기 및 onLogout 콜백 전달
      home: _isLoggedIn
          ? MainScreen(onLogout: () => _setLoggedIn(false))
          : AuthScreen(onLoginSuccess: _setLoggedIn),
    );
  }
}
// -----------------------------------------


// --- WIDGET FOR AUTHENTICATION SCREEN (로그인 화면) ---
class AuthScreen extends StatelessWidget {
  final ValueChanged<bool> onLoginSuccess; // 로그인 성공 시 호출될 콜백

  const AuthScreen({super.key, required this.onLoginSuccess});

  // 임시 로그인 처리 함수
  void _handleLogin(BuildContext context) {
    // 임시로 어떤 값을 입력하든 로그인 성공 처리
    onLoginSuccess(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(flutter pub add firebase_auth
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'D.G.M.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 40),
            // 아이디 입력 필드
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '아이디 (이메일)',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: const Icon(Icons.person, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 비밀번호 입력 필드
            TextField(
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '비밀번호',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: const Icon(Icons.lock, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 32),
            // 로그인 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _handleLogin(context),
                child: const Text(
                  '로그인',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('회원가입 페이지로 이동하는 로직이 필요합니다.')),
                );
              },
              child: Text(
                '계정이 없으신가요? 회원가입',
                style: TextStyle(color: Colors.white.withOpacity(0.8)),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
// -----------------------------------------