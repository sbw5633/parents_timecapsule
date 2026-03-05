import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/mock_data_providers.dart';

/// 우리 아이 사진첩(갤러리) 화면입니다.
///
/// - 3열 그리드, 월별(Month) 섹션으로 구분
/// - 사진 클릭 시 전체 화면 확대 + 저장 버튼 UI (디자인만)
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(mockGalleryPhotosProvider);
    // 월별로 그룹
    final Map<String, List<MockGalleryPhoto>> byMonth = {};
    for (final p in photos) {
      final key = '${p.takenAt.year}-${p.takenAt.month}';
      byMonth.putIfAbsent(key, () => []).add(p);
    }
    final sortedKeys = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: sortedKeys.length,
      itemBuilder: (context, sectionIndex) {
        final key = sortedKeys[sectionIndex];
        final list = byMonth[key]!;
        final year = list.first.takenAt.year;
        final month = list.first.takenAt.month;
        final sectionTitle = '$year년 $month월';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                sectionTitle,
                style: GoogleFonts.notoSansKr(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.brown.shade800,
                ),
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: list.length,
              itemBuilder: (context, i) {
                return _GalleryThumbnail(
                  photo: list[i],
                  onTap: () => _showFullScreen(context, list[i]),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  void _showFullScreen(BuildContext context, MockGalleryPhoto photo) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _FullScreenPhotoDialog(photo: photo),
    );
  }
}

/// 썸네일 한 칸 (플레이스홀더)
class _GalleryThumbnail extends StatelessWidget {
  final MockGalleryPhoto photo;
  final VoidCallback onTap;

  const _GalleryThumbnail({required this.photo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo, size: 36, color: Colors.brown.shade300),
              const SizedBox(height: 4),
              Text(
                '${photo.takenAt.month}/${photo.takenAt.day}',
                style: TextStyle(fontSize: 10, color: Colors.brown.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 전체 화면 확대 + 저장 버튼 (디자인만)
class _FullScreenPhotoDialog extends StatelessWidget {
  final MockGalleryPhoto photo;

  const _FullScreenPhotoDialog({required this.photo});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo, size: 80, color: Colors.white54),
                    const SizedBox(height: 12),
                    Text(
                      '${photo.takenAt.year}.${photo.takenAt.month}.${photo.takenAt.day}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('저장 (목 데이터)'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.download, color: Colors.white),
                          SizedBox(width: 8),
                          Text('저장', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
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
