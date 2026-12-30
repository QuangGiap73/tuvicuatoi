import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../domain/pt_entitlement.dart';
import '../../domain/pt_format.dart';
import '../providers/pt_entitlement_provider.dart';
import '../pt_advisor_actions.dart';
import 'pt_advisor_card.dart';

/// Biểu phí của lượt sắp tới, nút mua combo và lời nhắc khi thiếu Xu.
class PtAdvisorPricing extends ConsumerWidget {
  const PtAdvisorPricing({super.key});

  static String _priceLine(PtEntitlement e) => switch (e.nextChargeSource) {
    PtChargeSource.unlimited => 'Không giới hạn lượt.',
    PtChargeSource.membershipFree =>
      'Miễn phí (còn ${e.monthlyFreeRemaining}/${e.monthlyFreeLimit} lượt Hội '
          'viên tháng này).',
    PtChargeSource.packCredit =>
      'Miễn phí từ Combo (còn ${e.packCredits} lượt).',
    _ =>
      '${ptCoinText(e.adviseCost)} Xu / lượt'
          '${e.authenticated ? ' · Ví hiện có ${ptCoinText(e.coinBalance)} Xu' : ' · Đăng nhập để nhận tư vấn'}'
          ' · Hoàn Xu tự động nếu có lỗi kết nối.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(ptEntitlementProvider);
    final e = wallet.entitlement;
    final short = e != null && e.authenticated && !e.canAffordNext;

    return PtAdvisorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Biểu phí Tư Vấn Nhà Ở:',
            style: ptAdvisorBody(weight: 700, color: HeritageColors.crimson),
          ),
          const SizedBox(height: 2),
          if (e != null)
            Text(
              _priceLine(e),
              key: const ValueKey('pt-price-line'),
              style: ptAdvisorBody(),
            )
          else if (wallet.loading)
            Text(
              'Đang kiểm tra biểu phí...',
              style: ptAdvisorBody(color: HeritageColors.inkMuted),
            )
          else ...[
            Text(
              'Không thể tải thông tin biểu phí Phong Thủy.',
              style: ptAdvisorBody(color: HeritageColors.inkMuted),
            ),
            PtAdvisorLink(
              label: 'Thử lại',
              onTap: ref.read(ptEntitlementProvider.notifier).refresh,
            ),
          ],
          if (short) ...[
            const SizedBox(height: 8),
            Text(
              'Số dư Ví Xu chưa đủ: Cần ${ptCoinText(e.nextAdviseCost)} Xu · '
              'Hiện có ${ptCoinText(e.coinBalance)} Xu · Thiếu '
              '${ptCoinText(e.shortfall)} Xu.',
              style: ptAdvisorBody(weight: 700, color: HeritageColors.crimson),
            ),
            PtAdvisorLink(
              label: 'Nạp Xu ngay →',
              onTap: () => PtAdvisorActions.topUp(context, ref),
            ),
          ],
          if (e != null && e.nextChargeSource != PtChargeSource.unlimited) ...[
            const SizedBox(height: 10),
            HeritageCapsButton(
              label: wallet.purchasing
                  ? 'Đang kích hoạt Combo...'
                  : 'Combo ${e.pack5Credits} lượt · '
                        '${ptCoinText(e.pack5Cost)} Xu (-20%)',
              tone: HeritageTone.gold,
              expand: true,
              shrinkLabel: true,
              onPressed: wallet.purchasing
                  ? null
                  : () => PtAdvisorActions.buyPack(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}
