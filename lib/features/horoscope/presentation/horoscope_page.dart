import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_frame.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../../core/widgets/mystic_notification_dialog.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'providers/chart_form_providers.dart';
import 'quick_chart_actions.dart';
import 'widgets/chart_date_field.dart';
import 'widgets/chart_gender_picker.dart';
import 'widgets/chart_hour_field.dart';
import 'widgets/chart_name_field.dart';
import 'widgets/chart_subject_chips.dart';
import 'widgets/chart_submit_area.dart';
import 'widgets/chart_view_year_field.dart';

/// TV-01 Lập Lá Số Tử Vi Mới: điền thông tin đương số rồi an sao.
class HoroscopePage extends ConsumerWidget {
  const HoroscopePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeritageScaffold(
    title: 'Lập Lá Số Tử Vi Mới',
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.horoscope),
    trailing: HeritageCapsButton(
      label: 'Lá số đã lưu',
      tone: HeritageTone.gold,
      size: HeritageCapsSize.pill,
      fontSize: 10.5,
      horizontalPadding: 12,
      // Đang ở form lập lá số nên "+ Lập Lá Số Mới" chỉ cần đóng bảng.
      onPressed: () => openQuickChartSwitcher(context, ref, onCreate: () {}),
    ),
    body: HeritageScrollBody(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(32, 30, 32, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _CardHeader(),
            const SizedBox(height: 16),
            const _Section(ChartSubjectChips()),
            const SizedBox(height: 16),
            const _Section(ChartNameField()),
            const SizedBox(height: 14),
            const _Section(ChartGenderPicker()),
            const SizedBox(height: 14),
            const _Section(ChartDateField()),
            const SizedBox(height: 10),
            const _Section(ChartCalendarSwitch()),
            const SizedBox(height: 14),
            const _Section(ChartHourField()),
            const SizedBox(height: 14),
            const _Section(ChartViewYearField()),
            const SizedBox(height: 20),
            _Section(ChartSubmitArea(onSubmit: () => _submit(context, ref))),
          ],
        ),
      ),
    ),
  );

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    FocusScope.of(context).unfocus();
    final form = ref.read(chartFormControllerProvider.notifier);
    if (!form.validate()) return;

    final success = await ref
        .read(chartGenerationControllerProvider.notifier)
        .generate(form.toRequest());
    if (!context.mounted) return;
    if (success) {
      context.push(AppRoute.chartResult);
      return;
    }
    final generation = ref.read(chartGenerationControllerProvider);
    if (generation.failure?.isInsufficientCoins == true) {
      await _showInsufficientCoins(context, ref);
      return;
    }
    showHeritageSnack(
      context,
      generation.errorMessage ?? 'Không thể lập lá số.',
    );
  }

  Future<void> _showInsufficientCoins(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final failure = ref.read(chartGenerationControllerProvider).failure;
    if (failure == null || !failure.isInsufficientCoins) return;
    final accountBalance = ref
        .read(authControllerProvider)
        .asData
        ?.value
        ?.user
        .coinBalance;
    final balance = failure.coinBalance ?? accountBalance;
    final required = failure.requiredCoins;
    final shouldTopUp = await MysticNotificationDialog.show<bool>(
      context,
      dialog: MysticNotificationDialog(
        header: 'KHÔNG ĐỦ XU',
        title: 'Bạn cần thêm Xu để lập lá số',
        description: failure.message,
        leading: const Icon(
          Icons.account_balance_wallet_outlined,
          color: Color(0xFFA13A2C),
          size: 38,
        ),
        priceLabel: required == null ? null : 'Chi phí lập lá số',
        priceText: required == null ? null : '$required Xu',
        priceNote: balance == null ? null : 'Số dư hiện tại: $balance Xu',
        cancelLabel: 'ĐỂ SAU',
        confirmLabel: 'NẠP XU',
        onCancel: () => Navigator.of(context, rootNavigator: true).pop(false),
        onConfirm: () => Navigator.of(context, rootNavigator: true).pop(true),
      ),
    );
    if (shouldTopUp == true && context.mounted) {
      context.push(AppRoute.coinPackages);
    }
  }
}

/// Mỗi ô của form có lớp vẽ riêng: gõ phím, focus, gợn sóng hay đổi lựa chọn ở
/// một ô chỉ vẽ lại ô đó, không kéo theo khung thẻ lớn (bóng mờ) và các ô khác.
class _Section extends StatelessWidget {
  const _Section(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: child);
}

class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        'KHAI LẬP THIÊN BÀN',
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 9.5,
          weight: 700,
          color: HeritageColors.bronze,
          letterSpacing: 1.9,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Điền Thông Tin Đương Số',
        textAlign: TextAlign.center,
        style: HeritageText.serif(
          size: 15,
          weight: 700,
          color: HeritageColors.crimson,
        ),
      ),
    ],
  );
}
