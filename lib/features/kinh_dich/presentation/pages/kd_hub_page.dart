import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_ritual_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../ai_chat/presentation/widgets/ai_launcher_hidden.dart';
import '../../state/kd_hub_state.dart';
import '../providers/kd_cast_provider.dart';
import '../providers/kd_hub_provider.dart';
import '../providers/kd_library_view_provider.dart';
import '../widgets/kd_cast_tab.dart';
import '../widgets/kd_hub_tabs.dart';
import '../widgets/kd_journal_tab.dart';
import '../widgets/kd_library_tab.dart';

/// Kinh Dịch: Phòng Gieo Quẻ (nền tối) có hàng 3 nút Gieo Quẻ · 64 Quẻ · Sổ
/// Quẻ. Bấm 64 Quẻ hoặc Sổ Quẻ mở màn riêng (nền giấy dó, không có hàng nút,
/// như thiết kế KD-03 / KD-05); mũi tên quay lại đưa về Phòng Gieo Quẻ. Khách
/// chưa đăng nhập vẫn gieo và tra quẻ được; đăng nhập khi luận giải hoặc lưu sổ.
class KdHubPage extends ConsumerWidget {
  const KdHubPage({this.initialTab = KdHubTab.cast, super.key});

  /// Tab mở đầu (từ đường dẫn `?tab=`). Chỉ có hiệu lực lúc vào trang.
  final KdHubTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = kdHubTabProvider(initialTab);
    final tab = ref.watch(provider);
    // Giữ nháp gieo quẻ (câu hỏi, các hào đã gieo) khi người dùng đổi sang
    // tab khác rồi quay lại; rời trang thì nháp được bỏ.
    ref.watch(kdCastProvider.select((_) => 0));
    // Tương tự với từ khóa / cung / cách xem của Thư viện 64 quẻ.
    ref.watch(kdLibraryViewProvider.select((_) => 0));
    // Đang ở màn mà người dùng đã bấm sang từ màn mở đầu thì quay lại màn đó
    // (vuốt / mũi tên quay lại), chỉ rời trang khi đã ở màn mở đầu.
    final atStart = tab == initialTab;
    void back() {
      if (!atStart) {
        ref.read(provider.notifier).select(initialTab);
      } else {
        context.canPop() ? context.pop() : context.go(AppRoute.home);
      }
    }

    final Widget page = switch (tab) {
      // Sổ Quẻ và 64 Quẻ là danh sách dài dựng lười nên tự quản vùng cuộn.
      // Không có hoa rơi: hai danh sách dài này đã nặng khi cuộn (hàng chục thẻ
      // có khung và bóng), hoa rơi lại bắt cả danh sách vẽ lại ~30 lần/giây dù
      // người dùng đang đứng đọc.
      KdHubTab.journal => HeritageScaffold(
        title: 'Sổ Quẻ',
        onBack: back,
        showPetals: false,
        body: KdJournalTab(
          onCast: () => ref.read(provider.notifier).select(KdHubTab.cast),
        ),
      ),
      KdHubTab.library => HeritageScaffold(
        title: 'Thư Viện 64 Quẻ',
        onBack: back,
        showPetals: false,
        body: const KdLibraryTab(),
      ),
      KdHubTab.cast => AiLauncherHidden(
        child: HeritageRitualScaffold(
          title: 'Phòng Gieo Quẻ',
          onBack: back,
          body: HeritageScrollBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KdHubTabs(
                  selected: tab,
                  onSelect: ref.read(provider.notifier).select,
                ),
                const SizedBox(height: 14),
                const KdCastTab(),
              ],
            ),
          ),
        ),
      ),
    };
    return PopScope(
      canPop: atStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: page,
    );
  }
}
