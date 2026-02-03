import 'package:flutter/material.dart';

/// AppBarでタイマーを表示するウィジェット
///
/// タイマー動作中にAppBarのタイトル右側に「作業中: MM:SS」を表示します。
class TimerAppBarWidget extends StatelessWidget {
  final Duration duration;

  const TimerAppBarWidget({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFF9800).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF9800), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Color(0xFFFF9800), size: 16),
          const SizedBox(width: 4),
          Text(
            '作業中: $minutes:$seconds',
            style: const TextStyle(
              color: Color(0xFFFF9800),
              fontFamily: 'HeadUpDaisy',
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
