// lib/news_home_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';
// 동일 레벨의 news_details.dart Import
import 'news_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';//firebase

// --- WIDGET FOR NEWS HOME SCREEN (홈 탭) ---
class NewsHomeScreen extends StatefulWidget {
  const NewsHomeScreen({super.key});

  @override
  State<NewsHomeScreen> createState() => _NewsHomeScreenState();
}

class _NewsHomeScreenState extends State<NewsHomeScreen> {
  final GlobalKey _dropdownKey = GlobalKey();
  final LayerLink _layerLink = LayerLink();
  bool _isDropdownOpen = false;
  OverlayEntry? _overlayEntry;
  late String _selectedCategory;

  // ★ 페이지네이션 관련 변수
  final int _articlesPerPage = 5; // 페이지당 기사 수
  int _currentPage = 1; // 현재 페이지 번호 (1부터 시작)
  int _totalPages = 1; // 총 페이지 수

  final List<String> _categories = [
    '전체',
    '정치',
    '경제',
    '사회',
    '문화',
    '스포츠',
    '국제',
    '기타'
  ];

  // Article 데이터 클래스는 news_details.dart 파일에서 Import 됨
  late final List<Article> _allArticles = List.generate(
      20,
          (i) => Article(
        press: '언론사${i % 5 + 1}',
        reporter: '기자${i % 3 + 1}',
        title: 'AI 혁신과 사회 변화 (${i + 1})',
        summary:
        ' 예산 투입과 교육·점검 강화에도 불구하고, 보건복지부 산하기관들의 보안 취약점은 줄지 않고 매년 수백~수천건 반복되는 것으로 나타났다. 개인정보 유출 위험이 상존한다는 지적과 함께 복지부가 보다 적극적 제도 개선에 나서야 한다는 목소리가 제기된다.\n 국회 보건복지위원회 소속 김미애 국민의힘 의원이 복지부로부터 제출받은 자료에 따르면 국립중앙의료원에서는 2023년 1159건, 지난해 1193건, 올해는 8월까지 1212건의 보안 취약점이 발견됐다. 국민건강보험공단은 2019년과 2020년 각각 756건, 2023년에도 761건을 기록하며 비슷한 수준의 취약점이 되풀이됐다.',
        score: 97 - i * 0.5,
        url: 'https://www.naver.com/',
        category: _categories[(i % (_categories.length - 1)) + 1],
      ));

