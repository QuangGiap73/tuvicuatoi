import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';

/// Hàng "Áp dụng mã ưu đãi từ Túi Gấm". Túi Gấm (SH-04) chưa có nên bấm vào
/// chỉ báo "sắp ra mắt".
class PackageVoucherRow extends StatelessWidget {
  const PackageVoucherRow({super.key});

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.fieldTight,
    fillWidth: true,
    shadow: false,
    onTap: () => showComingSoon(context, 'Túi Gấm'),
    child: Row(
      children: [
        const Icon(
          Icons.local_activity_outlined,
          size: 18,
          color: HeritageColors.crimson,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Áp dụng mã ưu đãi từ Túi Gấm',
            style: HeritageText.sans(size: 11, weight: 600),
          ),
        ),
        const HeritageIcon(
          HeritageIcons.chevronRight,
          color: HeritageColors.bronze,
          size: 14,
        ),
      ],
    ),
  );
}

/// Dòng cuối trang: kênh thanh toán theo nền tảng + lối vào lịch sử giao dịch.
class PackageFooter extends StatelessWidget {
  const PackageFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final store = defaultTargetPlatform == TargetPlatform.iOS
        ? 'App Store'
        : 'Google Play';
    final muted = HeritageText.sans(
      size: 10.5,
      color: HeritageColors.inkMuted,
      height: 1.5,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          style: muted,
          children: [
            TextSpan(text: 'Thanh toán bảo mật qua $store · '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push(AppRoute.coinTransactions),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Xem lịch sử giao dịch',
                    style: muted.copyWith(
                      color: HeritageColors.crimson,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
