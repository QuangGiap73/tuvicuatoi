import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_audio.dart';
import '../../../state/palm_audio_state.dart';

/// Danh sách các hồi để chạm nghe ngay; hồi đang nghe được tô sáng, hồi còn
/// khóa mờ đi kèm ổ khóa.
class PalmAudioPlaylist extends StatelessWidget {
  const PalmAudioPlaylist({
    required this.state,
    required this.onPlay,
    super.key,
  });

  final PalmAudioState state;
  final ValueChanged<int> onPlay;

  @override
  Widget build(BuildContext context) {
    final locked = state.phase == PalmAudioPhase.locked;
    return Column(
      children: [
        for (var i = 0; i < state.tracks.length; i++)
          _Row(
            track: state.tracks[i],
            current: i == state.index,
            playing: i == state.index && state.isPlaying,
            enabled: state.tracks[i].playable && !locked,
            onTap: () => onPlay(i),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.track,
    required this.current,
    required this.playing,
    required this.enabled,
    required this.onTap,
  });

  final PalmAudioTrack track;
  final bool current;
  final bool playing;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = !track.playable
        ? const Color(0x66D8C4AF)
        : current
        ? HeritageColors.ritualGoldSoft
        : HeritageColors.ritualText;
    return Semantics(
      button: true,
      selected: current,
      label: track.label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: current ? const Color(0x22F0D388) : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Icon(
                  !track.playable
                      ? Icons.lock_outline_rounded
                      : playing
                      ? Icons.graphic_eq_rounded
                      : Icons.play_arrow_rounded,
                  size: 18,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  track.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 12.5,
                    weight: current ? 700 : 500,
                    color: color,
                  ),
                ),
              ),
              Text(
                track.theme.label,
                style: HeritageText.sans(
                  size: 10,
                  color: color.withValues(alpha: .8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
