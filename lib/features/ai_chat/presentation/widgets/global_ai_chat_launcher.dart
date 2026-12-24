import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/ai_chat_launcher_preference_controller.dart';
import '../state/ai_chat_route_activity.dart';
import '../state/ai_chat_launcher_suppression.dart';

class GlobalAiChatLauncher extends ConsumerStatefulWidget {
  const GlobalAiChatLauncher({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<GlobalAiChatLauncher> createState() =>
      _GlobalAiChatLauncherState();
}

class _GlobalAiChatLauncherState extends ConsumerState<GlobalAiChatLauncher>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _launcherSize = _ChatAiPill.size;
  static const _edgeMargin = 7.0;

  late final AnimationController _pulseController;
  bool _reduceMotion = false;
  bool _authenticated = false;
  bool _launcherVisible = true;
  Offset? _position;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    ref.listenManual(
      authControllerProvider.select((state) => state.asData?.value != null),
      (_, authenticated) {
        _authenticated = authenticated;
        if (authenticated && !_reduceMotion) {
          _startPulse();
        } else {
          _pulseController.stop();
        }
      },
      fireImmediately: true,
    );
    ref.listenManual(
      aiChatLauncherPreferenceProvider.select(
        (state) => state.asData?.value ?? true,
      ),
      (_, visible) {
        _launcherVisible = visible;
        if (!visible) {
          _pulseController
            ..stop()
            ..value = 0;
        } else if (_authenticated && !_reduceMotion) {
          _startPulse();
        }
      },
      fireImmediately: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion == reduceMotion) {
      if (_authenticated &&
          _launcherVisible &&
          !_reduceMotion &&
          !_pulseController.isAnimating) {
        _startPulse();
      }
      return;
    }
    _reduceMotion = reduceMotion;
    if (_reduceMotion) {
      _pulseController
        ..stop()
        ..value = 0;
    } else if (_authenticated && _launcherVisible) {
      _startPulse();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_reduceMotion) return;
    if (state == AppLifecycleState.resumed &&
        _authenticated &&
        _launcherVisible) {
      _startPulse();
    } else {
      _pulseController.stop();
    }
  }

  void _startPulse() {
    if (_reduceMotion ||
        !_authenticated ||
        !_launcherVisible ||
        _pulseController.isAnimating) {
      return;
    }
    // Một nhịp nhấp nháy là đủ gây chú ý; chạy lặp mãi sẽ tốn GPU ở mọi màn.
    _pulseController.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted) _pulseController.value = 0;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(
      authControllerProvider.select((state) => state.asData?.value != null),
    );
    final launcherVisible = ref.watch(
      aiChatLauncherPreferenceProvider.select(
        (state) => state.asData?.value ?? true,
      ),
    );
    final suppressed = ref.watch(
      aiChatLauncherSuppressionProvider.select((count) => count > 0),
    );
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final router = ref.watch(appRouterProvider);

    return ListenableBuilder(
      listenable: router.routeInformationProvider,
      builder: (context, _) {
        final currentPath = router.routeInformationProvider.value.uri.path;
        final hideOnAiChat = currentPath == AppRoute.chat;
        final routeActivity = ref.read(aiChatRouteActivityProvider);
        if (routeActivity != hideOnAiChat) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref
                .read(aiChatRouteActivityProvider.notifier)
                .setActive(hideOnAiChat);
          });
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final minX = _edgeMargin;
            final maxX = math.max(
              minX,
              constraints.maxWidth - _launcherSize.width - _edgeMargin,
            );
            final minY = media.padding.top + _edgeMargin;
            final maxY = math.max(
              minY,
              constraints.maxHeight -
                  _launcherSize.height -
                  media.padding.bottom -
                  84,
            );
            final defaultPosition = Offset(maxX, maxY);
            final rawPosition = _position ?? defaultPosition;
            final position = Offset(
              rawPosition.dx.clamp(minX, maxX),
              rawPosition.dy.clamp(minY, maxY),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                widget.child,
                if (launcherVisible &&
                    isAuthenticated &&
                    !keyboardOpen &&
                    !suppressed &&
                    !hideOnAiChat)
                  Positioned(
                    left: position.dx,
                    top: position.dy,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onPanUpdate: (details) {
                        final current = _position ?? position;
                        setState(() {
                          _position = Offset(
                            (current.dx + details.delta.dx).clamp(minX, maxX),
                            (current.dy + details.delta.dy).clamp(minY, maxY),
                          );
                        });
                      },
                      onDoubleTap: () =>
                          setState(() => _position = defaultPosition),
                      child: RepaintBoundary(
                        child: Semantics(
                          button: true,
                          label:
                              'Mở Cố Vấn AI. Có thể kéo để di chuyển, chạm hai lần để về chỗ cũ.',
                          child: _ChatAiPill(
                            pulse: _pulseController,
                            onTap: () => _openChat(isAuthenticated),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  void _openChat(bool isAuthenticated) {
    if (!isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để trò chuyện cùng Tử Vi AI.'),
        ),
      );
      ref.read(appRouterProvider).go(AppRoute.login);
      return;
    }
    ref.read(appRouterProvider).push(AppRoute.chat);
  }
}

/// Nút chat AI nổi: ấn sen đỏ son viền vàng, huy hiệu ✦ và bảng nhãn "Cố Vấn AI"
/// (cùng nhận diện với màn Cố Vấn AI). Phần tĩnh (ấn, bóng, bảng nhãn) vẽ một
/// lần; chỉ huy hiệu ✦ nằm trong vùng vẽ riêng và nhấp nháy đúng một nhịp.
class _ChatAiPill extends StatelessWidget {
  const _ChatAiPill({required this.pulse, required this.onTap});

  final Animation<double> pulse;
  final VoidCallback onTap;

  static const size = Size(92, 80);

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          const Positioned(top: 0, child: _LotusSeal()),
          Positioned(
            right: 16,
            top: -2,
            child: RepaintBoundary(child: _Sparkle(pulse: pulse)),
          ),
          const Positioned(bottom: 0, child: _NamePlaque()),
        ],
      ),
    ),
  );
}

class _LotusSeal extends StatelessWidget {
  const _LotusSeal();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Color(0x4D3A0B07),
          blurRadius: 12,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3D27A), Color(0xFFB8862B)],
        ),
      ),
      child: const HeritageSeal(
        icon: HeritageIcons.lotusSmall,
        size: 48,
        iconSize: 26,
      ),
    ),
  );
}

class _NamePlaque extends StatelessWidget {
  const _NamePlaque();

  @override
  Widget build(BuildContext context) => const HeritageCapsButton(
    label: 'Cố Vấn AI',
    size: HeritageCapsSize.pill,
    tone: HeritageTone.gold,
    fontSize: 10,
    horizontalPadding: 12,
    decorative: true,
    onPressed: null,
  );
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.pulse});

  final Animation<double> pulse;

  static const _diameter = 20.0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: pulse,
    builder: (context, child) => Transform.scale(
      scale: 1 + .25 * math.sin(math.pi * pulse.value),
      child: child,
    ),
    child: Container(
      width: _diameter,
      height: _diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF1C2), Color(0xFFD9A93E)],
        ),
        border: Border.all(color: const Color(0xFF8F2118)),
      ),
      child: const Icon(
        Icons.auto_awesome,
        size: _diameter * .6,
        color: Color(0xFF7D1E16),
      ),
    ),
  );
}
