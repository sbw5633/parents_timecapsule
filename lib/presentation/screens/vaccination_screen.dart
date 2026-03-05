import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// 우리아이 건강수첩 (예방접종 기록) 화면입니다.
///
/// - 상단: 다음 예정 접종 요약 카드 (예: B형 간염 D-5)
/// - 하단: 월령별 접종 리스트 (접종명, 권장 시기, 완료 체크박스)
class VaccinationScreen extends ConsumerWidget {
  const VaccinationScreen({super.key});

  static final List<_MockVaccine> _mockList = [
    _MockVaccine(name: 'B형 간염 (1차)', recommendedAt: '출생 직후', done: true),
    _MockVaccine(name: 'B형 간염 (2차)', recommendedAt: '생후 1개월', done: true),
    _MockVaccine(name: 'B형 간염 (3차)', recommendedAt: '생후 6개월', done: false, dday: 5),
    _MockVaccine(name: '결핵 (BCG)', recommendedAt: '생후 1개월', done: true),
    _MockVaccine(name: '디프테리아·파상풍·백일해 (1차)', recommendedAt: '생후 2개월', done: true),
    _MockVaccine(name: '폴리오 (1차)', recommendedAt: '생후 2개월', done: true),
    _MockVaccine(name: '폐렴구균 (1차)', recommendedAt: '생후 2개월', done: true),
    _MockVaccine(name: '로타바이러스 (1차)', recommendedAt: '생후 2개월', done: true),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextVaccine = _mockList.firstWhere((v) => !v.done, orElse: () => _mockList.first);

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
                      _NextVaccineCard(
                        name: nextVaccine.name,
                        dday: nextVaccine.dday ?? 0,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '월령별 예방접종',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._mockList.map((v) => _VaccineListTile(vaccine: v)),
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
        '우리아이 건강수첩',
        style: GoogleFonts.nanumPenScript(fontSize: 22, color: Colors.brown.shade800),
      ),
    );
  }
}

class _MockVaccine {
  final String name;
  final String recommendedAt;
  final bool done;
  final int? dday;

  _MockVaccine({
    required this.name,
    required this.recommendedAt,
    required this.done,
    this.dday,
  });
}

class _NextVaccineCard extends StatelessWidget {
  final String name;
  final int dday;

  const _NextVaccineCard({required this.name, required this.dday});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '다음 예정 접종',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              color: Colors.brown.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$name (D-$dday)',
            style: GoogleFonts.notoSansKr(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

class _VaccineListTile extends StatelessWidget {
  final _MockVaccine vaccine;

  const _VaccineListTile({required this.vaccine});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: vaccine.done,
            onChanged: null,
            activeColor: const Color(0xFF80CBC4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vaccine.name,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.brown.shade800,
                  ),
                ),
                Text(
                  '권장 시기: ${vaccine.recommendedAt}',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: Colors.brown.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
