import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../domain/palm_compare.dart';
import '../../../domain/palm_error.dart';
import '../../../domain/palm_result.dart';
import '../../providers/palm_other_hand_provider.dart';
import '../../providers/palm_result_ui_provider.dart';
import '../ritual/palm_ritual_chip.dart';
import 'palm_hand_map.dart';

/// Lớp "So Sánh 2 Tay": tay trái và tay phải cạnh nhau, kèm bảng đặc điểm
/// từng đường. Chạm một hàng để làm sáng đường đó trên cả hai tay.
class PalmCompareView extends ConsumerWidget {
  const PalmCompareView({required this.data, super.key});

  final PalmResultData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmOtherHandProvider(data.scanId);
    final async = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    return switch (async) {
      AsyncValue(:final value?) => _Pair(
        data: data,
        other: value,
        onReloadOther: notifier.reload,
      ),
      AsyncValue(:final error?) => _Message(
        text: error is PalmException
            ? error.message
            : PalmException.of(PalmErrorKind.unknown).message,
        action: 'Thử lại',
        onAction: notifier.reload,
      ),
      AsyncValue(hasValue: true) => _Message(
        text: data.hand == null
            ? 'Chưa nhận diện được đây là tay nào nên chưa so sánh được.'
            : 'Bạn chưa có lần quét ${data.hand!.opposite.label.toLowerCase()} '
                  'nào. Quét thêm tay còn lại để đặt hai tay cạnh nhau.',
        action: data.hand == null ? null : 'Quét tay còn lại',
        onAction: () => context.push(AppRoute.palm),
      ),
      _ => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: HeritageColors.ritualGoldSoft,
            ),
          ),
        ),
      ),
    };
  }
}

class _Pair extends StatelessWidget {
  const _Pair({
    required this.data,
    required this.other,
    required this.onReloadOther,
  });

  final PalmResultData data;
  final PalmResultData other;
  final Future<bool> Function() onReloadOther;

  @override
  Widget build(BuildContext context) {
    final pair = PalmHandPair.of(data, other);
    if (pair == null) {
      return const _Message(
        text: 'Hai lần quét cùng một tay nên chưa so sánh được.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Hand(
                data: pair.left,
                onReload: pair.left == other ? onReloadOther : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Hand(
                data: pair.right,
                onReload: pair.right == other ? onReloadOther : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Table(pair: pair),
      ],
    );
  }
}

class _Hand extends StatelessWidget {
  const _Hand({required this.data, this.onReload});

  final PalmResultData data;
  final Future<bool> Function()? onReload;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PalmHandMap(data: data, interactive: false, onReload: onReload),
      const SizedBox(height: 8),
      PalmRitualChip(data.handLabel ?? data.hand?.label ?? 'Bàn tay'),
      if (data.title.trim().isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          data.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HeritageText.sans(size: 10, color: HeritageColors.ritualText),
        ),
      ],
    ],
  );
}

class _Table extends ConsumerWidget {
  const _Table({required this.pair});

  final PalmHandPair pair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(palmResultUiProvider.select((s) => s.line));
    final ui = ref.read(palmResultUiProvider.notifier);
    final colors = {for (final l in pair.left.drawLines) l.code: l.color};
    return Column(
      children: [
        for (final row in pair.rows)
          InkWell(
            onTap: () => ui.toggleLine(row.code),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
              child: Opacity(
                opacity: highlight == null || highlight == row.code ? 1 : .5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color:
                                colors[row.code] ??
                                HeritageColors.ritualGoldSoft,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          row.name,
                          style: HeritageText.sans(
                            size: 10.5,
                            weight: 700,
                            color: HeritageColors.ritualTitle,
                          ),
                        ),
                        if (row.same) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Hai tay giống nhau',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HeritageText.sans(
                                size: 9.5,
                                color: HeritageColors.ritualMint,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _Cell(row.left)),
                        const SizedBox(width: 12),
                        Expanded(child: _Cell(row.right)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.isEmpty ? '—' : text,
    style: HeritageText.sans(
      size: 10.5,
      color: HeritageColors.ritualText,
      height: 1.4,
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            color: HeritageColors.ritualText,
            height: 1.5,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 12),
          HeritageCapsButton(
            label: action!,
            size: HeritageCapsSize.pill,
            fontSize: 11,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}
