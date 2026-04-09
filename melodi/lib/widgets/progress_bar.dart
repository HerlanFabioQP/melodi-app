import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final Duration               position;
  final Duration               duration;
  final ValueChanged<Duration> onSeek;

  const ProgressBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final double max = duration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    final double cur = position.inMilliseconds.toDouble().clamp(0.0, max);

    return Slider(
      value: cur,
      min: 0,
      max: max,
      onChanged: (v) => onSeek(Duration(milliseconds: v.toInt())),
    );
  }
}
