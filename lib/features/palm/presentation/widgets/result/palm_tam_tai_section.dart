import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_analysis.dart';
import '../../../domain/palm_reading.dart';
import '../../../domain/palm_result.dart';
import 'palm_section_card.dart';

/// Điểm Tam Tài (Địa · Nhân · Thiên · Mệnh) và độ hài hòa tổng, kèm lời bình.
class PalmTamTaiSection extends StatelessWidget {
  const PalmTamTaiSection({
    required this.tamTai,
    required this.notes,
    super.key,
  });

  final PalmTamTai tamTai;
  final List<PalmTamTaiNote> notes;

  @override
  Widget build(BuildContext context) => PalmSection(
    title: 'Tam Tài Hài Hòa',
    child: PalmItemCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tamTai.harmony > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Text('ĐỘ HÀI HÒA TỔNG', style: palmLabelStyle()),
                  const Spacer(),
                  Text(
                    '${tamTai.harmony}/100',
                    style: HeritageText.serif(
                      size: 16,
                      color: HeritageColors.crimson,
                    ),
                  ),
                ],
              ),
            ),
          for (final pillar in tamTai.pillars) _ScoreRow(pillar: pillar),
          for (final note in notes) _Note(note: note),
        ],
      ),
    ),
  );
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.pillar});

  final PalmPillarScore pillar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                pillar.name,
                style: HeritageText.sans(
                  size: 11.5,
                  weight: 600,
                  color: HeritageColors.ink,
                ),
              ),
            ),
            Text(
              '${pillar.score}',
              style: HeritageText.sans(
                size: 11.5,
                weight: 700,
                color: palmLineColorDarker(pillar.line),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pillar.score / 100,
            minHeight: 6,
            backgroundColor: const Color(0x22000000),
            color: palmLineColorDarker(pillar.line),
          ),
        ),
        if (pillar.status.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(pillar.status, style: palmBodyStyle()),
        ],
      ],
    ),
  );
}

/// Màu đường đậm hơn một chút để đọc rõ trên nền giấy sáng.
Color palmLineColorDarker(PalmLineCode code) => switch (code) {
  PalmLineCode.life => const Color(0xFFC2403A),
  PalmLineCode.head => const Color(0xFFB88A1E),
  PalmLineCode.heart => const Color(0xFF2E9E75),
  PalmLineCode.fate => const Color(0xFF3B8FC4),
  PalmLineCode.other => palmLineColor(code),
};

/// Lời bình của từng trụ: thu gọn sẵn, chạm tiêu đề để đọc.
class _Note extends StatefulWidget {
  const _Note({required this.note});

  final PalmTamTaiNote note;

  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Divider(height: 1, color: Color(0x33C9A35B)),
      InkWell(
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.note.title,
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
              Icon(
                _open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: HeritageColors.crimson,
              ),
            ],
          ),
        ),
      ),
      if (_open)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(widget.note.text, style: palmBodyStyle()),
        ),
    ],
  );
}
