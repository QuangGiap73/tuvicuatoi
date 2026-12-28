import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../state/palm_audio_state.dart';
import '../providers/palm_audio_provider.dart';
import '../widgets/audio/palm_audio_controls.dart';
import '../widgets/audio/palm_audio_loading_hint.dart';
import '../widgets/audio/palm_audio_locked_card.dart';
import '../widgets/audio/palm_audio_playlist.dart';
import '../widgets/audio/palm_audio_seek_bar.dart';
import '../widgets/audio/palm_audio_speed_row.dart';
import '../widgets/audio/palm_voice_sheet.dart';
import '../widgets/ritual/palm_ritual_page.dart';
import '../widgets/unlock/palm_unlock_sheet.dart';

/// TC-06 — Nghe giọng đọc AI các hồi luận giải.
class PalmAudioPage extends ConsumerStatefulWidget {
  const PalmAudioPage({required this.scanId, super.key});

  final String scanId;

  @override
  ConsumerState<PalmAudioPage> createState() => _PalmAudioPageState();
}

class _PalmAudioPageState extends ConsumerState<PalmAudioPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Chưa có nghe nền (`audio_service`): xuống nền thì tạm dừng.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `inactive` chỉ là bị che tạm (kéo thanh thông báo, hộp thoại hệ thống).
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive) {
      return;
    }
    ref.read(palmAudioProvider(widget.scanId).notifier).pauseForBackground();
  }

  void _back() => context.canPop()
      ? context.pop()
      : context.go(AppRoute.palmResultOf(widget.scanId));

  @override
  Widget build(BuildContext context) => PalmRitualPage(
    title: 'Nghe Luận Giải',
    onBack: _back,
    body: _Body(scanId: widget.scanId),
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.scanId});

  final String scanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmAudioProvider(scanId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final track = state.current;
    final locked = state.phase == PalmAudioPhase.locked;
    final next = state.nextIndex;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Center(
          child: Text(
            'TUỆ CHỈ AUDIO · ĐỌC TRẦM ẤM',
            style: HeritageText.sans(
              size: 10.5,
              weight: 700,
              letterSpacing: 1.6,
              color: HeritageColors.ritualGold,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: HeritageSeal(icon: HeritageIcons.pillarPalm, size: 132),
        ),
        const SizedBox(height: 18),
        if (track != null) ...[
          Text(
            'HỒI ${state.index + 1} / ${state.tracks.length} · '
            '${track.theme.label.toUpperCase()}',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              letterSpacing: 1.2,
              color: HeritageColors.ritualGoldSoft,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            track.title.isEmpty ? 'Hồi ${track.number}' : track.title,
            textAlign: TextAlign.center,
            style: HeritageText.serif(
              size: 22,
              weight: 700,
              height: 1.25,
              color: HeritageColors.ritualTitle,
            ),
          ),
        ],
        const SizedBox(height: 10),
        _VoiceLine(
          state: state,
          onTap: () => _pickVoice(context, state, controller),
        ),
        const SizedBox(height: 14),
        if (state.phase == PalmAudioPhase.error && state.message != null)
          _Notice(state.message!),
        if (state.phase == PalmAudioPhase.loadingClip)
          const PalmAudioLoadingHint(),
        // Chưa mở khóa thì nút phát/tua/tốc độ đều vô dụng: nhường chỗ cho thẻ
        // mở khóa ngay dưới tiêu đề thay vì để người dùng bấm vào nút chết.
        if (locked) ...[
          PalmAudioLockedCard(
            message: state.message,
            onUnlock: () => showPalmUnlockSheet(context, scanId),
            onShare: () =>
                showComingSoon(context, 'Chia sẻ để mở khóa giọng đọc'),
          ),
          const SizedBox(height: 22),
        ] else ...[
          PalmAudioSeekBar(
            progress: controller.progress,
            enabled:
                state.phase == PalmAudioPhase.playing ||
                state.phase == PalmAudioPhase.paused,
            onSeek: controller.seekTo,
          ),
          const SizedBox(height: 6),
          PalmAudioControls(
            state: state,
            onToggle: controller.togglePlay,
            onPrevious: controller.previous,
            onNext: controller.next,
            onBack15: controller.skipBack,
            onForward15: controller.skipForward,
          ),
          const SizedBox(height: 16),
          PalmAudioSpeedRow(speed: state.speed, onSelect: controller.setSpeed),
        ],
        if (!locked && next != null) ...[
          const SizedBox(height: 18),
          Center(
            child: Text(
              'Tiếp theo: ${state.tracks[next].label}',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.ritualText,
              ),
            ),
          ),
        ],
        if (!locked) const SizedBox(height: 22),
        Text(
          'DANH SÁCH CÁC HỒI',
          style: HeritageText.sans(
            size: 10.5,
            weight: 700,
            letterSpacing: 1.4,
            color: HeritageColors.ritualGold,
          ),
        ),
        const SizedBox(height: 8),
        PalmAudioPlaylist(state: state, onPlay: controller.playTrack),
      ],
    );
  }

  Future<void> _pickVoice(
    BuildContext context,
    PalmAudioState state,
    PalmAudioController controller,
  ) async {
    if (state.voices.isEmpty) return;
    final id = await showPalmVoiceSheet(
      context,
      voices: state.voices,
      selected: state.voiceId,
    );
    if (id != null) await controller.selectVoice(id);
  }
}

/// "Giọng Nữ Hà Nội · Ngọc Linh ›": chạm để đổi giọng.
class _VoiceLine extends StatelessWidget {
  const _VoiceLine({required this.state, required this.onTap});

  final PalmAudioState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final voice = state.voice;
    final label = voice == null
        ? (state.phase == PalmAudioPhase.preparing
              ? 'Đang chuẩn bị giọng đọc…'
              : 'Chưa có giọng đọc')
        : '${voice.badge.isEmpty ? '' : '${voice.badge} '}${voice.name}'
              '${voice.artist.isEmpty ? '' : ' · ${voice.artist}'}';
    return Center(
      child: Semantics(
        button: true,
        label: 'Đổi giọng đọc',
        child: GestureDetector(
          onTap: voice == null ? null : onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HeritageText.sans(
                      size: 12,
                      weight: 600,
                      color: HeritageColors.ritualGoldSoft,
                    ),
                  ),
                ),
                if (voice != null)
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: HeritageColors.ritualGoldSoft,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: HeritageText.sans(
        size: 12,
        height: 1.5,
        color: HeritageColors.ritualDanger,
      ),
    ),
  );
}
