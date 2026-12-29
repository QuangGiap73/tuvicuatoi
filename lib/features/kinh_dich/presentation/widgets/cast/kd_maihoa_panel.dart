import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/birth/lunar_date.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../domain/kd_coin_toss.dart';
import '../../../state/kd_cast_state.dart';
import '../../providers/kd_cast_provider.dart';
import '../kd_pill_tabs.dart';

/// Mai Hoa Dịch Số: lập quẻ từ thời điểm (giờ âm lịch) hoặc từ hai, ba số. Máy
/// chủ tính cả quẻ nên không có bước gieo từng hào.
class KdMaiHoaPanel extends ConsumerWidget {
  const KdMaiHoaPanel({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(kdCastProvider);
    final cast = ref.read(kdCastProvider.notifier);
    final time = s.maiHoaKind == KdMaiHoaKind.time;
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'MAI HOA DỊCH SỐ',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.ritualGoldSoft,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: KdPillTabs(
                  labels: [for (final k in KdMaiHoaKind.values) k.label],
                  selected: s.maiHoaKind.index,
                  unselectedTone: HeritageTone.obsidian,
                  onSelect: (i) => cast.setMaiHoaKind(KdMaiHoaKind.values[i]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (time) const _TimeCard() else const _NumbersCard(),
            const SizedBox(height: 14),
            if (s.error != null) ...[
              Text(
                s.error!.message,
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 12.5,
                  color: HeritageColors.ritualDanger,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
            ],
            HeritageCapsButton(
              label: s.casting ? 'Đang lập quẻ…' : 'Lập quẻ Mai Hoa',
              expand: true,
              leading: s.casting ? null : Icons.auto_awesome_outlined,
              onPressed: s.casting || !s.canSubmit ? null : onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mai Hoa theo giờ: hiện giờ địa chi và ngày âm lịch lúc này.
class _TimeCard extends ConsumerWidget {
  const _TimeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(kdClockProvider)();
    final lunar = LunarDate.fromSolar(now);
    return Column(
      children: [
        Text(
          'Giờ ${kdHourBranch(now)}',
          style: HeritageText.serif(
            size: 24,
            weight: 600,
            color: HeritageColors.ritualGoldSoft,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${lunar.day} tháng ${lunar.month}${lunar.isLeapMonth ? ' nhuận' : ''}'
          ' · Năm ${lunar.yearCanChi}',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 14.5,
            color: HeritageColors.ritualTitle,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Quẻ được lập từ thời điểm bạn bấm nút, theo âm lịch.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.ritualText,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

/// Mai Hoa theo số: hai số bắt buộc, số thứ ba (hào động) tùy chọn.
class _NumbersCard extends ConsumerStatefulWidget {
  const _NumbersCard();

  @override
  ConsumerState<_NumbersCard> createState() => _NumbersCardState();
}

class _NumbersCardState extends ConsumerState<_NumbersCard> {
  static const _labels = ['Số thứ nhất', 'Số thứ hai', 'Số thứ ba (tùy chọn)'];

  late final List<TextEditingController> _controllers;
  late final KdCastController _cast;

  @override
  void initState() {
    super.initState();
    _cast = ref.read(kdCastProvider.notifier);
    final numbers = ref.read(kdCastProvider).numbers;
    _controllers = [for (final n in numbers) TextEditingController(text: n)];
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gieo xong, quay lại gieo mới: nháp bị xóa thì các ô nhập cũng sạch.
    ref.listen(kdCastProvider.select((s) => s.numbers), (_, numbers) {
      for (var i = 0; i < _controllers.length; i++) {
        if (_controllers[i].text != numbers[i]) {
          _controllers[i].text = numbers[i];
        }
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _controllers.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _NumberField(
            label: _labels[i],
            controller: _controllers[i],
            onChanged: (v) => _cast.setNumber(i, v),
            action: i == 2 ? TextInputAction.done : TextInputAction.next,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Hai số đầu dựng quẻ trên và quẻ dưới; số thứ ba (nếu có) dùng để '
          'tính hào động.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 12,
            color: HeritageColors.ritualText,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.action,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.number,
    textInputAction: action,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(9),
    ],
    cursorColor: HeritageColors.ritualGold,
    style: HeritageText.sans(size: 15, color: HeritageColors.ritualTitle),
    decoration: InputDecoration(
      isDense: true,
      filled: true,
      fillColor: const Color(0x33000000),
      labelText: label,
      labelStyle: HeritageText.sans(size: 13, color: HeritageColors.ritualText),
      floatingLabelStyle: HeritageText.sans(
        size: 12,
        color: HeritageColors.ritualGoldSoft,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0x66D4AF37)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HeritageColors.ritualGold),
      ),
    ),
  );
}
