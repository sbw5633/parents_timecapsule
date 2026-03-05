import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// 쑥쑥 행복 가계부 (가족 가계부) 화면입니다.
///
/// - 이번 달 총 지출액
/// - 분유/기저귀/병원비 등 카테고리별 도넛 차트
/// - 날짜별 상세 지출 내역 리스트
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  static const double _monthTotal = 487000;
  static const List<_CategorySlice> _categories = [
    _CategorySlice(label: '분유', amount: 120000, color: Color(0xFFFFB6C1)),
    _CategorySlice(label: '기저귀', amount: 85000, color: Color(0xFF80CBC4)),
    _CategorySlice(label: '병원비', amount: 72000, color: Color(0xFFFFE0B2)),
    _CategorySlice(label: '의류', amount: 95000, color: Color(0xFFCE93D8)),
    _CategorySlice(label: '기타', amount: 115000, color: Color(0xFFB0BEC5)),
  ];
  static final List<_MockEntry> _entries = [
    _MockEntry(date: '3/4', category: '분유', memo: '분유 2통', amount: 58000),
    _MockEntry(date: '3/3', category: '기저귀', memo: '대형 2팩', amount: 42000),
    _MockEntry(date: '3/2', category: '병원비', memo: '정기 검진', amount: 35000),
    _MockEntry(date: '3/1', category: '의류', memo: '내복 세트', amount: 45000),
    _MockEntry(date: '2/28', category: '분유', memo: '분유 1통', amount: 32000),
    _MockEntry(date: '2/27', category: '기타', memo: '장난감', amount: 28000),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      _MonthTotalCard(total: _monthTotal),
                      const SizedBox(height: 24),
                      Text(
                        '카테고리별 지출',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DonutChart(categories: _categories),
                      const SizedBox(height: 24),
                      Text(
                        '날짜별 내역',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.brown.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._entries.map((e) => _EntryTile(entry: e)),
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
        '쑥쑥 행복 가계부',
        style: GoogleFonts.nanumPenScript(fontSize: 22, color: Colors.brown.shade800),
      ),
    );
  }
}

class _CategorySlice {
  final String label;
  final double amount;
  final Color color;
  const _CategorySlice({required this.label, required this.amount, required this.color});
}

class _MockEntry {
  final String date;
  final String category;
  final String memo;
  final int amount;
  _MockEntry({
    required this.date,
    required this.category,
    required this.memo,
    required this.amount,
  });
}

class _MonthTotalCard extends StatelessWidget {
  final double total;

  const _MonthTotalCard({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
            '이번 달 총 지출',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              color: Colors.brown.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${total.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원',
            style: GoogleFonts.notoSansKr(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.brown.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  final List<_CategorySlice> categories;

  const _DonutChart({required this.categories});

  @override
  Widget build(BuildContext context) {
    final total = categories.fold<double>(0, (s, c) => s + c.amount);

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _DonutPainter(
                slices: categories.map((c) => c.amount / total).toList(),
                colors: categories.map((c) => c.color).toList(),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: categories.map((c) {
                final pct = (c.amount / total * 100).toStringAsFixed(0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: c.color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${c.label} $pct%',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 13,
                          color: Colors.brown.shade700,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> slices;
  final List<Color> colors;

  _DonutPainter({required this.slices, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    var startAngle = -3.14159 / 2;
    for (var i = 0; i < slices.length; i++) {
      final sweep = slices[i] * 2 * 3.14159;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EntryTile extends StatelessWidget {
  final _MockEntry entry;

  const _EntryTile({required this.entry});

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
          Text(
            entry.date,
            style: GoogleFonts.notoSansKr(
              fontSize: 13,
              color: Colors.brown.shade600,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.memo,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.brown.shade800,
                  ),
                ),
                Text(
                  entry.category,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: Colors.brown.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry.amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
