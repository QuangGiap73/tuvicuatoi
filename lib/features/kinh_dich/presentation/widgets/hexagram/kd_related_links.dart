import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/kd_hexagram.dart';

/// Ba quẻ liên quan: Hỗ (hạt nhân), Thác (đảo hào), Tông (lật ngược).
class KdRelatedLinks extends StatelessWidget {
  const KdRelatedLinks({
    required this.ho,
    required this.thac,
    required this.tong,
    super.key,
  });

  final KdHexagram? ho;
  final KdHexagram? thac;
  final KdHexagram? tong;

  @override
  Widget build(BuildContext context) {
    final items = <(String, KdHexagram)>[
      if (ho != null) ('HỖ', ho!),
      if (thac != null) ('THÁC', thac!),
      if (tong != null) ('TÔNG', tong!),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'QUẺ LIÊN QUAN',
            style: HeritageText.sans(
              size: 11.5,
              weight: 700,
              color: HeritageColors.bronze,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          for (final (label, h) in items)
            InkWell(
              onTap: () => context.push(AppRoute.kinhDichHexagram(h.id)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    SizedBox(
                      width: 58,
                      child: Text(
                        label,
                        style: HeritageText.sans(
                          size: 12,
                          weight: 700,
                          color: HeritageColors.inkMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '#${h.id} · ${h.hanVietName}',
                        style: HeritageText.serif(
                          size: 14.5,
                          color: HeritageColors.crimson,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: HeritageColors.bronze,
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
