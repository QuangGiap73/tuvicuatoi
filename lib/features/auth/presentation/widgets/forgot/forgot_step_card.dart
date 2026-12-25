import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../controllers/forgot_password_controller.dart';
import '../heritage_auth_widgets.dart';

/// Khung chung của cả ba bước: ấn tròn, tiêu đề, lời dẫn và nội dung bước.
class ForgotStepCard extends StatelessWidget {
  const ForgotStepCard({
    required this.icon,
    required this.title,
    required this.children,
    this.description,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(28, 28, 28, 30),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: HeritageIconBadge(icon: icon, size: 52)),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: HeritageText.serif(
            size: 17,
            weight: 700,
            color: HeritageColors.ink,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(
            description!,
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 11.5,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 18),
        ...children,
      ],
    ),
  );
}

/// Lỗi máy chủ của bước hiện tại. Tự theo dõi state nên gõ phím không làm
/// dựng lại phần còn lại của bước.
class ForgotStepError extends ConsumerWidget {
  const ForgotStepError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.errorMessage),
    );
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AuthErrorBanner(error),
    );
  }
}
