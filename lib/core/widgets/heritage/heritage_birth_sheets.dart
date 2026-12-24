import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/heritage_tokens.dart';
import 'heritage_caps_button.dart';
import '../../birth/birth_profile.dart';

export 'heritage_birth_hour_sheet.dart';

const _sheetGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFF5E8CE), Color(0xFFEAD5AE)],
);

/// Khung chung của bảng mở từ dưới lên: bo đỉnh 24, tay nắm, tiêu đề Lora.
class _HeritageSheet extends StatelessWidget {
  const _HeritageSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: _sheetGradient,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      border: Border(top: BorderSide(color: HeritageColors.gold, width: 1.5)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: HeritageColors.gold.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: HeritageText.serif(size: 17, color: HeritageColors.ink),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    ),
  );
}

/// Chọn ngày sinh bằng ba bánh xe Ngày / Tháng / Năm.
///
/// Dương lịch giới hạn số ngày theo tháng và năm nhuận; Âm lịch cho tối đa 30
/// ngày vì tháng âm có thể đủ 30 ngày.
Future<BirthDate?> showBirthDateSheet(
  BuildContext context, {
  required BirthCalendar calendar,
  BirthDate? initial,
}) => showModalBottomSheet<BirthDate>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  builder: (_) => _HeritageSheet(
    title: calendar == BirthCalendar.lunar
        ? 'Ngày sinh (Âm lịch)'
        : 'Ngày sinh (Dương lịch)',
    child: _BirthDateWheels(calendar: calendar, initial: initial),
  ),
);

class _BirthDateWheels extends StatefulWidget {
  const _BirthDateWheels({required this.calendar, this.initial});

  final BirthCalendar calendar;
  final BirthDate? initial;

  @override
  State<_BirthDateWheels> createState() => _BirthDateWheelsState();
}

class _BirthDateWheelsState extends State<_BirthDateWheels> {
  static const _firstYear = 1900;
  static final _lastYear = DateTime.now().year;
  static const _defaultYear = 1995;

  late int _day, _month, _year;
  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _day = initial?.day ?? 1;
    _month = initial?.month ?? 1;
    _year = initial?.year ?? _defaultYear;
    _dayController = FixedExtentScrollController(initialItem: _day - 1);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _yearController = FixedExtentScrollController(
      initialItem: _year - _firstYear,
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int get _maxDay => BirthDate.maxDay(widget.calendar, _month, _year);

  /// Đổi tháng/năm có thể làm ngày hiện tại vượt giới hạn (31/02): hạ về ngày
  /// lớn nhất và cuộn bánh xe ngày theo.
  void _clampDay() {
    if (_day <= _maxDay) return;
    _day = _maxDay;
    _dayController.jumpToItem(_day - 1);
  }

  @override
  Widget build(BuildContext context) {
    final years = _lastYear - _firstYear + 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final caption in const ['Ngày', 'Tháng', 'Năm'])
              Expanded(
                child: Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: HeritageText.sans(
                    size: 10,
                    weight: 600,
                    color: HeritageColors.bronze,
                    letterSpacing: .6,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: 170,
          child: Row(
            children: [
              _Wheel(
                label: 'Ngày',
                controller: _dayController,
                count: _maxDay,
                format: (i) => '${i + 1}',
                onChanged: (i) => setState(() => _day = i + 1),
              ),
              _Wheel(
                label: 'Tháng',
                controller: _monthController,
                count: 12,
                format: (i) => '${i + 1}',
                onChanged: (i) => setState(() {
                  _month = i + 1;
                  _clampDay();
                }),
              ),
              _Wheel(
                label: 'Năm',
                controller: _yearController,
                count: years,
                format: (i) => '${_firstYear + i}',
                onChanged: (i) => setState(() {
                  _year = _firstYear + i;
                  _clampDay();
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        HeritageCapsButton(
          label: 'Xong · ${BirthDate(day: _day, month: _month, year: _year)}',
          expand: true,
          onPressed: () => Navigator.of(
            context,
          ).pop(BirthDate(day: _day, month: _month, year: _year)),
        ),
      ],
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.label,
    required this.controller,
    required this.count,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final FixedExtentScrollController controller;
  final int count;
  final String Function(int index) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: label,
      child: CupertinoPicker.builder(
        scrollController: controller,
        itemExtent: 36,
        childCount: count,
        magnification: 1.08,
        useMagnifier: true,
        selectionOverlay: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(
                color: HeritageColors.gold.withValues(alpha: .8),
              ),
            ),
          ),
        ),
        onSelectedItemChanged: (index) {
          HapticFeedback.selectionClick();
          onChanged(index);
        },
        itemBuilder: (context, index) => Center(
          child: Text(
            format(index),
            style: HeritageText.sans(
              size: 17,
              weight: 600,
              color: HeritageColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
