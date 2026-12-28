import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/palm_audio.dart';

/// Bảng chọn giọng đọc; trả mã giọng đã chọn hoặc `null` khi đóng.
Future<String?> showPalmVoiceSheet(
  BuildContext context, {
  required List<PalmVoice> voices,
  required String? selected,
}) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => HeritageSheetFrame(
    title: 'Giọng Đọc AI Tuệ Chỉ',
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final v in voices)
            _VoiceTile(
              voice: v,
              selected: v.id == selected,
              onTap: () => Navigator.of(context).pop(v.id),
            ),
        ],
      ),
    ),
  ),
);

class _VoiceTile extends StatelessWidget {
  const _VoiceTile({
    required this.voice,
    required this.selected,
    required this.onTap,
  });

  final PalmVoice voice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: 'Giọng ${voice.name}',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            Text(
              voice.badge.isEmpty ? '🎙' : voice.badge,
              style: const TextStyle(fontSize: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voice.name,
                    style: HeritageText.serif(
                      size: 15,
                      weight: 700,
                      color: HeritageColors.ink,
                    ),
                  ),
                  if (voice.artist.isNotEmpty || voice.accent.isNotEmpty)
                    Text(
                      [
                        voice.artist,
                        voice.accent,
                      ].where((e) => e.isNotEmpty).join(' · '),
                      style: HeritageText.sans(
                        size: 11.5,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? HeritageColors.crimson : HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}
