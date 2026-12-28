import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../state/palm_audio_state.dart';

/// "1:05" / "12:30".
String palmClock(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final m = total ~/ 60;
  final s = (total % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Thanh tua + thời gian. Chỉ widget này nghe [progress], nên mỗi nhịp phát
/// chỉ dựng lại thanh tua chứ không dựng lại cả màn.
class PalmAudioSeekBar extends StatefulWidget {
  const PalmAudioSeekBar({
    required this.progress,
    required this.onSeek,
    this.enabled = true,
    super.key,
  });

  final ValueListenable<PalmAudioProgress> progress;
  final ValueChanged<Duration> onSeek;
  final bool enabled;

  @override
  State<PalmAudioSeekBar> createState() => _PalmAudioSeekBarState();
}

class _PalmAudioSeekBarState extends State<PalmAudioSeekBar> {
  /// Giá trị khi đang kéo (0..1); `null` là theo tiến độ phát.
  double? _drag;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<PalmAudioProgress>(
        valueListenable: widget.progress,
        builder: (context, p, _) {
          final canSeek = widget.enabled && p.duration > Duration.zero;
          final value = _drag ?? p.fraction;
          final shown = _drag == null
              ? p.position
              : Duration(
                  milliseconds: (p.duration.inMilliseconds * _drag!).round(),
                );
          return Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: HeritageColors.ritualGold,
                  inactiveTrackColor: const Color(0x55F0D388),
                  disabledActiveTrackColor: HeritageColors.ritualGold,
                  disabledInactiveTrackColor: const Color(0x33F0D388),
                  thumbColor: HeritageColors.ritualGoldSoft,
                  disabledThumbColor: const Color(0x66F0D388),
                  overlayColor: const Color(0x22F0D388),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  trackShape: const RoundedRectSliderTrackShape(),
                ),
                child: Slider(
                  value: value.clamp(0.0, 1.0),
                  onChanged: canSeek ? (v) => setState(() => _drag = v) : null,
                  onChangeEnd: (v) {
                    setState(() => _drag = null);
                    widget.onSeek(
                      Duration(
                        milliseconds: (p.duration.inMilliseconds * v).round(),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(palmClock(shown), style: _style),
                    Text(palmClock(p.duration), style: _style),
                  ],
                ),
              ),
            ],
          );
        },
      );

  static final _style = HeritageText.sans(
    size: 10.5,
    weight: 600,
    color: HeritageColors.ritualText,
  );
}
