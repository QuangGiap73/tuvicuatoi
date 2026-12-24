import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/palace_peek.dart';
import '../controllers/palace_detail_controller.dart';

/// Thẻ thông tin trong bảng "Soi cung": tiêu đề cung, đại hạn/tiểu hạn, các
/// nhóm sao, quan hệ tam hợp/xung chiếu/nhị hợp và luận giải chính tinh.
class PalacePeekCard extends StatelessWidget {
  const PalacePeekCard({required this.peek, super.key});

  final PalacePeek peek;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            peek.heading,
            style: HeritageText.serif(
              size: 13,
              weight: 700,
              color: HeritageColors.ink,
              height: 1.3,
            ),
          ),
          for (final fact in peek.facts)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(fact, style: _body),
            ),
          if (peek.stars.isNotEmpty) ...[
            const _Rule(),
            for (var i = 0; i < peek.stars.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _Line(peek.stars[i]),
            ],
          ],
          if (peek.relations.isNotEmpty) ...[
            const _Rule(),
            for (var i = 0; i < peek.relations.length; i++) ...[
              if (i > 0) const SizedBox(height: 4),
              _Line(peek.relations[i]),
            ],
          ],
          const _Rules(),
        ],
      ),
    ),
  );
}

final _body = HeritageText.sans(
  size: 12,
  weight: 400,
  color: HeritageColors.ink,
  height: 1.55,
);

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, color: Color(0x66C9A35B)),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.row);

  final PeekRow row;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: row.label,
          style: row.bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
        TextSpan(text: ' · ${row.value}'),
      ],
    ),
    style: _body,
  );
}

/// Luận giải chính tinh từ máy chủ. Chỉ phần này theo dõi controller nên khi
/// dữ liệu về, các dòng tĩnh phía trên không phải dựng lại.
class _Rules extends ConsumerWidget {
  const _Rules();

  static const _maxRules = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:rules, :loading, :error) = ref.watch(
      palaceDetailControllerProvider.select(
        (s) => (rules: s.rules, loading: s.isLoading, error: s.errorMessage),
      ),
    );
    final shown = [
      for (final rule in rules)
        if ((rule.summary.isNotEmpty ? rule.summary : rule.content).isNotEmpty)
          rule,
    ].take(_maxRules).toList(growable: false);
    if (shown.isEmpty && !loading && error == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Rule(),
        if (loading)
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Đang tải luận giải chính tinh…',
                  style: _body.copyWith(color: HeritageColors.inkMuted),
                ),
              ),
            ],
          )
        else if (error != null) ...[
          Text(error, style: _body.copyWith(color: HeritageColors.crimson)),
          const SizedBox(height: 8),
          HeritageCapsButton(
            label: 'Thử lại',
            size: HeritageCapsSize.pill,
            fontSize: 11,
            onPressed: () =>
                ref.read(palaceDetailControllerProvider.notifier).retry(),
          ),
        ] else
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: [
                  if (shown[i].name.isNotEmpty)
                    TextSpan(
                      text: '${shown[i].name}: ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  TextSpan(
                    text: shown[i].summary.isNotEmpty
                        ? shown[i].summary
                        : shown[i].content,
                  ),
                ],
              ),
              style: _body,
            ),
          ],
      ],
    );
  }
}
