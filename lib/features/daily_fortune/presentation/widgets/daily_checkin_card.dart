import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../wallet/domain/wallet_models.dart';
import '../../../wallet/presentation/wallet_controller.dart';
import '../../../wallet/presentation/widgets/check_in_day_cell.dart';

/// Khối Điểm Danh 7 ngày. Dữ liệu và thao tác dùng chung với ví Xu
/// (`walletControllerProvider`), nên điểm danh ở đây và ở Ví luôn khớp nhau.
class DailyCheckInCard extends ConsumerWidget {
  const DailyCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    if (!signedIn) return const _GuestPrompt();
    final info = ref.watch(walletControllerProvider.select((s) => s.info));
    if (info == null || info.checkInDays.isEmpty) {
      return const SizedBox.shrink();
    }
    return RepaintBoundary(child: _Panel(info: info));
  }
}

class _GuestPrompt extends StatelessWidget {
  const _GuestPrompt();

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    padding: const EdgeInsets.fromLTRB(22, 16, 18, 18),
    child: Row(
      children: [
        const HeritageSeal(icon: HeritageIcons.coin, size: 32, iconSize: 15),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Đăng nhập để điểm danh 7 ngày nhận Xu',
            style: HeritageText.serif(size: 12.5, height: 1.3),
          ),
        ),
        const SizedBox(width: 8),
        HeritageCapsButton(
          label: 'Đăng nhập',
          size: HeritageCapsSize.pill,
          fontSize: 10.5,
          horizontalPadding: 14,
          onPressed: () => context.push(
            AuthRoutePolicy.loginLocation(AppRoute.dailyFortune),
          ),
        ),
      ],
    ),
  );
}

class _Panel extends ConsumerWidget {
  const _Panel({required this.info});
  final EarnCoinsInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = info.checkInDays.take(7).toList();
    final busy = ref.watch(
      walletControllerProvider.select(
        (s) => s.activeActions.contains('checkin'),
      ),
    );
    return HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HeritageFrame(
            style: HeritageFrameStyle.plaque,
            shadow: false,
            // Lề trong phải lớn hơn viền 14dp của khung, nếu không nút bên
            // phải sẽ đè lên viền vàng.
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                const HeritageSeal(
                  icon: HeritageIcons.coin,
                  size: 30,
                  iconSize: 14,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Điểm Danh 7 Ngày',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.serif(
                          size: 13,
                          color: const Color(0xFFFFF6E0),
                        ),
                      ),
                      Text(
                        'Chuỗi: ${info.streakDays} / ${days.length} ngày',
                        style: HeritageText.sans(
                          size: 10,
                          weight: 400,
                          color: const Color(0xFFF2D595),
                        ),
                      ),
                    ],
                  ),
                ),
                HeritageCapsButton(
                  label: 'Nhiệm vụ ›',
                  tone: HeritageTone.gold,
                  size: HeritageCapsSize.pill,
                  fontSize: 9.5,
                  horizontalPadding: 16,
                  onPressed: () => context.push(AppRoute.earnCoins),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: CheckInDayCell(
                    day: days[i],
                    status: info.statusFor(days[i]),
                    busy: busy,
                    onClaim: () => _claim(context, ref),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    final message = await ref.read(walletControllerProvider.notifier).checkIn();
    if (context.mounted && message != null) showHeritageSnack(context, message);
  }
}
