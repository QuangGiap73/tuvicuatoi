import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/ai_chat_message.dart';
import '../domain/ai_chat_suggestions.dart';
import 'chat_auto_scroll.dart';
import 'chat_chart_actions.dart';
import 'controllers/ai_chat_controller.dart';
import 'providers/ai_chat_providers.dart';
import 'state/ai_chat_state.dart';
import 'widgets/chat_chart_header.dart' show ChatHideOnKeyboard;
import 'widgets/chat_composer.dart';
import 'widgets/chat_conversation.dart';
import 'widgets/chat_history_sheet.dart';
import 'widgets/chat_quota_line.dart';
import 'widgets/chat_sheets.dart';
import 'widgets/chat_states.dart';
import 'widgets/chat_suggestion_strip.dart';

/// TV-05 "Hỏi Đáp Tử Vi AI". Trang chỉ giữ ô nhập, cuộn và các hộp thoại;
/// mỗi phần giao diện tự theo dõi đúng phần state của nó (xem `widgets/`).
class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({this.initialPrompt, this.openHistory = false, super.key});

  final String? initialPrompt;
  final bool openHistory;

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  late final TextEditingController _text;
  final _scroll = ScrollController();
  late final ChatAutoScroll _autoScroll = ChatAutoScroll(_scroll);

  /// `history=true` mở sẵn bảng lịch sử, nhưng chỉ khi đã đăng nhập: khởi động
  /// nguội thì phiên còn đang tải nên phải chờ tới khi vào được chat.
  late bool _openHistoryPending = widget.openHistory;

  /// Vừa vào được chat: nếu đã có sẵn tin (lá số nạp từ trước) thì xuống tin
  /// mới nhất. Chờ tới khi vào được chat vì lúc đang kiểm tra phiên chưa có
  /// danh sách để cuộn.
  bool _initialJumpPending = true;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.initialPrompt ?? '');
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoute.home);

  Future<void> _send(String raw, {String? palace}) async {
    final text = raw.trim();
    if (text.isEmpty || !ref.read(aiChatCanSendProvider)) return;
    final user = ref.read(authControllerProvider).asData?.value?.user;
    final cost = ref.read(aiQuestionCostProvider);
    final needsPaidConfirmation =
        user != null &&
        !ref.read(aiQuotaProvider).hasFreeQuestion &&
        user.coinBalance >= cost;
    if (needsPaidConfirmation) {
      final confirmed = await showChatConfirmSheet(
        context,
        title: 'Hỏi Tử Vi AI',
        message:
            'Bạn đã hết lượt hỏi miễn phí hôm nay. Câu hỏi này sẽ dùng $cost '
            'Xu.',
        confirmLabel: 'Gửi câu hỏi',
        coin: ChatCoinCost(balance: user.coinBalance, cost: cost),
      );
      if (!confirmed || !mounted) return;
    }
    ref.read(aiChatControllerProvider.notifier).send(text, palace: palace);
    _text.clear();
    _autoScroll.animateToBottom();
  }

  Future<void> _onInsufficientCoins(String message) async {
    final action = await showChatInsufficientCoinsSheet(
      context,
      message: message,
    );
    if (!mounted) return;
    if (action == 'topup') {
      context.push(AppRoute.coinPackages);
    } else if (action == 'premium') {
      context.push('${AppRoute.coinPackages}?tab=membership');
    }
  }

  void _listenToChat() {
    // Tin mới: câu hỏi của mình thì xuống cuối, câu trả lời thì hé phần đầu.
    ref.listen(
      aiChatControllerProvider.select(
        (state) => (
          count:
              state.messages.length + (state.streamingMessage == null ? 0 : 1),
          lastRole:
              state.streamingMessage?.role ??
              (state.messages.isEmpty ? null : state.messages.last.role),
        ),
      ),
      (previous, next) {
        final grew = next.count - (previous?.count ?? 0);
        // Nạp cả lịch sử một lượt (grew lớn) đã có `jumpToBottom` riêng.
        if (grew <= 0 || grew > 2) return;
        if (next.lastRole == AiChatRole.user) {
          _autoScroll.animateToBottom();
        } else {
          _autoScroll.revealAnswerStart();
        }
      },
    );
    // Vừa tải xong lá số/lịch sử: đưa xuống tin mới nhất.
    ref.listen(aiChatControllerProvider.select((s) => s.phase), (
      previous,
      next,
    ) {
      final loading =
          previous == AiChatPhase.loadingChart ||
          previous == AiChatPhase.loadingHistory;
      if (loading && next == AiChatPhase.ready) _autoScroll.jumpToBottom();
    });
    ref.listen(aiChatControllerProvider.select((s) => s.errorMessage), (
      previous,
      next,
    ) {
      if (next == null || next == previous) return;
      if (ref.read(aiChatControllerProvider).failure?.isInsufficientCoins ==
          true) {
        return;
      }
      showHeritageSnack(context, next);
    });
    ref.listen(aiChatControllerProvider.select((s) => s.failure), (
      previous,
      next,
    ) {
      if (next == null || identical(next, previous)) return;
      if (next.isInsufficientCoins) _onInsufficientCoins(next.message);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(
      authControllerProvider.select(
        (state) =>
            (loading: state.isLoading, signedIn: state.asData?.value != null),
      ),
    );
    if (auth.loading || !auth.signedIn) return _gate(loading: auth.loading);

    _listenToChat();
    if (_initialJumpPending) {
      _initialJumpPending = false;
      _autoScroll.jumpToBottom();
    }
    if (_openHistoryPending) {
      _openHistoryPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showAiChatHistorySheet(context);
      });
    }
    return HeritageScaffold(
      title: 'Hỏi Đáp Tử Vi AI',
      showPetals: false,
      onBack: _back,
      trailingReserve: 104,
      trailing: HeritageCapsButton(
        label: 'Đổi lá số',
        tone: HeritageTone.gold,
        size: HeritageCapsSize.pill,
        fontSize: 11,
        horizontalPadding: 14,
        onPressed: () => pickChatChart(context, ref),
      ),
      body: Column(
        children: [
          Expanded(
            child: ChatConversation(
              scrollController: _scroll,
              onSoiCung: (message) => soiCungFromMessage(context, ref, message),
              onPickChart: () => pickChatChart(context, ref),
            ),
          ),
          const ChatQuotaLine(),
          ChatHideOnKeyboard(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ChatSuggestionStrip(
                onPick: (AiChatSuggestion s) =>
                    _send(s.question, palace: s.palace),
              ),
            ),
          ),
          ChatComposer(controller: _text, onSend: () => _send(_text.text)),
        ],
      ),
    );
  }

  /// Chưa vào được chat: đang kiểm tra phiên hoặc chưa đăng nhập.
  Widget _gate({required bool loading}) {
    String redirect(String path) => Uri(
      path: path,
      queryParameters: const {'redirect': AppRoute.chat},
    ).toString();
    return HeritageScaffold(
      title: 'Hỏi Đáp Tử Vi AI',
      showPetals: false,
      onBack: _back,
      body: loading
          ? const ChatLoadingState(message: 'Đang kiểm tra phiên đăng nhập...')
          : ChatLoginRequired(
              onLogin: () => context.go(redirect(AppRoute.login)),
              onRegister: () => context.go(redirect(AppRoute.register)),
            ),
    );
  }
}
