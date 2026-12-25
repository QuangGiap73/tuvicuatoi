import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'controllers/support_chat_controller.dart';
import 'widgets/support_chat_view.dart';
import 'widgets/support_faq_view.dart';
import 'widgets/support_login_invite.dart';
import 'widgets/support_tabs.dart';

/// SH-12 Hỗ Trợ CSKH & FAQ.
///
/// Trang chỉ giữ tab đang chọn. Cuộc trò chuyện chỉ được tạo/tải khi đã đăng
/// nhập và đang ở tab Chat (provider autoDispose, không ai đọc thì không tải).
/// Tin mới của đội hỗ trợ được làm mới định kỳ [pollInterval] nhưng CHỈ khi
/// màn hình đang hiện: đang ở tab Chat, app ở nền trước.
class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({
    super.key,
    this.pollInterval = const Duration(seconds: 12),
  });

  final Duration pollInterval;

  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<SupportPage>
    with WidgetsBindingObserver {
  SupportTab _tab = SupportTab.chat;
  bool _foreground = true;
  Timer? _timer;
  late final AiChatLauncherSuppression _launcher;
  bool _launcherHeld = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _launcher = ref.read(aiChatLauncherSuppressionProvider.notifier);
    // Không đổi provider khác ngay trong lúc dựng cây widget.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActivity();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground && _chatActive) {
      unawaited(ref.read(supportChatControllerProvider.notifier).poll());
    }
    _syncActivity();
  }

  bool get _signedIn => ref.read(authControllerProvider).asData?.value != null;

  bool get _chatActive => _tab == SupportTab.chat && _signedIn;

  /// Bật/tắt vòng làm mới và nút AI nổi theo việc tab Chat có đang hiện không.
  void _syncActivity() {
    final polling = _chatActive && _foreground;
    if (polling && _timer == null) {
      _timer = Timer.periodic(widget.pollInterval, (_) {
        if (mounted) {
          unawaited(ref.read(supportChatControllerProvider.notifier).poll());
        }
      });
    } else if (!polling) {
      _timer?.cancel();
      _timer = null;
    }
    // Nút AI nổi nằm đúng chỗ nút "Gửi": ẩn nó khi đang ở khung chat.
    final hide = _chatActive;
    if (hide != _launcherHeld) {
      _launcherHeld = hide;
      hide ? _launcher.acquire() : _launcher.release();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_launcherHeld) {
      _launcherHeld = false;
      // Provider không được đổi ngay trong dispose; hoãn một nhịp. Nếu cả
      // ProviderScope đã bị hủy (thoát app) thì không còn gì để trả lại.
      Future.microtask(() {
        try {
          _launcher.release();
        } catch (_) {}
      });
    }
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoute.home);

  void _setTab(SupportTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    _syncActivity();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(
      authControllerProvider.select(
        (s) => (loading: s.isLoading, signedIn: s.asData?.value != null),
      ),
    );
    // Đăng nhập/đăng xuất giữa chừng: cập nhật lại vòng làm mới và nút AI.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActivity();
    });
    return HeritageScaffold(
      title: 'Hỗ Trợ CSKH & FAQ',
      showPetals: false,
      onBack: _back,
      body: Column(
        children: [
          SupportTabs(current: _tab, onChanged: _setTab),
          Expanded(
            child: switch (_tab) {
              SupportTab.faq => const SupportFaqView(),
              SupportTab.chat when auth.loading => const SupportChatLoading(
                message: 'Đang kiểm tra phiên đăng nhập...',
              ),
              SupportTab.chat when !auth.signedIn => SupportLoginInvite(
                onLogin: () => context.go(_redirect(AppRoute.login)),
                onRegister: () => context.go(_redirect(AppRoute.register)),
              ),
              SupportTab.chat => const SupportChatView(),
            },
          ),
        ],
      ),
    );
  }

  String _redirect(String path) => Uri(
    path: path,
    queryParameters: const {'redirect': AppRoute.customerSupport},
  ).toString();
}
