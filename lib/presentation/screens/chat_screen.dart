import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/mock_data_providers.dart';

/// 가족 채팅 화면입니다.
///
/// - 카카오톡 스타일의 부드러운 라운드 말풍선
/// - 상단에 상대방(배우자) 기록 중 상태 표시 (선택)
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(mockChatMessagesProvider);
    // 목 데이터: 배우자가 기록 중인지 여부 (선택 사항)
    const isPartnerRecording = false;

    return Column(
      children: [
        // 상단 상태 바 (선택): 상대방이 기록 중인지
        if (isPartnerRecording)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: const Color(0xFFE0F2F1).withOpacity(0.8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 8,
                  height: 8,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.brown.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '배우자가 지금 타임캡슐을 기록 중이에요',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: Colors.brown.shade700,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            reverse: true,
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[messages.length - 1 - index];
              return _ChatBubble(
                text: msg.text,
                senderName: msg.senderName,
                time: msg.time,
                isMe: msg.isMe,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 라운드 말풍선 한 개
class _ChatBubble extends StatelessWidget {
  final String text;
  final String senderName;
  final DateTime time;
  final bool isMe;

  const _ChatBubble({
    required this.text,
    required this.senderName,
    required this.time,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            Text(
              senderName,
              style: GoogleFonts.notoSansKr(
                fontSize: 11,
                color: Colors.brown.shade500,
              ),
            ),
          if (!isMe) const SizedBox(width: 6),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe
                    ? const Color(0xFFFFE4E9)
                    : Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text,
                    style: GoogleFonts.notoSansKr(
                      fontSize: 14,
                      color: Colors.brown.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeStr,
                    style: GoogleFonts.notoSansKr(
                      fontSize: 10,
                      color: Colors.brown.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 6),
          if (isMe)
            Text(
              senderName,
              style: GoogleFonts.notoSansKr(
                fontSize: 11,
                color: Colors.brown.shade500,
              ),
            ),
        ],
      ),
    );
  }
}
