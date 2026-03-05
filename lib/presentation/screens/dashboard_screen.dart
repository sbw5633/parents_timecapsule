import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/mock_data_providers.dart';

/// 홈 대시보드 화면입니다.
///
/// - 아이의 현재 성장 주차/일수
/// - 가장 가까운 공개 예정 캡슐 카드
/// - 최근 가족 사진 3장 슬라이드
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nearestCapsule = ref.watch(mockNearestCapsuleProvider);
    final recentPhotos = ref.watch(mockRecentPhotosForDashboardProvider);
    final textTheme = Theme.of(context).textTheme;

    // 목 데이터: 아이 생후 D+100을 강조
    const growthDays = 100;
    final growthWeeks = growthDays ~/ 7;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 성장 주차/일수
          _GrowthCard(days: growthDays, weeks: growthWeeks),
          const SizedBox(height: 20),
          // 가장 가까운 공개 예정 캡슐
          Text(
            '가장 가까운 공개 예정',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (nearestCapsule != null)
            _NearestCapsuleCard(
              title: nearestCapsule.title,
              openDate: nearestCapsule.openDate,
            )
          else
            _PlaceholderCapsuleCard(),
          const SizedBox(height: 24),
          // 최근 사진 3장 슬라이드
          Text(
            '최근 사진',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recentPhotos.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: 12),
              itemBuilder: (context, i) {
                return _PhotoSlideItem(
                  label: '${recentPhotos[i].takenAt.month}월 ${recentPhotos[i].takenAt.day}일',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 성장 일수/주차 카드
class _GrowthCard extends StatelessWidget {
  final int days;
  final int weeks;

  const _GrowthCard({required this.days, required this.weeks});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '우리 아이의 성장',
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 20,
              color: Colors.brown.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    '$weeks',
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFFB6C1),
                    ),
                  ),
                  Text('주차', style: TextStyle(fontSize: 12, color: Colors.brown.shade600)),
                ],
              ),
              Column(
                children: [
                  Text(
                    '$days',
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF80CBC4),
                    ),
                  ),
                  Text('일차', style: TextStyle(fontSize: 12, color: Colors.brown.shade600)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 가장 가까운 공개 예정 캡슐 입체 카드
class _NearestCapsuleCard extends StatelessWidget {
  final String title;
  final DateTime openDate;

  const _NearestCapsuleCard({required this.title, required this.openDate});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final dday = openDate.difference(DateTime.now()).inDays;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFE4E9),
            const Color(0xFFE0F2F1),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.brown.shade700, size: 20),
              const SizedBox(width: 6),
              Text(
                'D-$dday에 열려요',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: Colors.brown.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 22,
              color: Colors.brown.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

/// 캡슐 없을 때 플레이스홀더
class _PlaceholderCapsuleCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          '곧 새로운 캡슐이 여기에 표시돼요',
          style: TextStyle(fontSize: 14, color: Colors.brown.shade500),
        ),
      ),
    );
  }
}

/// 최근 사진 슬라이드 아이템 (플레이스홀더 박스)
class _PhotoSlideItem extends StatelessWidget {
  final String label;

  const _PhotoSlideItem({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library, size: 40, color: Colors.brown.shade300),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.brown.shade600),
          ),
        ],
      ),
    );
  }
}
