import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/auth_route_policy.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/daily_fortune_controller.dart';
import '../state/daily_fortune_state.dart';
import 'daily_aspect_cards.dart';
import 'daily_chart_picker.dart';
import 'daily_fortune_hero.dart';

/// Tab Vận Cá Nhân. Chọn đúng trạng thái: đang tải, lỗi, chưa đăng nhập,
/// chưa có lá số, hoặc đầy đủ vận khí.
class DailyPersonalSection extends ConsumerWidget {
  const DailyPersonalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      dailyFortuneControllerProvider.select(
        (s) => (
          phase: s.phase,
          hasFortune: s.fortune != null,
          hasPersonal: s.fortune?.personal != null,
          busy: s.isReadingLoading || s.isChartsLoading,
          error: s.readingErrorMessage ?? s.errorMessage,
          hasCharts: s.charts.isNotEmpty,
        ),
      ),
    );
    final signedIn = ref.watch(authSessionUserIdProvider) != null;
    final controller = ref.read(dailyFortuneControllerProvider.notifier);

    if (!view.hasFortune) {
      return view.phase == DailyFortunePhase.failure
          ? _MessageCard(
              title: 'Chưa tải được dữ liệu ngày',
              message: view.error ?? 'Vui lòng kiểm tra kết nối và thử lại.',
              action: 'Thử lại',
              onAction: () => controller.load(force: true),
            )
          : const _LoadingPanel('Đang mở lịch ngày…');
    }
    if (view.hasPersonal) return const _PersonalContent();
    if (view.busy) return const _LoadingPanel('Đang luận vận theo lá số…');
    if (!signedIn) {
      return _MessageCard(
        title: 'Xem vận khí riêng của bạn',
        message:
            'Đăng nhập và chọn lá số để nhận điểm vận khí, Tứ Hóa và lời khuyên '
            'công việc, tài lộc, tình cảm, sức khỏe cho từng ngày.',
        action: 'Đăng nhập',
        onAction: () =>
            context.push(AuthRoutePolicy.loginLocation(AppRoute.dailyFortune)),
      );
    }
    if (!view.hasCharts) {
      return _MessageCard(
        title: 'Bạn chưa có lá số',
        message:
            'Lập và lưu một lá số Tử Vi để xem vận hạn cá nhân mỗi ngày. '
            'Lịch Vạn Niên và giờ Hoàng Đạo bên dưới vẫn xem được bình thường.',
        action: 'Lập lá số',
        onAction: () => context.push(AppRoute.createChart),
      );
    }
    return _MessageCard(
      title: 'Chưa luận được vận cá nhân',
      message:
          view.error ??
          'Máy chủ chưa trả về vận hạn cho lá số đang chọn. Hãy thử lại.',
      action: 'Thử lại',
      onAction: () => controller.load(force: true),
      extra: const DailyChartChip(),
    );
  }
}

class _PersonalContent extends ConsumerWidget {
  const _PersonalContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fortune = ref.watch(
      dailyFortuneControllerProvider.select((s) => s.fortune),
    );
    if (fortune == null || fortune.personal == null) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        const Align(alignment: Alignment.centerLeft, child: DailyChartChip()),
        const SizedBox(height: 10),
        DailyFortuneHero(fortune: fortune),
        const SizedBox(height: 12),
        DailyAspectGrid(fortune: fortune),
        const SizedBox(height: 12),
        DailyPersonalDetails(fortune: fortune),
      ],
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => HeritageDarkPanel(
    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 40),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Color(0xFFF0CF82),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: HeritageText.serif(
              size: 12.5,
              weight: 600,
              color: const Color(0xFFFFF6E0),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
    this.extra,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(28, 26, 28, 30),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(size: 15, color: HeritageColors.crimson),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            weight: 400,
            color: HeritageColors.inkLabel,
            height: 1.5,
          ),
        ),
        if (extra != null) ...[const SizedBox(height: 10), extra!],
        const SizedBox(height: 14),
        HeritageCapsButton(label: action, onPressed: onAction),
      ],
    ),
  );
}
