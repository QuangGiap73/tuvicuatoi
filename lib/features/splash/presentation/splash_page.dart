import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../onboarding/presentation/controllers/onboarding_seen_controller.dart';
import 'controllers/startup_steps.dart';
import 'widgets/splash_parts.dart';

/// AU-01 · Màn khởi động (thiết kế v15).
///
/// Là điểm đến ban đầu của router trong lúc app khôi phục phiên đăng nhập và
/// đọc cờ onboarding. Khi cả hai xong, router tự chuyển sang màn phù hợp, nên
/// splash không bao giờ giữ người dùng lâu hơn mức cần thiết. Nếu khởi động
/// chậm (mạng yếu), hai lối tắt "Khởi Hành Bản Mệnh" / "Đăng nhập ngay" hiện
/// ra để người dùng không phải chờ.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({
    this.slowAfter = const Duration(milliseconds: 2500),
    super.key,
  });

  /// Sau khoảng này mà chưa khởi động xong thì hiện các lối tắt.
  final Duration slowAfter;

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  // State cục bộ của giao diện: đà tiến độ và việc có hiện lối tắt hay không.
  late final AnimationController _creep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..forward();
  final _shortcutsVisible = ValueNotifier<bool>(false);
  late final Timer _slowTimer;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(widget.slowAfter, () => _shortcutsVisible.value = true);
  }

  @override
  void dispose() {
    _slowTimer.cancel();
    _shortcutsVisible.dispose();
    _creep.dispose();
    super.dispose();
  }

  void _start() {
    // Đã xem onboarding rồi thì khỏi xem lại.
    final seen = ref.read(onboardingSeenProvider).asData?.value ?? false;
    context.go(seen ? AppRoute.welcome : AppRoute.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final steps = ref.watch(startupStepsProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: splashBase,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const SplashBackground(),
            SafeArea(
              child: CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(44, 28, 44, 20),
                      child: Column(
                        children: [
                          const SplashHeader(),
                          const Spacer(flex: 3),
                          const _Identity(),
                          const Spacer(flex: 4),
                          SplashProgress(creep: _creep, floor: steps.floor),
                          const SizedBox(height: 14),
                          _Shortcuts(
                            visible: _shortcutsVisible,
                            onStart: _start,
                            onLogin: () => context.go(AppRoute.login),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ấn triện, tên ứng dụng và lời giới thiệu: phần tĩnh ở giữa màn hình.
class _Identity extends StatelessWidget {
  const _Identity();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SplashSeal(),
      const SizedBox(height: 10),
      Text(
        'Tử Vi & Tuệ Chỉ',
        textAlign: TextAlign.center,
        style: HeritageText.serif(
          size: 27,
          color: const Color(0xFFFFF9EC),
          letterSpacing: .68,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'TỬ VI · TUỆ CHỈ · KINH DỊCH · PHONG THỦY · GIẤC MƠ',
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 11,
          weight: 600,
          color: splashPaleGold,
          letterSpacing: 1.54,
          height: 1.45,
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Gìn giữ cổ học Đông phương trên chất liệu Giấy Dó — soi tỏ bản mệnh theo từng nhịp ngày an yên.',
        textAlign: TextAlign.center,
        style: HeritageText.sans(
          size: 12,
          color: const Color(0xD1F7F1E5),
          height: 1.6,
        ),
      ),
    ],
  );
}

/// Nút "Khởi Hành Bản Mệnh" và "Đăng nhập ngay". Luôn chiếm chỗ để bố cục
/// không nhảy khi hiện ra; chỉ nhận chạm và đọc được khi đã hiện.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.visible,
    required this.onStart,
    required this.onLogin,
  });

  final ValueListenable<bool> visible;
  final VoidCallback onStart;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: visible,
    builder: (context, shown, child) => IgnorePointer(
      ignoring: !shown,
      child: ExcludeSemantics(
        excluding: !shown,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          opacity: shown ? 1 : 0,
          child: child,
        ),
      ),
    ),
    child: Column(
      children: [
        HeritageCapsButton(
          label: 'Khởi Hành Bản Mệnh',
          trailing: Icons.chevron_right_rounded,
          expand: true,
          fontSize: 12.5,
          letterSpacing: .31,
          onPressed: onStart,
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Đã có tài khoản? ',
              style: HeritageText.sans(
                size: 11.5,
                weight: 500,
                color: const Color(0xC7F7F1E5),
                letterSpacing: .29,
              ),
            ),
            InkWell(
              onTap: onLogin,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Đăng nhập ngay',
                  style:
                      HeritageText.sans(
                        size: 11.5,
                        weight: 600,
                        color: splashPaleGold,
                        letterSpacing: .29,
                      ).copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: splashPaleGold,
                      ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
