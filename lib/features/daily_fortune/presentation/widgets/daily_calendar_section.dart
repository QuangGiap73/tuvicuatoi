import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/daily_calendar.dart';
import '../../domain/daily_fortune.dart';

const _goodGreen = Color(0xFF2E6F40);
const _badRed = Color(0xFF9B1C1C);

/// Tab Lịch Vạn Niên: can chi ngày, Trực, Nhị Thập Bát Tú, việc nên/kiêng và
/// các thông số lịch. Toàn bộ lấy từ phần `dailyCalendar` của API.
class DailyCalendarSection extends StatelessWidget {
  const DailyCalendarSection({required this.fortune, super.key});

  final DailyFortune fortune;

  @override
  Widget build(BuildContext context) {
    final c = fortune.calendar;
    return Column(
      children: [
        _CanChiPanel(calendar: c),
        const SizedBox(height: 12),
        _ActivitiesCard(calendar: c),
        const SizedBox(height: 12),
        _FactsCard(calendar: c),
      ],
    );
  }
}

class _CanChiPanel extends StatelessWidget {
  const _CanChiPanel({required this.calendar});
  final DailyCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final truc = calendar.truc;
    final mansion = calendar.lunarMansion;
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NGÀY CAN CHI',
                      style: HeritageText.sans(
                        size: 9.5,
                        weight: 700,
                        color: const Color(0xFFE9C878),
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        calendar.canChiDay,
                        calendar.dayNayin,
                      ].where((e) => e.isNotEmpty).join(' · '),
                      style: HeritageText.serif(
                        size: 15,
                        color: const Color(0xFFFFF8E8),
                      ),
                    ),
                  ],
                ),
              ),
              if (truc != null && truc.quality.isNotEmpty)
                HeritageCapsButton(
                  label: truc.quality,
                  tone: HeritageTone.gold,
                  size: HeritageCapsSize.pill,
                  fontSize: 10,
                  horizontalPadding: 14,
                  onPressed: null,
                  decorative: true,
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0x47F0CF82)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _Cell(
                  label: 'Trực ngày',
                  value: truc == null
                      ? '—'
                      : 'Trực ${truc.name}${truc.type.isEmpty ? '' : ' (${truc.type})'}',
                  good: truc?.type.contains('Hoàng') ?? true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Cell(
                  label: 'Nhị Thập Bát Tú',
                  value: mansion == null ? '—' : 'Sao ${mansion.name}',
                  good: !(mansion?.nature.contains('Hung') ?? false),
                  neutral: mansion == null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    required this.good,
    this.neutral = false,
  });

  final String label;
  final String value;
  final bool good;
  final bool neutral;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardDarkTile,
    shadow: false,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: HeritageText.sans(
            size: 9,
            weight: 400,
            color: const Color(0xFFE9C878),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: HeritageText.sans(
            size: 11,
            weight: 600,
            color: neutral
                ? const Color(0xFFFFF8E8)
                : good
                ? const Color(0xFFB9F5C8)
                : const Color(0xFFFFB4A8),
          ),
        ),
      ],
    ),
  );
}

class _ActivitiesCard extends StatelessWidget {
  const _ActivitiesCard({required this.calendar});
  final DailyCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final good = calendar.recommendedActivities;
    final bad = calendar.restrictedActivities;
    final trucSummary = calendar.truc?.summary ?? '';
    final mansion = calendar.lunarMansion;
    if (good.isEmpty && bad.isEmpty && trucSummary.isEmpty) {
      return const SizedBox.shrink();
    }
    final body = HeritageText.sans(
      size: 11.5,
      weight: 400,
      color: HeritageColors.inkLabel,
      height: 1.5,
    );
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (good.isNotEmpty)
              _Line('Nên làm:', _goodGreen, good.join(', '), body),
            if (bad.isNotEmpty) ...[
              if (good.isNotEmpty) const SizedBox(height: 6),
              _Line('Kiêng kỵ:', _badRed, bad.join(', '), body),
            ],
            if (trucSummary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Trực ${calendar.truc!.name}: $trucSummary',
                style: body.copyWith(color: HeritageColors.inkMuted),
              ),
            ],
            if (mansion != null && mansion.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                mansion.description,
                style: body.copyWith(color: HeritageColors.inkMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.color, this.text, this.style);
  final String label;
  final Color color;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: style,
      children: [
        TextSpan(
          text: '$label ',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        TextSpan(text: text),
      ],
    ),
  );
}

class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.calendar});
  final DailyCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final facts = <(String, String?)>[
      ('Âm lịch', calendar.lunarDateLabel),
      ('Tháng', calendar.canChiMonth),
      ('Năm', calendar.canChiYear),
      ('Tiết khí', calendar.solarTerm),
      ('Hỷ thần', calendar.joyDirection),
      ('Tài thần', calendar.wealthDirection),
      ('Hạc thần', calendar.badDirection),
      ('Ngũ hành ngày', calendar.dayElement),
    ].where((f) => f.$2 != null && f.$2!.trim().isNotEmpty).toList();
    if (facts.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < facts.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Fact(facts[i].$1, facts[i].$2!)),
            Expanded(
              child: i + 1 < facts.length
                  ? _Fact(facts[i + 1].$1, facts[i + 1].$2!)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Thông Số Lịch',
              style: HeritageText.serif(
                size: 13,
                color: HeritageColors.crimson,
              ),
            ),
            const SizedBox(height: 10),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: HeritageText.sans(
          size: 9.5,
          weight: 600,
          color: HeritageColors.bronze,
        ),
      ),
      const SizedBox(height: 1),
      Text(value, style: HeritageText.sans(size: 11.5, weight: 600)),
    ],
  );
}
