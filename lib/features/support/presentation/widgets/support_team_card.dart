import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../domain/support_format.dart';
import '../../domain/support_models.dart';
import '../controllers/support_chat_controller.dart';

/// Thẻ đầu cuộc trò chuyện: đội hỗ trợ + trạng thái phiếu hiện tại.
///
/// Chỉ theo dõi phiếu (không theo dõi danh sách tin) nên tin mới tới không
/// làm thẻ này dựng lại.
class SupportTeamCard extends ConsumerWidget {
  const SupportTeamCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticket = ref.watch(
      supportChatControllerProvider.select((s) => s.ticket),
    );
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ban Chăm Sóc Hội Viên',
                    style: HeritageText.serif(
                      size: 13.5,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ticket != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: _StatusDot(status: ticket.status),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          supportStatusLine(ticket),
                          style: HeritageText.sans(
                            size: 10.5,
                            color: HeritageColors.inkMuted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final SupportTicketStatus status;

  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: switch (status) {
        SupportTicketStatus.resolved ||
        SupportTicketStatus.closed => HeritageColors.inkMuted,
        SupportTicketStatus.waitingCustomer => HeritageColors.crimson,
        _ => const Color(0xFF3F8F5B),
      },
    ),
  );
}
