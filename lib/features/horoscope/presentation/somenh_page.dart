import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/heritage/falling_petals.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../palm/presentation/providers/palm_history_provider.dart';
import 'controllers/my_charts_controller.dart';
import 'widgets/somenh_advisor_card.dart';
import 'widgets/somenh_archive.dart';
import 'widgets/somenh_archive_controls.dart';
import 'widgets/somenh_header.dart';
import 'widgets/somenh_profile_card.dart';

/// TAB-03 Sổ Mệnh & Cố Vấn AI: hồ sơ hợp nhất 5 trụ, Cố Vấn AI và Kho Lưu Trữ.
class SoMenhPage extends ConsumerWidget {
  const SoMenhPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: HeritageBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Material(
              type: MaterialType.transparency,
              child: RefreshIndicator(
                color: const Color(0xFF7D1E16),
                onRefresh: () => Future.wait([
                  ref.read(myChartsControllerProvider.notifier).load(),
                  ref.read(palmHistoryProvider.notifier).load(),
                ]),
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(14, padding.top + 18, 14, 0),
                      sliver: const SliverToBoxAdapter(child: _TopSections()),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        0,
                        14,
                        padding.bottom + 20,
                      ),
                      sliver: const SoMenhArchiveList(),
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

/// Phần đầu trang (tiêu đề, hồ sơ, Cố Vấn AI, ô tìm kiếm). Mỗi khối là một lớp
/// vẽ riêng nên lọc/gõ tìm kiếm không buộc vẽ lại các khối còn lại.
class _TopSections extends StatelessWidget {
  const _TopSections();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      RepaintBoundary(child: SoMenhHeader()),
      SizedBox(height: 14),
      SoMenhProfileCard(),
      SizedBox(height: 12),
      SoMenhAdvisorCard(),
      SizedBox(height: 18),
      Center(child: HeritageSectionTitle('KHO LƯU TRỮ 5 TRỤ')),
      SizedBox(height: 14),
      SoMenhArchiveControls(),
      SizedBox(height: 12),
    ],
  );
}
