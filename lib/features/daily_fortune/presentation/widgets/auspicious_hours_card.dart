import 'package:flutter/material.dart';

import '../../domain/daily_fortune.dart';
import '../../domain/fortune_hour.dart';

class AuspiciousHoursCard extends StatefulWidget {
  const AuspiciousHoursCard({required this.fortune, super.key});

  final DailyFortune fortune;

  @override
  State<AuspiciousHoursCard> createState() => _AuspiciousHoursCardState();
}

class _AuspiciousHoursCardState extends State<AuspiciousHoursCard> {
  bool _showAll = false;
  bool _personalized = false;

  bool get _hasPersonalizedHours =>
      widget.fortune.personal?.personalizedHours.isNotEmpty == true;

  @override
  void didUpdateWidget(covariant AuspiciousHoursCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hadPersonalized =
        oldWidget.fortune.personal?.personalizedHours.isNotEmpty == true;
    if (hadPersonalized && !_hasPersonalizedHours) {
      _personalized = false;
      _showAll = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendarHours = widget.fortune.calendar.hours;
    final personalHours =
        widget.fortune.personal?.personalizedHours ?? const [];
    final auspiciousHours = calendarHours
        .where((hour) => hour.isAuspicious)
        .toList(growable: false);
    final compatibleHours = personalHours
        .where(_isCompatible)
        .toList(growable: false);
    final sourceHours = _personalized ? personalHours : calendarHours;
    final highlightedHours = _personalized ? compatibleHours : auspiciousHours;
    final hours = _showAll ? sourceHours : highlightedHours;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(11, 12, 11, 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0C2638), Color(0xFF071B2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFC99839), width: 1.2),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SunEmblem(),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GIỜ TRONG NGÀY',
                      style: TextStyle(
                        fontFamily: 'serif',
                        color: Color(0xFFFFD77C),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      _personalized
                          ? 'Đối chiếu Hoàng Đạo với tuổi và lá số'
                          : 'Hoàng Đạo và Hắc Đạo chung của ngày',
                      style: const TextStyle(
                        color: Color(0xFFBCA980),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          _HourModeTabs(
            personalized: _personalized,
            personalEnabled: _hasPersonalizedHours,
            onChanged: (value) => setState(() {
              _personalized = value;
              _showAll = false;
            }),
          ),
          const SizedBox(height: 11),
          if (hours.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _personalized
                    ? 'Chưa có khung giờ hợp tuổi trong dữ liệu lá số này.'
                    : 'Chưa có dữ liệu giờ Hoàng Đạo.',
                style: TextStyle(color: Color(0xFFCAB98F), fontSize: 10.5),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final itemWidth = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  key: ValueKey(_showAll),
                  spacing: gap,
                  runSpacing: 8,
                  children: hours
                      .map(
                        (hour) => SizedBox(
                          width: itemWidth,
                          child: _HourTile(
                            hour: hour,
                            personalized: _personalized,
                          ),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            ),
          if (sourceHours.length > highlightedHours.length) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _showAll = !_showAll),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFFFD77C),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFF80652F)),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: Icon(
                  _showAll
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.schedule_rounded,
                  size: 17,
                ),
                label: Text(
                  _showAll
                      ? _personalized
                            ? 'Chỉ xem giờ hợp lá số'
                            : 'Thu gọn giờ Hoàng Đạo'
                      : 'Xem đủ 12 khung giờ',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static bool _isCompatible(FortuneHour hour) {
    final value = [
      hour.affinityType,
      hour.affinityLabel,
      hour.affinityBadge,
    ].whereType<String>().join(' ').toLowerCase();
    return value.contains('hợp') || value.contains('quý nhân');
  }
}

class _HourModeTabs extends StatelessWidget {
  const _HourModeTabs({
    required this.personalized,
    required this.personalEnabled,
    required this.onChanged,
  });

  final bool personalized;
  final bool personalEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 38,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xFF061522),
      border: Border.all(color: const Color(0xFF80652F)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: _HourModeButton(
            label: 'HOÀNG ĐẠO CHUNG',
            selected: !personalized,
            enabled: true,
            onTap: () => onChanged(false),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _HourModeButton(
            label: 'HỢP VỚI LÁ SỐ',
            selected: personalized,
            enabled: personalEnabled,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    ),
  );
}

class _HourModeButton extends StatelessWidget {
  const _HourModeButton({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? const Color(0xFFD4A13D) : Colors.transparent,
    borderRadius: BorderRadius.circular(7),
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(7),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: !enabled
                ? const Color(0xFF59636A)
                : selected
                ? const Color(0xFF271702)
                : const Color(0xFFD8C69C),
            fontSize: 8.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

class _SunEmblem extends StatelessWidget {
  const _SunEmblem();

  @override
  Widget build(BuildContext context) => Container(
    width: 37,
    height: 37,
    decoration: BoxDecoration(
      gradient: const RadialGradient(
        colors: [Color(0xFFFFE89B), Color(0xFFE4A52E)],
      ),
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFFFFD978)),
    ),
    child: const Icon(
      Icons.wb_sunny_rounded,
      color: Color(0xFF754510),
      size: 21,
    ),
  );
}

class _HourTile extends StatelessWidget {
  const _HourTile({required this.hour, required this.personalized});

  final FortuneHour hour;
  final bool personalized;

  @override
  Widget build(BuildContext context) {
    final good = hour.isAuspicious;
    final affinity =
        hour.affinityLabel ?? hour.affinityBadge ?? hour.affinityType ?? '';
    final detail = personalized && affinity.trim().isNotEmpty
        ? '${good ? 'Hoàng Đạo' : 'Hắc Đạo'} • $affinity'
        : hour.starName.isEmpty
        ? (good ? 'Hoàng Đạo' : 'Hắc Đạo')
        : hour.starName;
    return Container(
      height: personalized ? 70 : 62,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: good
              ? const [Color(0xFF173449), Color(0xFF0C2436)]
              : const [Color(0xFF172431), Color(0xFF101A24)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(
          color: good ? const Color(0xFFC99737) : const Color(0xFF536474),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF102A3D),
              shape: BoxShape.circle,
              border: Border.all(
                color: good ? const Color(0xFFD4A13D) : const Color(0xFF71808D),
              ),
            ),
            child: Text(
              hour.branch,
              style: const TextStyle(
                fontFamily: 'serif',
                color: Color(0xFFFFD77C),
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hour.time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFE5AD),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: good
                        ? const Color(0x553C802B)
                        : const Color(0x55465767),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: good
                          ? const Color(0xFF759D55)
                          : const Color(0xFF647382),
                      width: .7,
                    ),
                  ),
                  child: Text(
                    detail,
                    maxLines: personalized ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: good
                          ? const Color(0xFFC9DDAE)
                          : const Color(0xFFB8C2CB),
                      fontSize: 7.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
