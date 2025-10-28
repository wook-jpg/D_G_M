// lib/news_details.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// --- DATA CLASS FOR CAROUSEL ITEMS ---
class HotTopic {
  final String imageUrl;
  final String title;
  final String press;
  final String url;
  final String information;

  HotTopic(
      {required this.imageUrl,
        required this.title,
        required this.press,
        required this.url,
        required this.information});
}
// -----------------------------------------

// --- DATA CLASS FOR NEWS ARTICLE ---
class Article {
  final String press, reporter, title, summary, url;
  final String category;
  final double score;
  Article({
    required this.press,
    required this.reporter,
    required this.title,
    required this.summary,
    required this.score,
    required this.url,
    required this.category,
  });
}
// -----------------------------------------


// --- WIDGET FOR THE HOT TOPIC CAROUSEL ---
class HotTopicCarousel extends StatefulWidget {
  const HotTopicCarousel({super.key});

  @override
  State<HotTopicCarousel> createState() => _HotTopicCarouselState();
}

class _HotTopicCarouselState extends State<HotTopicCarousel> {
  // Carousel에 표시될 데이터
  final List<HotTopic> _hotTopics = [
    HotTopic(
        imageUrl:
        'https://image.imnews.imbc.com/news/2025/society/article/__icsFiles/afieldfile/2025/10/10/cyj_20251010_22.jpg',
        title: '"윤석열이 총 한 번만 쏘면 되지 않느냐 했다고 들어"‥경호처 전 간부 법정 증언',
        press: 'mbc 뉴스',
        url: 'https://imnews.imbc.com/news/2025/society/article/6703597_38871.html',
        information:
        '이 기사는 2024년 10월 9일 국회 운영위원회 국정감사에서 박성민 대통령 경호처 차장이 했던 발언과 관련된 법정 증언 내용을 다루고 있습니다. 이 발언은 야당으로부터 "국민을 위협하는 발언"이라며 논란을 빚었고, 경호처의 정치적 중립성에 대한 의문이 제기되고 있습니다.'),
    HotTopic(
        imageUrl: 'https://picsum.photos/id/1015/800/600',
        title: '고요한 호수 위, 평화로운 아침의 순간',
        press: '트래블 투데이',
        url: 'https://www.naver.com/',
        information: '이 사진은 북유럽의 한 국립공원에서 촬영된 것으로, 습도가 높은 아침에 피어나는 물안개와 잔잔한 수면이 특징입니다. 평화로운 분위기는 일상에 지친 현대인들에게 힐링을 선사합니다.'),
    HotTopic(
        imageUrl: 'https://picsum.photos/id/1025/800/600',
        title: '도심 속 야경, 빛으로 물든 도시의 밤',
        press: '시티즌 뉴스',
        url: 'https://www.naver.com/',
        information: '최근 도시의 야경을 감상하는 투어가 인기를 끌고 있으며, 특히 높은 빌딩의 옥상 정원이나 전망대가 명소로 떠오르고 있습니다. 이 야경은 대도시의 역동적인 에너지를 상징합니다.'),
    HotTopic(
        imageUrl: 'https://picsum.photos/id/10/800/600',
        title: '안개 낀 숲속, 신비로운 풍경 속으로',
        press: '포토 저널',
        url: 'https://www.naver.com/',
        information: '자연 사진 작가들 사이에서 안개 낀 숲은 가장 선호되는 촬영 조건 중 하나입니다. 부드러운 빛과 신비로운 분위기가 연출되어 평소와 다른 숲의 모습을 포착할 수 있습니다.'),
    HotTopic(
        imageUrl: 'https://picsum.photos/id/10/800/600',
        title: '안개 낀 숲속, 신비로운 풍경 속으로',
        press: '포토 저널',
        url: 'https://www.naver.com/',
        information: '자연 사진 작가들 사이에서 안개 낀 숲은 가장 선호되는 촬영 조건 중 하나입니다. 부드러운 빛과 신비로운 분위기가 연출되어 평소와 다른 숲의 모습을 포착할 수 있습니다.'),
  ];

  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController =
        PageController(viewportFraction: 0.9); // 좌우 페이지가 살짝 보이도록 설정
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // 핫 토픽 항목을 탭했을 때 상세 페이지로 이동
  void _onHotTopicTapped(HotTopic topic) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotTopicDetailPage(
            initialTopic: topic, allTopics: _hotTopics),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 위젯이 비어있으면 아무것도 그리지 않음
    if (_hotTopics.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('핫 토픽', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        // PageView를 사용하여 좌우로 넘길 수 있는 UI 구현
        SizedBox(
          height: 200, // Carousel의 높이 지정
          child: PageView.builder(
            controller: _pageController,
            itemCount: _hotTopics.length,
            onPageChanged: (value) {
              setState(() {
                _currentPage = value;
              });
            },
            itemBuilder: (context, index) {
              final topic = _hotTopics[index];
              // 각 페이지 아이템 UI에 GestureDetector 추가
              return GestureDetector(
                onTap: () => _onHotTopicTapped(topic), // 탭 이벤트 처리
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: NetworkImage(topic.imageUrl),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.4),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.press,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          topic.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // 페이지 표시기 (Dot Indicator) UI
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_hotTopics.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? Colors.black87
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }),
        ),
      ],
    );
  }
}
// -----------------------------------------


