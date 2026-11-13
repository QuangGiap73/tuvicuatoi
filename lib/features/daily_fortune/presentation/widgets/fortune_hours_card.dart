import 'package:flutter/material.dart';

import '../../domain/daily_fortune.dart';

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