  late List<Article> _filteredArticles;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filteredArticles = _allArticles;
    _selectedCategory = _categories[0];
    _calculateTotalPages(); // 초기 총 페이지 수 계산
  }

  @override
  void dispose() {
    _closeDropdown();
    super.dispose();
  }

  void _calculateTotalPages() {
    // Math.ceil을 사용하여 올림 처리
    _totalPages = (_filteredArticles.length / _articlesPerPage).ceil();
    if (_totalPages == 0) _totalPages = 1; // 기사가 없을 때 최소 1페이지
  }

  // ★ 현재 페이지에 해당하는 기사만 추출
  List<Article> get _paginatedArticles {
    final startIndex = (_currentPage - 1) * _articlesPerPage;
    final endIndex = min(startIndex + _articlesPerPage, _filteredArticles.length);

    if (startIndex >= _filteredArticles.length) {
      return [];
    }

    return _filteredArticles.sublist(startIndex, endIndex);
  }

  void _onPageChanged(int newPage) {
    if (newPage >= 1 && newPage <= _totalPages) {
      setState(() {
        _currentPage = newPage;
      });
    }
  }


  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final RenderBox renderBox =
    _dropdownKey.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeDropdown,
                behavior: HitTestBehavior.translucent,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 4),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  height: 170,
                  width: size.width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          _onCategoryChanged(_categories[index]);
                        },
                        child: Container(
                          height: 36,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(_categories[index],
                              style: const TextStyle(fontSize: 14)),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.grey.shade200,
                      indent: 8,
                      endIndent: 8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() {
      _isDropdownOpen = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() {
        _isDropdownOpen = false;
      });
    }
  }

  void _applyFilters() {
    _closeDropdown();
    List<Article> tempArticles;

    if (_selectedCategory == '전체') {
      tempArticles = _allArticles;
    } else {
      tempArticles = _allArticles
          .where((article) => article.category == _selectedCategory)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      tempArticles = tempArticles
          .where((article) =>
      article.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          article.summary
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          article.category
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredArticles = tempArticles;
      _calculateTotalPages(); // 필터링 후 총 페이지 수 재계산
      _currentPage = 1; // 필터 변경 시 첫 페이지로 이동
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onCategoryChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedCategory = newValue;
      });
      _applyFilters();
    }
  }

  @override
  Widget build(BuildContext context) {
    // NewsHomeScreen은 MainScreen의 탭으로 사용되므로 Scaffold로 감싸서 AppBar를 가집니다.
    return Scaffold(
      appBar: AppBar(title: const Text('NEWS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SearchBar(onSearchChanged: _onSearchChanged),
          const SizedBox(height: 24),

          // --- HOT TOPIC CAROUSEL (news_details.dart에서 import) ---
          const HotTopicCarousel(),
          // --------------------------

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('최신 뉴스', style: Theme.of(context).textTheme.titleLarge),
              CompositedTransformTarget(
                link: _layerLink,
                child: GestureDetector(
                  key: _dropdownKey,
                  onTap: _toggleDropdown,
                  child: Container(
                    width: 120,
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedCategory,
                          style: const TextStyle(fontSize: 14),
                        ),
                        Icon(
                          _isDropdownOpen
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 24,
                          color: Colors.grey.shade700,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_filteredArticles.isEmpty)
            Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(_searchQuery.isNotEmpty || _selectedCategory != '전체'
                      ? '해당하는 기사가 없습니다.'
                      : '기사가 없습니다.'),
                ))
          else
          // ★ 현재 페이지 기사 목록 표시
            for (final a in _paginatedArticles)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ArticleCard(
                  article: a,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailPage(article: a),
                      ),
                    );
                  },
                ),
              ),

          // ★ 페이지네이션 컨트롤 추가
          if (_filteredArticles.isNotEmpty)
            _PaginationControls(
              currentPage: _currentPage,
              totalPages: _totalPages,
              onPageChanged: _onPageChanged,
            ),
        ],
      ),
    );
  }
}

// ★ 페이지네이션 컨트롤 위젯
class _PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const _PaginationControls({
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  // 표시할 페이지 버튼 목록 생성 (최대 5개 버튼 표시)
  List<int> get visiblePages {
    const maxButtons = 5;
    final pages = <int>[];

    if (totalPages <= maxButtons) {
      for (int i = 1; i <= totalPages; i++) {
        pages.add(i);
      }
    } else {
      // 현재 페이지를 중심으로 버튼 배치
      int startPage = max(1, currentPage - 2);
      int endPage = min(totalPages, startPage + maxButtons - 1);

      // 마지막 페이지 쪽으로 치우친 경우 보정
      if (endPage - startPage < maxButtons - 1) {
        startPage = max(1, endPage - maxButtons + 1);
      }

      for (int i = startPage; i <= endPage; i++) {
        pages.add(i);
      }
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink(); // 1페이지 이하면 숨김

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 이전 페이지 버튼
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            color: currentPage > 1 ? Colors.black : Colors.grey.shade400,
            disabledColor: Colors.grey.shade300,
          ),
          const SizedBox(width: 8),

          // 페이지 번호 버튼 목록
          ...visiblePages.map((page) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () => onPageChanged(page),
              customBorder: const CircleBorder(),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: page == currentPage ? Colors.black : Colors.transparent,
                  border: page != currentPage
                      ? Border.all(color: Colors.grey.shade300)
                      : null,
                ),
                child: Text(
                  page.toString(),
                  style: TextStyle(
                    color: page == currentPage ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          )),
          const SizedBox(width: 8),

          // 다음 페이지 버튼
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
            onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
            color: currentPage < totalPages ? Colors.black : Colors.grey.shade400,
            disabledColor: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}
// -----------------------------------------

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;

  const _SearchBar({super.key, required this.onSearchChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: '뉴스 검색…',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey.shade300,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _ArticleCard({super.key, required this.article, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      article.category,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(article.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800))),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(article.score.toStringAsFixed(1)),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.open_in_new_outlined, size: 20),
                ],
              ),
              const SizedBox(height: 6),
              Text("${article.press} · ${article.reporter}",
                  style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              Text(article.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                  TextStyle(color: Colors.grey.shade700, height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }
}