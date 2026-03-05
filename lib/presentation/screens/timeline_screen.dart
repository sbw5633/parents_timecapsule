import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/mock_data_providers.dart';

/// 타임라인 화면입니다.
///
/// - 세로선이 있는 타임라인 UI
/// - 열린 기록: 내용 요약 표시
/// - 잠긴 기록: 자물쇠 + '봉인됨' 텍스트
class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(mockTimelineEntriesProvider);
    // 시간순 정렬 (최신이 위)
    final sorted = List.of(entries)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        return _TimelineTile(entry: sorted[index]);
      },
    );
  }
}

/// 타임라인 한 줄 (세로선 + 노드 + 카드)
class _TimelineTile extends StatelessWidget {
  final MockTimelineEntry entry;

  const _TimelineTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 세로선 + 노드
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: entry.isUnlocked
                        ? const Color(0xFF80CBC4)
                        : Colors.brown.shade300,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.brown.shade200,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _EntryCard(entry: entry),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final MockTimelineEntry entry;

  const _EntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${entry.createdAt.year}.${entry.createdAt.month}.${entry.createdAt.day}';

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                dateStr,
                style: GoogleFonts.notoSansKr(
                  fontSize: 11,
                  color: Colors.brown.shade500,
                ),
              ),
              const Spacer(),
              if (!entry.isUnlocked)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock, size: 14, color: Colors.brown.shade400),
                    const SizedBox(width: 4),
                    Text(
                      '봉인됨',
                      style: GoogleFonts.notoSansKr(
                        fontSize: 11,
                        color: Colors.brown.shade500,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            entry.title,
            style: GoogleFonts.notoSansKr(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade800,
            ),
          ),
          if (entry.isUnlocked && entry.summary != null) ...[
            const SizedBox(height: 6),
            Text(
              entry.summary!,
              style: GoogleFonts.notoSansKr(
                fontSize: 13,
                color: Colors.brown.shade600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