// --- WIDGET FOR HOT TOPIC DETAIL PAGE ---
class HotTopicDetailPage extends StatefulWidget {
  final HotTopic initialTopic;
  final List<HotTopic> allTopics;

  const HotTopicDetailPage({
    super.key,
    required this.initialTopic,
    required this.allTopics,
  });

  @override
  State<HotTopicDetailPage> createState() => _HotTopicDetailPageState();
}

class _HotTopicDetailPageState extends State<HotTopicDetailPage> {
  late final PageController _pageController;
  late int _currentPageIndex;

  @override
  void initState() {
    super.initState();
    // 초기 페이지를 선택된 토픽의 인덱스로 설정
    _currentPageIndex = widget.allTopics.indexOf(widget.initialTopic);
    _pageController = PageController(
      initialPage: _currentPageIndex,
      // ★ 화면을 꽉 채우기 위해 명시적으로 1.0으로 설정
      viewportFraction: 1.0,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // 원문 기사로 이동하는 함수
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri,
          mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $url');
        // 사용자에게 오류 메시지 표시
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('원문 기사를 열 수 없습니다.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('URL 실행 중 오류가 발생했습니다.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('핫 토픽',
            style: TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // PageView를 사용하여 슬라이딩 방식의 UI 구현
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.allTopics.length,
        onPageChanged: (index) {
          setState(() {
            _currentPageIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final topic = widget.allTopics[index];
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 핫 토픽 이미지와 제목 섹션
                Container(
                  height: 250,
                  // ★ width: double.infinity를 명시적으로 추가하여 화면을 꽉 채우도록 함
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(topic.imageUrl),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.4),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.press,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          topic.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // 페이지 표시기
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.allTopics.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPageIndex == i ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPageIndex == i
                              ? Colors.black87
                              : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      );
                    }),
                  ),
                ),
                // 배경 지식 섹션
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '이 기사가 주목 받는 이유',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          topic.information,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade800,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // 원문 기사로 이동 버튼
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _launchUrl(topic.url),
                          icon: const Icon(Icons.open_in_new_rounded,
                              color: Colors.white),
                          label: const Text('원문 기사 보기',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
// -----------------------------------------

// --- WIDGET FOR ARTICLE DETAIL PAGE ---
class ArticleDetailPage extends StatelessWidget {
  final Article article;
  const ArticleDetailPage({super.key, required this.article});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        const Text('기사 상세', style: TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text("${article.press} · ${article.reporter} · ${article.category}",
              style: TextStyle(
                  color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(article.title,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, height: 1.25)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('요약',
                    style:
                    TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 12),
                Text(article.summary,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: Text('신뢰도: ${article.score.toStringAsFixed(1)}',
                      style: const TextStyle(fontSize: 16)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('신뢰도 점수 버튼 클릭됨')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    side: BorderSide(color: Colors.grey.shade300),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.library_books, size: 20),
                  label:
                  const Text('다른 기사 찾기', style: TextStyle(fontSize: 16)),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    side: BorderSide(color: Colors.grey.shade300),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final uri = Uri.parse(article.url);
                try {
                  if (!await launchUrl(uri,
                      mode: LaunchMode.externalApplication)) {
                    debugPrint('Could launch ${article.url}');
                  }
                } catch (e) {
                  debugPrint('Error launching URL: $e');
                }
              },
              icon: const Icon(Icons.open_in_new_rounded, color: Colors.white),
              label: const Text('원문 기사 보기',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}