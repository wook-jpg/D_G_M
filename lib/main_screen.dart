// lib/main_screen.dart

import 'package:flutter/material.dart';
// 동일 레벨의 news_home_screen.dart Import
import 'news_home_screen.dart';

// --- WIDGET FOR MAIN SCREEN WITH BOTTOM NAV ---
class MainScreen extends StatefulWidget {
  final VoidCallback onLogout; // 로그아웃 콜백 추가

  const MainScreen({super.key, required this.onLogout});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1; // 초기 화면은 '홈' (인덱스 1)

  // 탭 목록을 동적으로 생성하여 onLogout 콜백을 MyPageTab에 전달
  List<Widget> get _widgetOptions => <Widget>[
    const WordTab(), // 인덱스 0: 단어
    const NewsHomeScreen(), // 인덱스 1: 홈
    MyPageTab(onLogout: widget.onLogout), // 인덱스 2: 마이페이지
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            activeIcon: Icon(Icons.menu_book),
            label: '학습',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: '홈',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '마이페이지',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        onTap: _onItemTapped,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
// -----------------------------------------


// --- WIDGET FOR WORD TAB (학습 탭) ---
class WordTab extends StatelessWidget {
  const WordTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> words = [
      '인플레이션',
      '금리 인상',
      '테이퍼링',
      'ESG 경영',
      '팬데믹',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('학습')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '최근 저장한 경제/시사 단어',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          // 임시 단어 리스트
          ...words.map((word) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: ListTile(
              title: Text(word,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('\'$word\' 상세 정보로 이동합니다.')),
                );
              },
            ),
          )).toList(),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('단어 추가 기능이 곧 업데이트됩니다.')),
              );
            },
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('새 단어 추가'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )
        ],
      ),
    );
  }
}
// -----------------------------------------


// --- WIDGET FOR MY PAGE TAB (마이페이지 탭) ---
class MyPageTab extends StatelessWidget {
  final VoidCallback onLogout; // 로그아웃 콜백 수신

  const MyPageTab({super.key, required this.onLogout});

  // 로그아웃 함수: 전달받은 콜백을 실행하여 main.dart의 상태를 변경함
  void _handleLogout() {
    onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('마이페이지')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 사용자 정보 섹션
          Row(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.black,
                child: Text('D', style: TextStyle(color: Colors.white, fontSize: 32)),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('USER 님', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text('user@example.com',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),

          // 메뉴 리스트
          _buildListTile(
            context,
            icon: Icons.settings_outlined,
            title: '계정 설정',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('계정 설정 페이지로 이동합니다.')),
              );
            },
          ),
          _buildListTile(
            context,
            icon: Icons.history,
            title: '열람 기록',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('열람 기록 페이지로 이동합니다.')),
              );
            },
          ),
          _buildListTile(
            context,
            icon: Icons.lock_open,
            title: '로그아웃',
            onTap: _handleLogout, // 콜백 함수 실행
            isLogout: true,
          ),
          const SizedBox(height: 20),
          Text('앱 버전 1.0.0', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context,
      {required IconData icon, required String title, required VoidCallback onTap, bool isLogout = false}) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: isLogout ? Colors.red : Colors.black87),
          title: Text(title, style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isLogout ? Colors.red : Colors.black87
          )),
          trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          onTap: onTap,
        ),
        Divider(color: Colors.grey.shade200, height: 1),
      ],
    );
  }
}
// -----------------------------------------