import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/falling_petals.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../wallet/presentation/wallet_controller.dart';
import '../domain/me_menu.dart';
import 'providers/me_providers.dart';
import 'me_actions.dart';
import 'widgets/me_account_card.dart';
import 'widgets/me_menu_group.dart';

/// TAB-04 Ví & Tôi: thẻ tài khoản + ví Xu, ba nhóm menu và nút đăng xuất.
class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    final signedIn = ref.watch(meProfileProvider.select((p) => p != null));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: HeritageBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Material(
              type: MaterialType.transparency,
              child: RefreshIndicator(
                color: HeritageColors.crimson,
                onRefresh: signedIn
                    ? ref.read(walletControllerProvider.notifier).refresh
                    : () async {},
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        media.padding.top + 18,
                        14,
                        // Chừa chỗ để nút cuối cuộn lên khỏi nút Chat AI nổi.
                        media.padding.bottom + 72,
                      ),
                      sliver: SliverList.list(
                        children: [
                          const MeAccountCard(),
                          for (final group in meMenuGroups) ...[
                            const SizedBox(height: 14),
                            MeMenuGroupCard(group: group),
                          ],
                          if (signedIn) ...[
                            const SizedBox(height: 18),
                            Center(
                              child: HeritageCapsButton(
                                label: 'Đăng xuất',
                                tone: HeritageTone.obsidian,
                                leading: Icons.logout_rounded,
                                onPressed: () => MeActions.logout(ref),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const FallingPetals(count: 9),
          ],
        ),
      ),
    );
  }
}
