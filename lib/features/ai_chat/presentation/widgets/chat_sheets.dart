import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../unlock/presentation/widgets/unlock_balance_bar.dart';
import '../state/ai_chat_launcher_suppression.dart';

/// Số dư/giá của một câu hỏi tốn Xu, hiện thành thanh "Số dư → còn".
class ChatCoinCost {
  const ChatCoinCost({required this.balance, required this.cost});

  final int balance;
  final int cost;
}

/// Bảng xác nhận (heritage) thay cho hộp thoại cũ: hỏi AI tốn Xu, xóa lịch sử.
/// Trả `true` khi bấm nút xác nhận, `false`/`null` khi đóng hay "Để sau".
Future<bool> showChatConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Để sau',
  ChatCoinCost? coin,
}) async {
  final result = await _showChatSheet<bool>(
    context,
    _ConfirmSheet(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      coin: coin,
    ),
  );
  return result ?? false;
}

/// Hết Xu khi hỏi AI. Trả `'topup'` (nạp Xu), `'premium'` (gói hội viên) hay
/// `null` (để sau).
Future<String?> showChatInsufficientCoinsSheet(
  BuildContext context, {
  required String message,
}) => _showChatSheet<String>(context, _InsufficientSheet(message: message));

Future<T?> _showChatSheet<T>(BuildContext context, Widget sheet) {
  final container = ProviderScope.containerOf(context);
  // Nút AI nổi nằm trên mọi route nên sẽ che các nút ở đáy bảng.
  container.read(aiChatLauncherSuppressionProvider.notifier).acquire();
  // `sheet` đã dựng sẵn một lần: `builder` bị gọi lại mỗi khung hoạt ảnh.
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => sheet,
  ).whenComplete(
    () => container.read(aiChatLauncherSuppressionProvider.notifier).release(),
  );
}

TextStyle get _messageStyle =>
    HeritageText.sans(size: 12.5, color: HeritageColors.inkLabel, height: 1.5);

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.coin,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final ChatCoinCost? coin;

  @override
  Widget build(BuildContext context) => HeritageSheetFrame(
    title: title,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message, style: _messageStyle),
        if (coin case final coin?) ...[
          const SizedBox(height: 12),
          UnlockBalanceBar(
            balance: coin.balance,
            balanceAfter: coin.balance - coin.cost,
          ),
        ],
        const SizedBox(height: 16),
        HeritageCapsButton(
          label: confirmLabel,
          expand: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 10),
        HeritageCapsButton(
          label: cancelLabel,
          tone: HeritageTone.gold,
          expand: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    ),
  );
}

class _InsufficientSheet extends StatelessWidget {
  const _InsufficientSheet({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => HeritageSheetFrame(
    title: 'Không đủ Xu',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message.trim().isEmpty
              ? 'Số dư Xu không đủ để gửi câu hỏi này.'
              : message,
          style: _messageStyle,
        ),
        const SizedBox(height: 16),
        HeritageCapsButton(
          label: 'Nạp Xu',
          expand: true,
          onPressed: () => Navigator.of(context).pop('topup'),
        ),
        const SizedBox(height: 10),
        HeritageCapsButton(
          label: 'Xem gói hội viên',
          tone: HeritageTone.gold,
          expand: true,
          onPressed: () => Navigator.of(context).pop('premium'),
        ),
      ],
    ),
  );
}
