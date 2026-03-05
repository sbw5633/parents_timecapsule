import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI 전용: 채팅 메시지 한 건 (목 데이터용)
class MockChatMessage {
  final String id;
  final String senderName;
  final String text;
  final DateTime time;
  final bool isMe;

  MockChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMe,
  });
}

/// UI 전용: 갤러리 사진 한 건 (목 데이터용)
class MockGalleryPhoto {
  final String id;
  final String imageUrl; // placeholder 또는 asset 경로
  final DateTime takenAt;

  MockGalleryPhoto({
    required this.id,
    required this.imageUrl,
    required this.takenAt,
  });
}

/// UI 전용: 타임라인(캡슐) 기록 한 건 (목 데이터용)
class MockTimelineEntry {
  final String id;
  final String title;
  final String? summary;
  final DateTime createdAt;
  final DateTime openDate;
  final bool isUnlocked;

  MockTimelineEntry({
    required this.id,
    required this.title,
    this.summary,
    required this.createdAt,
    required this.openDate,
    required this.isUnlocked,
  });
}

/// 가장 가까운 공개 예정 캡슐 (대시보드용)
class MockNearestCapsule {
  final String title;
  final DateTime openDate;
  final String? thumbnailUrl;

  MockNearestCapsule({
    required this.title,
    required this.openDate,
    this.thumbnailUrl,
  });
}

/// 채팅 목 데이터 10건
final mockChatMessagesProvider = Provider<List<MockChatMessage>>((ref) {
  final now = DateTime.now();
  return [
    MockChatMessage(
      id: '1',
      senderName: '엄마',
      text: '오늘 우리 아가 첫 웃음 봤어요 💕',
      time: now.subtract(const Duration(hours: 2)),
      isMe: false,
    ),
    MockChatMessage(
      id: '2',
      senderName: '나',
      text: '와 진짜요? 저도 보고 싶다 ㅠㅠ',
      time: now.subtract(const Duration(hours: 1, minutes: 55)),
      isMe: true,
    ),
    MockChatMessage(
      id: '3',
      senderName: '엄마',
      text: '사진 찍어뒀어요. 갤러리에 올릴게요!',
      time: now.subtract(const Duration(hours: 1, minutes: 50)),
      isMe: false,
    ),
    MockChatMessage(
      id: '4',
      senderName: '나',
      text: '고마워요. 퇴근하고 빨리 가서 볼게요.',
      time: now.subtract(const Duration(hours: 1, minutes: 45)),
      isMe: true,
    ),
    MockChatMessage(
      id: '5',
      senderName: '엄마',
      text: '오늘 밤에 타임캡슐 하나 묻을까요?',
      time: now.subtract(const Duration(hours: 1)),
      isMe: false,
    ),
    MockChatMessage(
      id: '6',
      senderName: '나',
      text: '좋아요. 저도 편지 써둘게요.',
      time: now.subtract(const Duration(minutes: 55)),
      isMe: true,
    ),
    MockChatMessage(
      id: '7',
      senderName: '엄마',
      text: '👍',
      time: now.subtract(const Duration(minutes: 50)),
      isMe: false,
    ),
    MockChatMessage(
      id: '8',
      senderName: '나',
      text: '아이 생일 D-100 이에요. 작은 파티 할까요?',
      time: now.subtract(const Duration(minutes: 30)),
      isMe: true,
    ),
    MockChatMessage(
      id: '9',
      senderName: '엄마',
      text: '좋아요! 그때 열리는 캡슐도 있어요.',
      time: now.subtract(const Duration(minutes: 25)),
      isMe: false,
    ),
    MockChatMessage(
      id: '10',
      senderName: '나',
      text: '기대되네요 😊',
      time: now.subtract(const Duration(minutes: 20)),
      isMe: true,
    ),
  ];
});

