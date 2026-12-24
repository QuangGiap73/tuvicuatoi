import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import 'heritage_auth_widgets.dart';

const _strengthGreen = Color(0xFF2E6F40);
const _strengthWeak = Color(0xFFB3261E);

(String, Color) _strengthStyle(int score) => switch (score) {
  <= 1 => ('Yếu', _strengthWeak),
  2 => ('Trung bình', HeritageColors.gold),
  3 => ('Mạnh', _strengthGreen),
  _ => ('Rất mạnh', _strengthGreen),
};

class PasswordStrengthLabel extends StatelessWidget {
  const PasswordStrengthLabel({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    final (name, color) = _strengthStyle(score);
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        '$name · $score/4',
        style: HeritageText.sans(size: 10, weight: 700, color: color),
      ),
    );
  }
}

/// Bốn đoạn thể hiện độ mạnh mật khẩu.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    final (_, color) = _strengthStyle(score);
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < score.clamp(1, 4)
                    ? color
                    : HeritageColors.gold.withValues(alpha: .25),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          if (i < 3) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

/// Hộp đồng ý Điều khoản. Mặc định chưa chọn: người dùng phải chủ động đồng
/// ý (yêu cầu về sự đồng ý rõ ràng theo NĐ 13). Tự nghe state nên việc tick
/// không làm dựng lại trang.
class RegisterTermsRow extends StatelessWidget {
  const RegisterTermsRow({
    required this.accepted,
    required this.missing,
    required this.recognizer,
    super.key,
  });

  final ValueNotifier<bool> accepted;
  final ValueNotifier<bool> missing;
  final GestureRecognizer recognizer;

  @override
  Widget build(BuildContext context) {
    final base = HeritageText.sans(size: 11, color: const Color(0xFF4E3A2F));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: accepted,
              builder: (_, value, _) => HeritageCheckbox(
                value: value,
                label: 'Đồng ý với Điều khoản Sử dụng',
                onChanged: (next) {
                  accepted.value = next;
                  if (next) missing.value = false;
                },
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: base,
                  children: [
                    const TextSpan(text: 'Tôi đồng ý với '),
                    TextSpan(
                      text: 'Điều khoản Sử dụng & Bảo vệ dữ liệu NĐ13',
                      recognizer: recognizer,
                      style: base.copyWith(
                        fontWeight: FontWeight.w700,
                        color: HeritageColors.crimson,
                        decoration: TextDecoration.underline,
                        decorationColor: HeritageColors.crimson,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ValueListenableBuilder<bool>(
          valueListenable: missing,
          builder: (_, show, _) => show
              ? Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    'Vui lòng đồng ý với Điều khoản để tiếp tục',
                    style: HeritageText.sans(
                      size: 10.5,
                      weight: 600,
                      color: const Color(0xFFB3261E),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Thẻ quà tân thủ +100 Xu ở đầu trang.
class WelcomeGiftBanner extends StatelessWidget {
  const WelcomeGiftBanner({super.key});

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
    child: Row(
      children: [
        const HeritageIconBadge(icon: Icons.monetization_on_outlined),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quà Tân Thủ +100 Xu Hoàng Gia',
                style: HeritageText.serif(
                  size: 12.5,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Mở khóa ngay mục luận giải đầu tiên sau khi đăng ký',
                style: HeritageText.sans(
                  size: 10.5,
                  color: HeritageColors.inkMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Apple | Google ngang hàng; chỉ còn Google (full) khi không có Apple.
class QuickSignUpRow extends StatelessWidget {
  const QuickSignUpRow({super.key});

  @override
  Widget build(BuildContext context) {
    if (!HeritageAppleButton.isAvailable) return const HeritageGoogleButton();
    return const Row(
      children: [
        Expanded(child: HeritageAppleButton(compact: true)),
        SizedBox(width: 8),
        Expanded(child: HeritageGoogleButton(compact: true)),
      ],
    );
  }
}
