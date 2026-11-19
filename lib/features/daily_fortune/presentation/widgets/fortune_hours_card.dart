import 'package:flutter/material.dart';

import '../../domain/daily_fortune.dart';
import '../../domain/fortune_hour.dart';

class FortuneHoursCard extends StatelessWidget {
  const FortuneHoursCard({required this.fortune, super.key});
  final DailyFortune fortune;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xF2071A29),
      border: Border.all(color: const Color(0xFFD5A443), width: 1.2),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_compatibleHours.isNotEmpty) ...[
          _CompatibleHours(hours: _compatibleHours),
          const SizedBox(height: 8),
        ],
        if (fortune.personal case final personal?) ...[
          _AgeCompatibility(
            relationType: personal.branchRelationType,
            description: personal.branchRelationDescription,
          ),
          const SizedBox(height: 8),
        ],
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AdvicePanel(
                  title: 'VIỆC NÊN LÀM',
                  items: fortune.shouldDo,
                  positive: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _AdvicePanel(
                  title: 'VIỆC NÊN KIÊNG',
                  items: fortune.shouldAvoid,
                  positive: false,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  List<FortuneHour> get _compatibleHours =>
      (fortune.personal?.personalizedHours ?? const <FortuneHour>[])
          .where((hour) {
            final relation = [
              hour.affinityType,
              hour.affinityLabel,
              hour.affinityBadge,
            ].whereType<String>().join(' ').toLowerCase();
            return relation.contains('hợp') || relation.contains('quý nhân');
          })
          .take(4)
          .toList(growable: false);
}

class _CompatibleHours extends StatelessWidget {
  const _CompatibleHours({required this.hours});

  final List<FortuneHour> hours;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Row(
        children: [
          Icon(Icons.group_rounded, color: Color(0xFFFFC84D), size: 18),
          SizedBox(width: 6),
          Text(
            'GIỜ HỢP TUỔI',
            style: TextStyle(
              color: Color(0xFFFFD77C),
              fontFamily: 'serif',
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          final itemWidth = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: 8,
            children: [
              for (final hour in hours)
                SizedBox(
                  width: itemWidth,
                  child: _CompatibleHourTile(hour: hour),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _CompatibleHourTile extends StatelessWidget {
  const _CompatibleHourTile({required this.hour});

  final FortuneHour hour;

  @override
  Widget build(BuildContext context) {
    final type = hour.affinityType?.trim() ?? '';
    final detail = _firstNotEmpty([
      hour.affinityLabel,
      hour.affinityBadge,
      hour.time,
    ]);
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9B8),
        border: Border.all(color: const Color(0xFFD89B2B), width: 1.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF6D98E),
              shape: BoxShape.circle,
            ),
            child: Text(
              _branchEmoji(hour.branch),
              style: const TextStyle(fontSize: 19),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.isEmpty ? hour.branch : '${hour.branch} · $type',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5B351B),
                    fontFamily: 'serif',
                    fontSize: 10.5,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF765234),
                      fontSize: 8.5,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _firstNotEmpty(List<String?> values) {
    for (final value in values) {
      final normalized = value?.trim() ?? '';
      if (normalized.isNotEmpty) return normalized;
    }
    return '';
  }

  static String _branchEmoji(String branch) => switch (branch.trim()) {
    'Tý' => '🐭',
    'Sửu' => '🐮',
    'Dần' => '🐯',
    'Mão' => '🐰',
    'Thìn' => '🐲',
    'Tỵ' => '🐍',
    'Ngọ' => '🐴',
    'Mùi' => '🐐',
    'Thân' => '🐵',
    'Dậu' => '🐔',
    'Tuất' => '🐶',
    'Hợi' => '🐷',
    _ => '✦',
  };
}

class _AgeCompatibility extends StatelessWidget {
  const _AgeCompatibility({
    required this.relationType,
    required this.description,
  });

  final String relationType;
  final String description;

  @override
  Widget build(BuildContext context) {
    final type = relationType.trim();
    final detail = description.trim();
    if (type.isEmpty && detail.isEmpty) return const SizedBox.shrink();
    final negative = _isNegative(type);
    final color = negative ? const Color(0xFFFFA0A8) : const Color(0xFF69E0B3);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        border: Border.all(color: color.withValues(alpha: .65)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            negative ? Icons.warning_amber_rounded : Icons.handshake_outlined,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.isEmpty ? 'XUNG HỢP TUỔI HÔM NAY' : 'HỢP TUỔI · $type',
                  style: TextStyle(
                    color: color,
                    fontFamily: 'serif',
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: Color(0xFFEDE2CE),
                      fontSize: 10,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool _isNegative(String value) {
    final normalized = value.toLowerCase();
    return normalized.contains('xung') ||
        normalized.contains('hại') ||
        normalized.contains('khắc') ||
        normalized.contains('phá') ||
        normalized.contains('tuyệt');
  }
}

class _AdvicePanel extends StatelessWidget {
  const _AdvicePanel({
    required this.title,
    required this.items,
    required this.positive,
  });
  final String title;
  final List<String> items;
  final bool positive;
  @override
  Widget build(BuildContext context) {
    final color = positive ? const Color(0xFFB8D49C) : const Color(0xFFE2B0B3);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: positive
              ? const [Color(0xFF205044), Color(0xFF173A33)]
              : const [Color(0xFF5B333B), Color(0xFF43282E)],
        ),
        border: Border.all(
          color: positive ? const Color(0xFF839A79) : const Color(0xFFA7797D),
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                positive ? Icons.eco_rounded : Icons.cancel_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'serif',
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (items.isEmpty)
            const Text(
              'Đang cập nhật',
              style: TextStyle(color: Colors.white60, fontSize: 10),
            )
          else
            ...items
                .take(5)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 10,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                width: 3,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              color: Color(0xFFEDE2CE),
                              fontSize: 10,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
