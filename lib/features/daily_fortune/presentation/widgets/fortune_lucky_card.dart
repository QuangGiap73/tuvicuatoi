import 'package:flutter/material.dart';

import '../../domain/personal_fortune.dart';

class FortuneLuckyCard extends StatelessWidget {
  const FortuneLuckyCard({required this.fortune, super.key});

  final PersonalFortune fortune;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFD66D), Color(0xFFB87519), Color(0xFFFFD66D)],
      ),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF8DF), Color(0xFFFFE5AE), Color(0xFFFFF4D5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF8F5A17), width: .8),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const _Title(),
              Container(
                width: 1,
                height: 58,
                margin: const EdgeInsets.symmetric(horizontal: 9),
                color: const Color(0x55A56B20),
              ),
              Expanded(
                child: _LuckyValue(
                  icon: Icons.palette_rounded,
                  label: 'Màu may mắn',
                  value: fortune.luckyColor,
                  onTap: () => _showLuckyColorDetails(context, fortune),
                ),
              ),
            ],
          ),
          if (fortune.luckyColorReason.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 11,
                  color: Color(0xFFC58A22),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    fortune.luckyColorReason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF69502E),
                      fontSize: 8.5,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 105,
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              colors: [Color(0xFFFFE18B), Color(0xFFB77A17)],
            ),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF8A560F)),
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            color: Color(0xFFFFE7A4),
            size: 21,
          ),
        ),
        const SizedBox(width: 7),
        const Expanded(
          child: Text(
            'MAY MẮN\nTRONG NGÀY',
            style: TextStyle(
              fontFamily: 'serif',
              color: Color(0xFF35220C),
              fontSize: 11,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    ),
  );
}

class _LuckyValue extends StatelessWidget {
  const _LuckyValue({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Xem đầy đủ $label',
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFDDF0D7),
            border: Border.all(color: const Color(0xFF84A779)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF3D7759)),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF716044),
                        fontSize: 8.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value.trim().isEmpty ? '—' : value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        color: Color(0xFF30210F),
                        fontSize: 12.5,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.open_in_full_rounded,
                size: 13,
                color: Color(0xFF6B8E68),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _showLuckyColorDetails(
  BuildContext context,
  PersonalFortune fortune,
) => showDialog<void>(
  context: context,
  barrierColor: const Color(0xB8000812),
  builder: (dialogContext) {
    final height = MediaQuery.sizeOf(dialogContext).height;
    final color = fortune.luckyColor.trim();
    final reason = fortune.luckyColorReason.trim();
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 390, maxHeight: height * .72),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF9E6), Color(0xFFFFE2A5), Color(0xFFFFF4D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0xFFE0A83B), width: 2),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9EED4),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF79A274)),
                        ),
                        child: const Icon(
                          Icons.palette_rounded,
                          color: Color(0xFF397257),
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Text(
                          'MÀU MAY MẮN HÔM NAY',
                          style: TextStyle(
                            color: Color(0xFF43280F),
                            fontFamily: 'serif',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF69421B),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0x669B6723), height: 22),
                  const Text(
                    'Màu sắc vượng khí',
                    style: TextStyle(
                      color: Color(0xFF886124),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    color.isEmpty ? 'Đang cập nhật' : color,
                    style: const TextStyle(
                      color: Color(0xFF36200D),
                      fontFamily: 'serif',
                      fontSize: 23,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (reason.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Vì sao phù hợp với bạn?',
                      style: TextStyle(
                        color: Color(0xFF704719),
                        fontFamily: 'serif',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      reason,
                      style: const TextStyle(
                        color: Color(0xFF5B452B),
                        fontSize: 13,
                        height: 1.55,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  },
);
