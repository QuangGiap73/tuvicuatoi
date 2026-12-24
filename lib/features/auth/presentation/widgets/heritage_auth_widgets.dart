import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../controllers/auth_controller.dart';

/// Ấn triện "印" đỏ son viền vàng ở đầu thẻ đăng nhập.
class AuthSeal extends StatelessWidget {
  const AuthSeal({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HeritageColors.goldLine),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B2219), Color(0xFF4B100B)],
        ),
        boxShadow: const [
          BoxShadow(
            color: HeritageColors.controlShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        '印',
        style: HeritageText.serif(
          size: 22,
          color: const Color(0xFFF2D58A),
        ).copyWith(fontFamilyFallback: const ['Signs']),
      ),
    ),
  );
}

/// Dải thông báo lỗi dưới form (lỗi từ máy chủ hoặc mạng).
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0x1AB3261E),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0x66B3261E)),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: HeritageText.sans(
        size: 11.5,
        weight: 600,
        color: const Color(0xFF8E1B14),
        height: 1.35,
      ),
    ),
  );
}

/// Nút "Tiếp tục với Apple" (obsidian). Chỉ hiện trên iOS, nơi đã có luồng
/// đăng nhập Apple gốc; nền tảng khác trả về khoảng trống.
class HeritageAppleButton extends ConsumerWidget {
  const HeritageAppleButton({this.compact = false, super.key});

  /// Nhãn ngắn "Apple" khi nút chỉ rộng nửa hàng.
  final bool compact;

  /// Apple chỉ khả dụng trên iOS (xem `AppleAuthButton`).
  static bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isAvailable) return const SizedBox.shrink();
    final loading = ref.watch(
      authControllerProvider.select((state) => state.isLoading),
    );
    return HeritageCapsButton(
      label: compact ? 'Apple' : 'Tiếp tục với Apple',
      tone: HeritageTone.obsidian,
      expand: true,
      fontSize: 13,
      leadingWidget: SvgPicture.asset(
        'assets/images/heritage/icons/apple.svg',
        width: 15,
        height: 15,
      ),
      onPressed: loading
          ? null
          : () => ref.read(authControllerProvider.notifier).loginWithApple(),
    );
  }
}

/// Nút "Tiếp tục với Google" (vàng). Giữ chữ G nhiều màu trên nền trắng tròn
/// để đúng quy định thương hiệu của Google.
class HeritageGoogleButton extends ConsumerWidget {
  const HeritageGoogleButton({this.compact = false, super.key});

  /// Nhãn ngắn "Google" khi nút chỉ rộng nửa hàng.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(
      authControllerProvider.select((state) => state.isLoading),
    );
    return HeritageCapsButton(
      label: compact ? 'Google' : 'Tiếp tục với Google',
      tone: HeritageTone.gold,
      expand: true,
      fontSize: 13,
      leadingWidget: Container(
        width: 20,
        height: 20,
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(
          'assets/images/auth/google_g.svg',
          semanticsLabel: 'Google',
        ),
      ),
      onPressed: loading
          ? null
          : () => ref.read(authControllerProvider.notifier).loginWithGoogle(),
    );
  }
}

/// Dòng chữ thường kèm liên kết đậm màu đỏ son.
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    required this.prefix,
    required this.link,
    required this.onTap,
    super.key,
  });

  final String prefix;
  final String link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        prefix,
        style: HeritageText.sans(size: 12, color: const Color(0xFF4E3A2F)),
      ),
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            link,
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      ),
    ],
  );
}
