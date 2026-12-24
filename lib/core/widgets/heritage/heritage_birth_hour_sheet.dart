import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../birth/birth_profile.dart';
import 'heritage_background.dart';
import 'heritage_caps_button.dart';
import 'heritage_sheet_frame.dart';

/// BS-03: "Chọn 12 Canh Giờ Sinh".
///
/// Lưới 3×4 ô giờ; chạm ô để chọn (ô đang chọn đỏ son), rồi bấm
/// "Xác Nhận Giờ Sinh" mới trả kết quả. "Đóng" hoặc vuốt xuống thì không đổi gì.
Future<BirthHour?> showBirthHourSheet(
  BuildContext context, {
  BirthHour? selected,
}) => showModalBottomSheet<BirthHour>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  builder: (_) => _BirthHourSheet(initial: selected),
);

class _BirthHourSheet extends StatefulWidget {
  const _BirthHourSheet({this.initial});

  final BirthHour? initial;

  @override
  State<_BirthHourSheet> createState() => _BirthHourSheetState();
}

class _BirthHourSheetState extends State<_BirthHourSheet> {
  late BirthHour? _picked = widget.initial;

  void _pick(BirthHour hour) {
    if (hour == _picked) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = hour);
  }

  @override
  Widget build(BuildContext context) => HeritageSheetFrame(
    title: 'Chọn 12 Canh Giờ Sinh',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeritageSectionTitle('CHUẨN GIỜ VIỆT NAM GMT+7'),
        const SizedBox(height: 14),
        _HourGrid(picked: _picked, onPick: _pick),
        const SizedBox(height: 14),
        HeritageCapsButton(
          label: 'Xác Nhận Giờ Sinh',
          expand: true,
          onPressed: _picked == null
              ? null
              : () => Navigator.of(context).pop(_picked),
        ),
      ],
    ),
  );
}

class _HourGrid extends StatelessWidget {
  const _HourGrid({required this.picked, required this.onPick});

  final BirthHour? picked;
  final ValueChanged<BirthHour> onPick;

  static const _columns = 3;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final hours = BirthHour.values;
    return Column(
      children: [
        for (var row = 0; row < hours.length ~/ _columns; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var col = 0; col < _columns; col++) ...[
                if (col > 0) const SizedBox(width: _gap),
                Expanded(
                  child: _HourCell(
                    hour: hours[row * _columns + col],
                    selected: hours[row * _columns + col] == picked,
                    onTap: onPick,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _HourCell extends StatelessWidget {
  const _HourCell({
    required this.hour,
    required this.selected,
    required this.onTap,
  });

  final BirthHour hour;
  final bool selected;
  final ValueChanged<BirthHour> onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    label: hour.label,
    child: ExcludeSemantics(
      child: HeritageCapsButton(
        label: hour.gridLabel,
        tone: selected ? HeritageTone.crimson : HeritageTone.gold,
        size: HeritageCapsSize.pill,
        fontSize: 10.5,
        horizontalPadding: 8,
        expand: true,
        onPressed: () => onTap(hour),
      ),
    ),
  );
}
