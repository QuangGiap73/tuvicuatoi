import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/assets/mystic_assets.dart';
import '../../../core/theme/mystic_typography.dart';
import '../../../core/widgets/mystic_notification_dialog.dart';
import '../../../core/widgets/mystic_scaffold.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'providers/chart_form_providers.dart';
import 'widgets/chart_birth_form_card.dart';

class HoroscopePage extends ConsumerWidget {
  const HoroscopePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final generation = ref.watch(chartGenerationControllerProvider);
    return MysticScaffold(
      constrainBody: false,
      background: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            MysticAssets.homeBackground,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth:
                (MediaQuery.sizeOf(context).width *
                        MediaQuery.devicePixelRatioOf(context))
                    .round()
                    .clamp(1, 854),
            filterQuality: FilterQuality.medium,
          ),
          const ColoredBox(color: Color(0x8A030A12)),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(14, 7, 14, 92),
        children: [
          Text(
            'Lập Lá Số Tử Vi',
            textAlign: TextAlign.center,
            style: MysticTypography.pageTitle(fontSize: 27),
          ),
          const SizedBox(height: 5),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'Điền thông tin sinh để mở ra lá số, khám phá 12 cung và bắt đầu hành trình luận giải của riêng bạn.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE1D8C8),
                fontSize: 11.5,
                height: 1.35,
                shadows: [Shadow(color: Colors.black, blurRadius: 3)],
              ),
            ),
          ),
          const SizedBox(height: 13),
          ChartBirthFormCard(
            isSubmitting: generation.isGenerating,
            onSubmit: () => _submit(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final formController = ref.read(chartFormControllerProvider.notifier);
    if (!formController.validate()) return;

    final success = await ref
        .read(chartGenerationControllerProvider.notifier)
        .generate(formController.toRequest());
    if (!context.mounted) return;
    if (success) {
      context.push(AppRoute.chartResult);
      return;
    }
    final generation = ref.read(chartGenerationControllerProvider);
    final failure = generation.failure;
    if (failure?.isInsufficientCoins == true) {
      await _showInsufficientCoins(context, ref);
      return;
    }
    final message = generation.errorMessage;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message ?? 'Không thể lập lá số.')));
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
