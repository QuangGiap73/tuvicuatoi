import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../state/palm_audio_state.dart';

/// Hàng nút: lùi 15 giây · hồi trước · phát/dừng · hồi sau · tới 15 giây.
class PalmAudioControls extends StatelessWidget {
  const PalmAudioControls({
    required this.state,
    required this.onToggle,
    required this.onPrevious,
    required this.onNext,
    required this.onBack15,
    required this.onForward15,
    super.key,
  });

  final PalmAudioState state;
  final VoidCallback onToggle;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onBack15;
  final VoidCallback onForward15;

  @override
  Widget build(BuildContext context) {
    final active =
        state.phase == PalmAudioPhase.playing ||
        state.phase == PalmAudioPhase.paused;
    // Căng đều trong tối đa 340dp (trước đây mỗi nút cố định 54dp nên màn
    // 320dp bị cắt nút "+15s").
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        // Bốn nút nhỏ chia đều phần chỗ còn lại sau nút phát (68dp): màn càng
        // hẹp nút càng nhỏ, không bao giờ tràn.
        child: LayoutBuilder(
          builder: (context, box) {
            final side = ((box.maxWidth - 68) / 4).clamp(40.0, 54.0);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Side(
                  icon: Icons.replay_rounded,
                  label: 'Lùi 15 giây',
                  text: '−15s',
                  width: side,
                  onTap: active ? onBack15 : null,
                ),
                _Side(
                  icon: Icons.skip_previous_rounded,
                  label: 'Hồi trước',
                  width: side,
                  onTap: state.previousIndex == null ? null : onPrevious,
                ),
                _PlayButton(state: state, onTap: onToggle),
                _Side(
                  icon: Icons.skip_next_rounded,
                  label: 'Hồi sau',
                  width: side,
                  onTap: state.nextIndex == null ? null : onNext,
                ),
                _Side(
                  icon: Icons.refresh_rounded,
                  label: 'Tới 15 giây',
                  text: '+15s',
                  width: side,
                  onTap: active ? onForward15 : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.width,
    this.text,
  });

  final double width;
  final IconData icon;
  final String label;
  final String? text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? const Color(0x55D8C4AF)
        : HeritageColors.ritualGoldSoft;
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: width,
          height: 54,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: color),
              if (text != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text!,
                    maxLines: 1,
                    style: HeritageText.sans(
                      size: 9.5,
                      weight: 700,
                      color: color,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.state, required this.onTap});

  final PalmAudioState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final busy = state.isBusy;
    final locked = state.phase == PalmAudioPhase.locked;
    return Semantics(
      button: true,
      label: state.isPlaying ? 'Tạm dừng' : 'Phát',
      child: GestureDetector(
        onTap: busy || locked ? null : onTap,
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [HeritageColors.lacquerTop, HeritageColors.lacquerBottom],
            ),
            border: Border.all(color: const Color(0xFFE2BA60), width: 1.6),
            boxShadow: const [
              BoxShadow(color: Color(0x66000000), blurRadius: 12),
            ],
          ),
          child: busy
              ? const Padding(
                  padding: EdgeInsets.all(22),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: HeritageColors.ritualGoldSoft,
                  ),
                )
              : Icon(
                  state.isPlaying
                      ? Icons.pause_rounded
                      : state.phase == PalmAudioPhase.finished
                      ? Icons.replay_rounded
                      : Icons.play_arrow_rounded,
                  size: 38,
                  color: HeritageColors.onDarkGold,
                ),
        ),
      ),
    );
  }
}