/// 갤러리 목 데이터 12장 (월별 구분용)
final mockGalleryPhotosProvider = Provider<List<MockGalleryPhoto>>((ref) {
  final base = DateTime.now();
  return [
    MockGalleryPhoto(id: 'p1', imageUrl: '', takenAt: base.subtract(const Duration(days: 2))),
    MockGalleryPhoto(id: 'p2', imageUrl: '', takenAt: base.subtract(const Duration(days: 3))),
    MockGalleryPhoto(id: 'p3', imageUrl: '', takenAt: base.subtract(const Duration(days: 5))),
    MockGalleryPhoto(id: 'p4', imageUrl: '', takenAt: base.subtract(const Duration(days: 10))),
    MockGalleryPhoto(id: 'p5', imageUrl: '', takenAt: base.subtract(const Duration(days: 12))),
    MockGalleryPhoto(id: 'p6', imageUrl: '', takenAt: base.subtract(const Duration(days: 15))),
    MockGalleryPhoto(id: 'p7', imageUrl: '', takenAt: base.subtract(const Duration(days: 25))),
    MockGalleryPhoto(id: 'p8', imageUrl: '', takenAt: base.subtract(const Duration(days: 28))),
    MockGalleryPhoto(id: 'p9', imageUrl: '', takenAt: base.subtract(const Duration(days: 35))),
    MockGalleryPhoto(id: 'p10', imageUrl: '', takenAt: base.subtract(const Duration(days: 40))),
    MockGalleryPhoto(id: 'p11', imageUrl: '', takenAt: base.subtract(const Duration(days: 50))),
    MockGalleryPhoto(id: 'p12', imageUrl: '', takenAt: base.subtract(const Duration(days: 60))),
  ];
});

/// 타임라인 목 데이터 5개 이상 (열림/잠금 혼합)
final mockTimelineEntriesProvider = Provider<List<MockTimelineEntry>>((ref) {
  final now = DateTime.now();
  return [
    MockTimelineEntry(
      id: 't1',
      title: '첫 돌 기념',
      summary: '우리 아가의 첫 돌 축하 편지와 사진이 담겨 있어요.',
      createdAt: now.subtract(const Duration(days: 200)),
      openDate: now.subtract(const Duration(days: 165)),
      isUnlocked: true,
    ),
    MockTimelineEntry(
      id: 't2',
      title: '첫 웃음의 순간',
      summary: '엄마가 포착한 첫 웃음 사진과 메시지.',
      createdAt: now.subtract(const Duration(days: 180)),
      openDate: now.add(const Duration(days: 100)),
      isUnlocked: false,
    ),
    MockTimelineEntry(
      id: 't3',
      title: '첫 목욕',
      createdAt: now.subtract(const Duration(days: 150)),
      openDate: now.add(const Duration(days: 200)),
      isUnlocked: false,
    ),
    MockTimelineEntry(
      id: 't4',
      title: '엄마의 일기',
      summary: '오늘 하루 우리 아가와 보낸 시간을 기록했어요.',
      createdAt: now.subtract(const Duration(days: 5)),
      openDate: now.add(const Duration(days: 365)),
      isUnlocked: false,
    ),
    MockTimelineEntry(
      id: 't5',
      title: '아빠의 편지',
      summary: '첫 돌에 열리는 아빠의 손편지.',
      createdAt: now.subtract(const Duration(days: 100)),
      openDate: now.add(const Duration(days: 80)),
      isUnlocked: false,
    ),
    MockTimelineEntry(
      id: 't6',
      title: '가족의 한마디',
      summary: '할머니, 할아버지가 남긴 축복 메시지.',
      createdAt: now.subtract(const Duration(days: 90)),
      openDate: now.subtract(const Duration(days: 30)),
      isUnlocked: true,
    ),
  ];
});

/// 대시보드용: 가장 가까운 공개 예정 캡슐 1개
final mockNearestCapsuleProvider = Provider<MockNearestCapsule?>((ref) {
  final entries = ref.watch(mockTimelineEntriesProvider);
  final futureEntries = entries.where((e) => !e.isUnlocked && e.openDate.isAfter(DateTime.now())).toList();
  if (futureEntries.isEmpty) return null;
  futureEntries.sort((a, b) => a.openDate.compareTo(b.openDate));
  final nearest = futureEntries.first;
  return MockNearestCapsule(
    title: nearest.title,
    openDate: nearest.openDate,
    thumbnailUrl: nearest.summary != null ? null : null,
  );
});

/// 대시보드용: 최근 사진 3장 (슬라이드)
final mockRecentPhotosForDashboardProvider = Provider<List<MockGalleryPhoto>>((ref) {
  final photos = ref.watch(mockGalleryPhotosProvider);
  return photos.take(3).toList();
});
