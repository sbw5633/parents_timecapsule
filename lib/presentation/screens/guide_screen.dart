import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// 엄빠 지식 백과 (초보 부모 가이드) 화면입니다.
///
/// - 가로 슬라이드형 '오늘의 추천 가이드'
/// - #신생아케어 #육아템 #이유식 칩 필터
/// - 카드 뉴스 형태 정보 리스트
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key});

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  int _selectedChipIndex = 0;

  static const List<String> _chipLabels = ['전체', '#신생아케어', '#육아템', '#이유식'];
  static final List<_MockGuide> _guides = [
    _MockGuide(
      title: '신생아 수면 패턴 잡기',
      summary: '생후 3개월까지 밤낮 구분을 도와주는 방법을 알아보세요.',
      tag: '#신생아케어',
    ),
    _MockGuide(
      title: '아기 목욕 시 적정 수온',
      summary: '38~40도가 적당해요. 팔꿈치로 확인하는 법을 소개합니다.',
      tag: '#신생아케어',
    ),
    _MockGuide(
      title: '필수 육아템 TOP 5',
      summary: '출산 준비물 중 꼭 있으면 좋은 아이템을 정리했어요.',
      tag: '#육아템',
    ),
    _MockGuide(
      title: '이유식 시작 시기와 준비',
      summary: '생후 5~6개월, 첫 숟가락 어떻게 시작할까요?',
      tag: '#이유식',
    ),
    _MockGuide(
      title: '모유 수유 자세와 팁',
      summary: '편한 자세로 수유하는 방법과 트러블슈팅.',
      tag: '#신생아케어',
    ),
    _MockGuide(
      title: '겨울철 아기 실내 온도',
      summary: '적정 실내 온도와 습도 관리 방법.',
      tag: '#신생아케어',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD1DC), Color(0xFFE0F2F1)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '오늘의 추천 가이드',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 140,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: 3,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final g = _guides[i];
                            return _RecommendCard(title: g.title, summary: g.summary);
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '필터',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          _chipLabels.length,
                          (i) => ChoiceChip(
                            label: Text(_chipLabels[i]),
                            selected: _selectedChipIndex == i,
                            onSelected: (_) => setState(() => _selectedChipIndex = i),
                            selectedColor: const Color(0xFFFFD1DC),
                            labelStyle: TextStyle(
                              color: _selectedChipIndex == i
                                  ? Colors.brown.shade800
                                  : Colors.brown.shade600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '카드 뉴스',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._guides.map((g) => _GuideCard(guide: g)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: Text(
        '엄빠 지식 백과',
        style: GoogleFonts.nanumPenScript(fontSize: 22, color: Colors.brown.shade800),
      ),
    );
  }
}

class _MockGuide {
  final String title;
  final String summary;
  final String tag;
  _MockGuide({
    required this.title,
    required this.summary,
    required this.tag,
  });
}

class _RecommendCard extends StatelessWidget {
  final String title;
  final String summary;

  const _RecommendCard({required this.title, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade800,
            ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            summary,
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              color: Colors.brown.shade600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final _MockGuide guide;

  const _GuideCard({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guide.tag,
            style: GoogleFonts.notoSansKr(
              fontSize: 11,
              color: const Color(0xFF80CBC4),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            guide.title,
            style: GoogleFonts.notoSansKr(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            guide.summary,
            style: GoogleFonts.notoSansKr(
              fontSize: 13,
              color: Colors.brown.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
