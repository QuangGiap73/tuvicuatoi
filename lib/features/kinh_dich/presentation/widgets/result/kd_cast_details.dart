import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_cast_facts.dart';
import '../../providers/kd_result_view_provider.dart';
import 'kd_section_label.dart';
import 'kd_terms_sheet.dart';

/// Khối gập "Chi tiết lập quẻ" ở đầu lá quẻ: thời điểm, Tứ Trụ, tiết khí,
/// nhật thần, nguyệt lệnh, Tuần Không, Nguyệt Phá, Nhật Xung. Mặc định gập vì
/// người mới thường chưa cần; mở rồi thì giữ nguyên khi đổi tab.
class KdCastDetails extends ConsumerWidget {
  const KdCastDetails({required this.cast, super.key});

  final KdCast cast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = KdCastFacts.of(cast);
    if (!facts.hasDetails) return const SizedBox.shrink();
    final open = ref.watch(kdDetailOpenProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Toggle(
          open: open,
          onTap: ref.read(kdDetailOpenProvider.notifier).toggle,
        ),
        if (open) _Panel(facts: facts),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    label: 'Chi tiết lập quẻ',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: HeritageColors.gold.withValues(alpha: .12),
          border: Border.all(color: HeritageColors.gold.withValues(alpha: .7)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.event_note_outlined,
              size: 18,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Chi tiết lập quẻ',
                style: HeritageText.sans(
                  size: 12,
                  weight: 700,
                  color: HeritageColors.bronze,
                ),
              ),
            ),
            Icon(
              open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: HeritageColors.bronze,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.facts});

  final KdCastFacts facts;

  @override
  Widget build(BuildContext context) {
    final hasNote =
        facts.tuanKhong.isNotEmpty ||
        facts.nguyetPha.isNotEmpty ||
        facts.nhatXung.isNotEmpty;
    final hasTime = facts.solarTime.isNotEmpty || facts.lunarTime.isNotEmpty;
    final hasTerms =
        facts.solarTerm.isNotEmpty ||
        facts.nhatThan.isNotEmpty ||
        facts.nguyetLenh.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTime) ...[
          const _Label('THỜI ĐIỂM LẬP QUẺ'),
          _Fact('Phương pháp', facts.method),
          if (facts.solarTime.isNotEmpty) _Fact('Dương lịch', facts.solarTime),
          if (facts.lunarTime.isNotEmpty) _Fact('Âm lịch', facts.lunarTime),
        ],
        if (facts.hasPillars) ...[
          const _Label('TỨ TRỤ'),
          Row(
            children: [
              for (final (k, v) in facts.pillars) _Pillar(label: k, value: v),
            ],
          ),
        ],
        if (hasTerms || hasNote) const _Label('TIẾT KHÍ & NHẬT NGUYỆT'),
        if (facts.solarTerm.isNotEmpty) _Fact('Tiết khí', facts.solarTerm),
        if (facts.nhatThan.isNotEmpty) _Fact('Nhật thần', facts.nhatThan),
        if (facts.nguyetLenh.isNotEmpty) _Fact('Nguyệt lệnh', facts.nguyetLenh),
        if (hasNote) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (facts.tuanKhong.isNotEmpty)
                _Chip('Tuần Không: ${facts.tuanKhong.join(', ')}'),
              if (facts.nguyetPha.isNotEmpty)
                _Chip('Nguyệt Phá: ${facts.nguyetPha}', warn: true),
              if (facts.nhatXung.isNotEmpty)
                _Chip('Nhật Xung: ${facts.nhatXung}', warn: true),
            ],
          ),
        ],
        const _TermsLink(),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: KdSectionLabel(text),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: HeritageText.sans(size: 11, color: HeritageColors.inkMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: HeritageText.sans(size: 11, weight: 600, height: 1.35),
          ),
        ),
      ],
    ),
  );
}

class _Pillar extends StatelessWidget {
  const _Pillar({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: HeritageColors.gold.withValues(alpha: .5)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: HeritageText.sans(
              size: 10.5,
              color: HeritageColors.inkMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: HeritageText.serif(size: 14),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final base = warn ? HeritageColors.crimson : HeritageColors.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: base.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: base.withValues(alpha: .7)),
      ),
      child: Text(
        text,
        style: HeritageText.sans(
          size: 12,
          weight: 600,
          color: warn ? HeritageColors.crimson : HeritageColors.onGold,
        ),
      ),
    );
  }
}

class _TermsLink extends StatelessWidget {
  const _TermsLink();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Các từ này nghĩa là gì?',
    excludeSemantics: true,
    onTap: () => showKdTermsSheet(context),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showKdTermsSheet(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const Icon(
              Icons.help_outline_rounded,
              size: 16,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Các từ này nghĩa là gì?',
                style: HeritageText.sans(
                  size: 11,
                  weight: 600,
                  color: HeritageColors.bronze,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
