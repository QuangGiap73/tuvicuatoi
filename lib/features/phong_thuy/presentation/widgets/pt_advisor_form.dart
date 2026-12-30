import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_advice_texts.dart';
import '../../domain/pt_request.dart';
import '../providers/pt_advisor_provider.dart';
import 'pt_advisor_card.dart';
import 'pt_toggles.dart';

/// Loại nhà, ô hỏi (tối đa 300 ký tự) và các gợi ý hỏi nhanh.
class PtAdvisorFormFields extends ConsumerStatefulWidget {
  const PtAdvisorFormFields({super.key});

  @override
  ConsumerState<PtAdvisorFormFields> createState() => _PtAdvisorFormState();
}

class _PtAdvisorFormState extends ConsumerState<PtAdvisorFormFields> {
  late final _focus = TextEditingController(
    text: ref.read(ptAdvisorFormProvider).focus,
  );

  static final _limit = [
    LengthLimitingTextInputFormatter(PtAdviseRequest.maxFocusLength),
  ];

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(ptAdvisorFormProvider);
    final controller = ref.read(ptAdvisorFormProvider.notifier);
    // Chọn gợi ý / bấm Xóa thì ô nhập theo state; đang gõ thì đã khớp sẵn.
    ref.listen(ptAdvisorFormProvider.select((s) => s.focus), (_, text) {
      if (_focus.text != text) {
        _focus.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PtSegmented<PtPropertyType>(
          semanticLabel: 'Loại nhà',
          options: PtPropertyType.values,
          selected: form.propertyType,
          labelOf: (t) => t.label,
          onSelect: controller.setPropertyType,
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('pt-advice-focus'),
          controller: _focus,
          onChanged: controller.setFocus,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          inputFormatters: _limit,
          textCapitalization: TextCapitalization.sentences,
          minLines: 3,
          maxLines: 6,
          cursorColor: HeritageColors.crimson,
          style: HeritageText.sans(size: 13, color: HeritageColors.ink),
          decoration: InputDecoration(
            filled: true,
            fillColor: HeritageColors.silkIvory,
            hintText:
                'Nhập điều bạn muốn hỏi, hoặc chọn nhanh gợi ý bên dưới...',
            hintMaxLines: 3,
            hintStyle: HeritageText.sans(
              size: 12,
              color: HeritageColors.inkMuted,
            ),
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: _border(HeritageColors.gold),
            focusedBorder: _border(HeritageColors.crimson),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${form.focus.length}/${PtAdviseRequest.maxFocusLength}',
                style: ptAdvisorBody(size: 11, color: HeritageColors.inkMuted),
              ),
            ),
            if (form.focus.isNotEmpty)
              PtAdvisorLink(label: 'Xóa', onTap: () => controller.setFocus('')),
          ],
        ),
        Text(
          'Chưa biết mô tả gì? Chạm chọn nhanh nhu cầu bên dưới:',
          style: ptAdvisorBody(size: 11, color: HeritageColors.inkMuted),
        ),
        const SizedBox(height: 8),
        _PromptGrid(focus: form.focus, onPick: controller.setFocus),
      ],
    );
  }
}

/// Gợi ý xếp hai cột cho gọn; chữ rất to thì mỗi gợi ý một dòng.
class _PromptGrid extends StatelessWidget {
  const _PromptGrid({required this.focus, required this.onPick});

  final String focus;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 1 : 2;
    final chips = [
      for (final prompt in ptQuickPrompts)
        _PromptChip(
          label: prompt.short,
          selected: focus == prompt.full,
          onTap: () => onPick(focus == prompt.full ? '' : prompt.full),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < chips.length; i += columns) ...[
          if (i > 0) const SizedBox(height: 8),
          // Hai ô cùng hàng cao bằng nhau dù một ô phải xuống dòng.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: chips[i]),
                if (columns == 2) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < chips.length
                        ? chips[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? HeritageColors.crimson : HeritageColors.silkIvory,
          border: Border.all(
            color: selected ? HeritageColors.crimson : HeritageColors.gold,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            weight: 500,
            color: selected ? HeritageColors.onCrimson : HeritageColors.ink,
          ),
        ),
      ),
    ),
  );
}
