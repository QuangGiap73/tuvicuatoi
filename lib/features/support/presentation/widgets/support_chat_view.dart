import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/customer_support_launcher.dart';
import '../controllers/support_chat_controller.dart';
import '../state/support_chat_state.dart';
import 'support_composer.dart';
import 'support_message_views.dart';
import 'support_team_card.dart';

/// Tab "Chat CSKH": thẻ đội hỗ trợ → các tin (cũ → mới) → ô nhập.
class SupportChatView extends ConsumerStatefulWidget {
  const SupportChatView({super.key});

  @override
  ConsumerState<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends ConsumerState<SupportChatView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _send(String text, String? attachmentPath) {
    final accepted = ref
        .read(supportChatControllerProvider.notifier)
        .send(text, attachmentPath: attachmentPath);
    if (accepted && _scroll.hasClients) {
      // Danh sách đảo chiều: offset 0 = tin mới nhất ở sát ô nhập.
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
    return accepted;
  }

  @override
  Widget build(BuildContext context) {
    final phase = ref.watch(
      supportChatControllerProvider.select((s) => s.phase),
    );
    final hasTicketOrMessages = ref.watch(
      supportChatControllerProvider.select(
        (s) => s.ticket != null || s.messages.isNotEmpty,
      ),
    );
    // Lần tải đầu hoặc tải lỗi khi chưa có gì để hiện: toàn màn hình.
    if (!hasTicketOrMessages && phase == SupportChatPhase.loading) {
      return const SupportChatLoading();
    }
    if (phase == SupportChatPhase.failed && !hasTicketOrMessages) {
      return const _LoadFailed();
    }
    return Column(
      children: [
        Expanded(child: _MessageList(controller: _scroll)),
        SupportComposer(onSend: _send),
      ],
    );
  }
}

/// Số mục tối đa còn dùng shrinkWrap (xem ghi chú ở [_MessageList]).
const _shrinkWrapMaxItems = 10;

class _MessageList extends ConsumerWidget {
  const _MessageList({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(
      supportChatControllerProvider.select((s) => s.messages),
    );
    final pending = ref.watch(
      supportChatControllerProvider.select((s) => s.pending),
    );
    final notifier = ref.read(supportChatControllerProvider.notifier);
    final launcher = ref.read(customerSupportLauncherProvider);
    final showWelcome = messages.isEmpty;
    // Đảo chiều: 0 = tin mới nhất; cuối cùng (trên cùng) là thẻ đội hỗ trợ.
    final count = pending.length + messages.length + (showWelcome ? 1 : 0) + 1;

    Widget item(int index) {
      if (index < pending.length) {
        final p = pending[pending.length - 1 - index];
        return SupportUserMessage(
          key: ValueKey('pending-${p.localId}'),
          body: p.body,
          time: DateTime.now(),
          localAttachmentPath: p.attachmentPath,
          pending: p,
          onRetry: () => notifier.retry(p.localId),
          onDiscard: () => notifier.discard(p.localId),
        );
      }
      index -= pending.length;
      if (index < messages.length) {
        final m = messages[messages.length - 1 - index];
        return m.fromCustomer
            ? SupportUserMessage(
                key: ValueKey(m.id),
                body: m.body,
                time: m.createdAt,
                attachmentUrl: m.attachmentUrl,
                onOpenAttachment: launcher.open,
              )
            : SupportStaffMessage(
                key: ValueKey(m.id),
                name: m.senderName.isEmpty ? 'CSKH Hoàng Gia' : m.senderName,
                body: m.body,
                time: m.createdAt,
                attachmentUrl: m.attachmentUrl,
                onOpenAttachment: launcher.open,
              );
      }
      index -= messages.length;
      if (showWelcome && index == 0) return const _Welcome();
      return const SupportTeamCard();
    }

    // Đảo chiều để tin mới nhất sát ô nhập. Khi cuộc trò chuyện còn ngắn thì
    // shrinkWrap + Align(top) để thẻ đội hỗ trợ nằm ở đầu trang như thiết kế
    // thay vì dồn xuống đáy. shrinkWrap dựng TẤT CẢ tin cùng lúc nên chỉ dùng
    // khi ít tin; dài hơn thì quay về danh sách dựng lười (đỡ RAM khi có nhiều
    // ảnh đính kèm) — lúc đó nội dung đã đầy màn hình nên không còn khoảng trống.
    return Align(
      alignment: Alignment.topCenter,
      child: ListView.separated(
        controller: controller,
        reverse: true,
        shrinkWrap: count <= _shrinkWrapMaxItems,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => item(index),
      ),
    );
  }
}

/// Tên gọi theo cách người Việt: từ cuối của họ tên ("Nguyễn Văn Tùng" → "Tùng").
String _givenName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.last;
}

/// Lời chào mở đầu (cục bộ, không phải tin của máy chủ).
class _Welcome extends ConsumerWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      authControllerProvider.select(
        (s) => _givenName(s.asData?.value?.user.fullName ?? ''),
      ),
    );
    return SupportStaffMessage(
      name: 'CSKH Hoàng Gia',
      body:
          '${name.isEmpty ? 'Xin chào' : 'Xin chào $name'}. Bạn cần hỗ trợ về '
          'đơn nạp Xu, gói VIP hay lá số? Hãy nhắn cho chúng tôi, kèm ảnh '
          'biên lai nếu có.',
    );
  }
}

/// Vòng chờ giữa màn hình (tải cuộc trò chuyện / kiểm tra phiên đăng nhập).
class SupportChatLoading extends StatelessWidget {
  const SupportChatLoading({
    this.message = 'Đang tải cuộc trò chuyện...',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          style: HeritageText.sans(
            size: 12,
            weight: 600,
            color: HeritageColors.inkMuted,
          ),
        ),
      ],
    ),
  );
}

class _LoadFailed extends ConsumerWidget {
  const _LoadFailed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(
      supportChatControllerProvider.select((s) => s.loadError),
    );
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error ?? 'Không tải được cuộc trò chuyện.',
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 12,
                color: HeritageColors.inkMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            HeritageCapsButton(
              label: 'Thử lại',
              onPressed: ref.read(supportChatControllerProvider.notifier).load,
            ),
          ],
        ),
      ),
    );
  }
}
