import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import '../domain/unlock_request.dart';
import 'controllers/voucher_controller.dart';
import 'widgets/unlock_balance_bar.dart';
import 'widgets/unlock_price_card.dart';

/// BS-04 "Xác Nhận Mở Khóa Bằng Xu". Trả [UnlockConfirmation] khi người dùng
/// bấm xác nhận, `null` nếu đóng bảng hoặc chuyển sang nạp Xu/VIP.
Future<UnlockConfirmation?> showUnlockConfirmSheet(
  BuildContext context, {
  required UnlockRequest request,
}) {
  final container = ProviderScope.containerOf(context);
  // Nút AI nổi nằm trên mọi route nên sẽ che các nút ở đáy bảng.
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  // Dựng widget một lần: `builder` của route bị gọi lại mỗi khi bàn phím hay
  // hoạt ảnh làm route dựng lại, và widget mới mỗi lần sẽ kéo theo cả cây.
  final sheet = _UnlockConfirmSheet(request: request);
  return showModalBottomSheet<_Outcome>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .92,
    ),
    builder: (_) => sheet,
  ).then((outcome) {
    container.read(aiChatLauncherSuppressionProvider.notifier).release();
    if (outcome == null) return null;
    // Điều hướng sau khi bảng đã đóng hẳn.
    if (outcome.route != null && context.mounted) {
      context.push(outcome.route!);
      return null;
    }
    return outcome.confirmation;
  });
}

/// Kết quả đóng bảng: xác nhận mở, hoặc đi sang một trang khác (nạp Xu/VIP).
class _Outcome {
  _Outcome.confirm(String? code)
    : confirmation = UnlockConfirmation(voucherCode: code),
      route = null;
  const _Outcome.go(this.route) : confirmation = null;

  final UnlockConfirmation? confirmation;
  final String? route;
}

/// Phần tĩnh của bảng (tiêu đề, thẻ giá) dựng một lần. Chỉ `_Actions` theo dõi
/// mã ưu đãi, và chỉ `_KeyboardInset` theo dõi bàn phím, nên gõ mã hay bàn
/// phím trượt lên không dựng lại cả bảng.
class _UnlockConfirmSheet extends StatelessWidget {
  const _UnlockConfirmSheet({required this.request});

  final UnlockRequest request;

  @override
  Widget build(BuildContext context) => _KeyboardInset(
    child: HeritageSheetFrame(
      title: 'Xác Nhận Mở Khóa Bằng Xu',
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: HeritageSectionTitle('ÁP DỤNG ƯU ĐÃI TÚI GẤM'),
              ),
              const SizedBox(height: 10),
              Text(
                request.note == null
                    ? request.title
                    : '${request.title} · ${request.note}',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 12,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                ),
              ),
              const SizedBox(height: 12),
              UnlockPriceCard(request: request),
              const SizedBox(height: 12),
              _Actions(request: request),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Chừa chỗ cho bàn phím. [child] được dựng sẵn từ ngoài nên khi bàn phím
/// trượt (đổi mỗi khung hình) chỉ phải đo lại bố cục, không dựng lại widget.
class _KeyboardInset extends StatelessWidget {
  const _KeyboardInset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: child,
  );
}

/// Thanh số dư và hai nút: phụ thuộc số Xu phải trả sau ưu đãi.
class _Actions extends ConsumerWidget {
  const _Actions({required this.request});

  final UnlockRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voucher = ref.watch(unlockVoucherProvider);
    final payable = unlockPayable(request, voucher);
    final after = request.balanceAfter(payable);
    final enough = after >= 0;
    final busy = voucher.status == VoucherStatus.checking;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnlockBalanceBar(balance: request.balance, balanceAfter: after),
        const SizedBox(height: 16),
        // Gợn sóng khi chạm chỉ vẽ lại đúng nút, không phải cả bảng.
        RepaintBoundary(
          child: HeritageCapsButton(
            label: enough ? 'Xác nhận mở ($payable Xu)' : 'Nạp thêm Xu để mở',
            expand: true,
            leading: enough
                ? Icons.lock_open_rounded
                : Icons.add_circle_outline_rounded,
            onPressed: busy
                ? null
                : () => Navigator.of(context).pop(
                    enough
                        ? _Outcome.confirm(
                            voucher.status == VoucherStatus.applied
                                ? voucher.quote!.code
                                : null,
                          )
                        : const _Outcome.go(AppRoute.coinPackages),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        RepaintBoundary(
          child: HeritageCapsButton(
            label: 'Hoặc Nâng VIP Mở Không Giới Hạn',
            expand: true,
            tone: HeritageTone.gold,
            leading: Icons.workspace_premium_outlined,
            onPressed: () => Navigator.of(
              context,
            ).pop(const _Outcome.go(AppRoute.coinPackages)),
          ),
        ),
      ],
    );
  }
}
