import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../controllers/auth_controller.dart';

class AppleAuthButton extends ConsumerWidget {
  const AppleAuthButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return const SizedBox.shrink();
    }
    final loading = ref.watch(
      authControllerProvider.select((state) => state.isLoading),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AbsorbPointer(
        absorbing: loading,
        child: Opacity(
          opacity: loading ? 0.5 : 1,
          child: SignInWithAppleButton(
            text: 'Đăng nhập bằng Apple',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).loginWithApple();
            },
          ),
        ),
      ),
    );
  }
}
