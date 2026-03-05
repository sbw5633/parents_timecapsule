import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 기록하기(캡슐 묻기) 화면입니다.
///
/// - 오늘 찍은 사진/영상 선택
/// - 아이에게 보내는 편지(다이어리) 작성
/// - 미래 공개 일자 D-day 휠 UI (감성적인 휠 타입)
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  final _letterController = TextEditingController();
  int _selectedDday = 365; // 기본 1년 후

  @override
  void dispose() {
    _letterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '오늘의 순간을 남겨요',
            style: GoogleFonts.nanumPenScript(
              fontSize: 24,
              color: Colors.brown.shade800,
            ),
          ),
          const SizedBox(height: 20),
          // 사진/영상 선택 영역
          _PhotoPickArea(),
          const SizedBox(height: 24),
          // 편지 입력
          Text(
            '아이에게 보내는 편지',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _letterController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '미래의 우리 아이에게 하고 싶은 말을 적어보세요...',
                hintStyle: TextStyle(color: Colors.brown.shade400),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // 공개 일자 휠
          Text(
            '언제 열릴까요?',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade700,
            ),
          ),
          const SizedBox(height: 12),
          _DdayWheel(
            selectedDday: _selectedDday,
            onChanged: (v) => setState(() => _selectedDday = v),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // 저장 로직은 추후 연동
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('D-$_selectedDday에 열리는 캡슐로 저장할게요 (목 데이터)'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('캡슐 묻기'),
            ),
          ),
        ],
      ),
    );
  }
}

/// 사진/영상 선택 플레이스홀더
class _PhotoPickArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('사진/영상 선택 (목 데이터)'), behavior: SnackBarBehavior.floating),
        );
      },
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.brown.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, size: 48, color: Colors.brown.shade300),
            const SizedBox(height: 8),
            Text(
              '사진 또는 영상 추가',
              style: TextStyle(fontSize: 14, color: Colors.brown.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

/// D-day 선택 휠 (감성적인 휠 타입)
class _DdayWheel extends StatelessWidget {
  final int selectedDday;
  final ValueChanged<int> onChanged;

  const _DdayWheel({required this.selectedDday, required this.onChanged});

  static const List<int> _ddayOptions = [
    30, 100, 365, 730, 1000, 1825, 3650
  ]; // 30일, 100일, 1년, 2년, 3년, 5년, 10년

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: _ddayOptions.map((d) {
            final isSelected = d == selectedDday;
            final label = d == 3650
                ? '10년 후'
                : d == 1825
                    ? '5년 후'
                    : d == 1000
                        ? '3년 후'
                        : d == 730
                            ? '2년 후'
                            : d == 365
                                ? '1년 후'
                                : d == 100
                                    ? '100일 후'
                                    : '${d}일 후';
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => onChanged(d),
                selectedColor: const Color(0xFFFFD1DC),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.brown.shade800 : Colors.brown.shade600,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
