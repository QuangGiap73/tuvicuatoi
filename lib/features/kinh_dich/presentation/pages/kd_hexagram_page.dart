import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../../core/widgets/heritage/heritage_spinner.dart';
import '../../domain/kd_hexagram_detail.dart';
import '../../domain/kd_hexagram_index.dart';
import '../providers/kd_hexagram_page_provider.dart';
import '../providers/kd_hexagram_sim_provider.dart';
import '../providers/kd_library_provider.dart';
import '../widgets/hexagram/kd_hexagram_text.dart';
import '../widgets/hexagram/kd_related_links.dart';
import '../widgets/hexagram/kd_sim_board.dart';
import '../widgets/hexagram/kd_sim_target.dart';
import '../widgets/hexagram/kd_static_board.dart';
import '../widgets/kd_notice_card.dart';
import '../widgets/kd_section_heading.dart';

/// Chi tiết & giả lập quẻ (KD-04): kinh văn, bảng Nạp Giáp tĩnh, bật hào động
/// để xem quẻ biến, rồi lập lá quẻ từ cấu hình đó.
class KdHexagramPage extends ConsumerWidget {
  const KdHexagramPage({required this.hexagramId, super.key});

  final int hexagramId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget body;
    Widget? bottomBar;
    if (hexagramId < 1 || hexagramId > 64) {
      body = const _Notice(
        title: 'Không có quẻ này',
        message: 'Số quẻ phải từ 1 đến 64.',
      );
    } else {
      final index = ref.watch(kdHexagramIndexProvider);
      final detail = ref.watch(kdHexagramDetailProvider(hexagramId));
      if (index.hasValue && detail.hasValue) {
        body = _Content(index: index.requireValue, detail: detail.requireValue);
        bottomBar = _CastBar(detail: detail.requireValue);
      } else if (index.hasError || detail.hasError) {
        body = _Notice(
          title: 'Chưa tải được quẻ',
          message: 'Hãy kiểm tra kết nối mạng rồi thử lại.',
          actionLabel: 'Thử lại',
          onAction: () {
            ref.invalidate(kdHexagramIndexProvider);
            ref.invalidate(kdHexagramDetailProvider(hexagramId));
          },
        );
      } else {
        body = const Center(child: HeritageSpinner(size: 32));
      }
    }
    return HeritageScaffold(
      title: 'Chi Tiết & Giả Lập Quẻ',
      bottomBar: bottomBar,
      body: body,
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => HeritageScrollBody(
    child: KdNoticeCard(
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

class _Content extends ConsumerWidget {
  const _Content({required this.index, required this.detail});

  final KdHexagramIndex index;
  final KdHexagramDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = detail.hexagram;
    // Vùng cuộn dựng lười: chỉ các khối gần màn hình mới được dựng, mỗi khối
    // một lớp vẽ riêng. Nên mở trang nhanh, cuộn mượt và bật / tắt hào động
    // chỉ vẽ lại vài khối thay vì cả trang dài.
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
          sliver: SliverList.list(
            children: [
              KdSimBoard(hexagram: h),
              const SizedBox(height: 10),
              KdSimTarget(hexagram: h, index: index),
              const KdSectionHeading('CHU HY BẢN NGHĨA'),
              ...kdHexagramTextBlocks(detail),
              const KdSectionHeading('BẢNG NẠP GIÁP LỤC HÀO'),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KdStaticBoard(
                  hexagramId: h.id,
                  board: detail.staticNapGiap,
                ),
              ),
              KdRelatedLinks(
                ho: index.byId(detail.related.ho ?? 0) ?? index.ho(h),
                thac: index.byId(detail.related.thac ?? 0) ?? index.thac(h),
                tong: index.byId(detail.related.tong ?? 0) ?? index.tong(h),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Thanh đáy ghim sẵn: thông báo lỗi không che nút và nút luôn trong tầm tay.
class _CastBar extends ConsumerWidget {
  const _CastBar({required this.detail});

  final KdHexagramDetail detail;

  Future<void> _cast(BuildContext context, WidgetRef ref) async {
    final h = detail.hexagram;
    final error = await ref
        .read(kdHexagramCastProvider.notifier)
        .cast(h, ref.read(kdHexagramSimProvider(h.id)));
    if (!context.mounted) return;
    if (error != null) {
      showHeritageSnack(context, error.message);
    } else if (ref.read(kdHexagramCastProvider) == false) {
      context.push(AppRoute.kinhDichResult);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(kdHexagramCastProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xF2F5EAD4),
        border: Border(top: BorderSide(color: Color(0x66C9A35B))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: HeritageCapsButton(
            label: busy ? 'ĐANG LẬP QUẺ…' : 'LẬP LÁ QUẺ TỪ CẤU HÌNH NÀY',
            trailing: busy ? null : Icons.arrow_forward,
            expand: true,
            fontSize: 12,
            onPressed: busy ? null : () => _cast(context, ref),
          ),
        ),
      ),
    );
  }
}
