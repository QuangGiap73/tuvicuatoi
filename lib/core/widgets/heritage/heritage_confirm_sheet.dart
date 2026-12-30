import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';
import '../../../features/unlock/presentation/widgets/unlock_balance_bar.dart';
import 'heritage_background.dart';
import 'heritage_caps_button.dart';
import 'heritage_frame.dart';
import 'heritage_sheet_frame.dart';

/// Sắc thái của bảng xác nhận: [info] cho thông báo/hỏi thường, [danger] cho
/// thao tác không hoàn tác được (xóa, đăng xuất...).
enum HeritageConfirmTone { info, danger }

/// Số dư Xu và giá của hành động, hiện thành thanh "Số dư → còn".
class HeritageCoinCost {
  const HeritageCoinCost({required this.balance, required this.cost});

  final int balance;
  final int cost;
}

/// Bảng xác nhận dùng chung theo BS-01/BS-04/BS-10, thay cho hộp thoại thông
/// báo cũ: ấn sen + tiêu đề + "Đóng", dòng nhãn chữ hoa với đường sen, khối nội
/// dung rồi hai nút (phụ bên trái, chính bên phải).
///
/// Chỉ dựng giao diện; việc mở bảng và trả kết quả do `showHeritageConfirm`.
class HeritageConfirmSheet extends StatelessWidget {
  const HeritageConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.eyebrow,
    this.tone = HeritageConfirmTone.info,
    this.warningTitle,
    this.bullets = const [],
    this.coin,
    this.cancelLabel = 'Để sau',
    this.confirmIcon,
    this.onConfirm,
    this.onCancel,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;

  /// Dòng nhãn chữ hoa dưới tiêu đề, vd. "KHO LÁ SỐ".
  final String? eyebrow;
  final HeritageConfirmTone tone;

  /// Tiêu đề nhỏ trong khối cảnh báo (chỉ với [HeritageConfirmTone.danger]).
  final String? warningTitle;
  final List<String> bullets;
  final HeritageCoinCost? coin;
  final String cancelLabel;
  final IconData? confirmIcon;

  /// Mặc định đóng bảng và trả `true` / `false`.
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final danger = tone == HeritageConfirmTone.danger;
    // Chữ to hoặc máy thấp: phần nội dung cuộn, hai nút luôn nằm trong màn.
    return HeritageSheetFrame(
      title: title,
      child: Flexible(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (eyebrow != null) ...[
              HeritageSectionTitle(eyebrow!),
              const SizedBox(height: 16),
            ],
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    danger ? _DangerBody(this) : _InfoBody(this),
                    if (coin case final coin?) ...[
                      const SizedBox(height: 12),
                      UnlockBalanceBar(
                        balance: coin.balance,
                        balanceAfter: coin.balance - coin.cost,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: HeritageCapsButton(
                    label: cancelLabel,
                    tone: HeritageTone.gold,
                    expand: true,
                    fontSize: 12,
                    onPressed:
                        onCancel ?? () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HeritageCapsButton(
                    label: confirmLabel,
                    expand: true,
                    fontSize: 12,
                    leading: confirmIcon,
                    onPressed:
                        onConfirm ?? () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _body(Color color) =>
    HeritageText.sans(size: 12.5, color: color, height: 1.55);

class _InfoBody extends StatelessWidget {
  const _InfoBody(this.sheet);

  final HeritageConfirmSheet sheet;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    fillWidth: true,
    shadow: false,
    padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
    child: Column(
      children: [
        Text(
          sheet.message,
          textAlign: TextAlign.center,
          style: _body(HeritageColors.inkLabel),
        ),
        for (final line in sheet.bullets)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              line,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11.5,
                color: HeritageColors.inkMuted,
                height: 1.45,
              ),
            ),
          ),
      ],
    ),
  );
}

class _DangerBody extends StatelessWidget {
  const _DangerBody(this.sheet);

  final HeritageConfirmSheet sheet;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.plaque,
    fillWidth: true,
    shadow: false,
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 18,
              color: HeritageColors.goldHighlight,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                sheet.warningTitle ?? 'Hành động không thể hoàn tác',
                style: HeritageText.sans(
                  size: 13,
                  weight: 700,
                  color: HeritageColors.goldHighlight,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(sheet.message, style: _body(HeritageColors.onCrimson)),
        for (final line in sheet.bullets)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(
                    Icons.circle,
                    size: 5,
                    color: HeritageColors.goldHighlight,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    line,
                    style: HeritageText.sans(
                      size: 11.5,
                      color: HeritageColors.onCrimson.withValues(alpha: .88),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
