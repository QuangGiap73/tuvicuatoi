import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/heritage_tokens.dart';
import 'falling_petals.dart';
import 'heritage_background.dart';

/// Thanh tiêu đề v15: nút quay lại tròn viền vàng + tiêu đề Lora ở giữa.
class HeritageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HeritageAppBar({
    required this.title,
    this.onBack,
    this.trailing,
    this.trailingReserve = 116,
    super.key,
  });

  final String title;
  final VoidCallback? onBack;

  /// Nhãn/nút nhỏ ở mép phải thanh tiêu đề (vd. "Đã đồng bộ").
  final Widget? trailing;

  /// Chiều ngang chừa cho [trailing]; nút hẹp thì hạ xuống để tiêu đề dài
  /// có thêm chỗ.
  final double trailingReserve;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: HeritageColors.silkIvory,
        border: Border(bottom: BorderSide(color: Color(0x66C9A35B))),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: 60,
                  right: trailing == null ? 60 : trailingReserve,
                ),
                // Tiêu đề dài thì thu nhỏ vừa khít thay vì bị cắt bằng dấu ba chấm.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: HeritageText.serif(size: 16, weight: 700),
                  ),
                ),
              ),
              if (trailing != null) Positioned(right: 12, child: trailing!),
              if (onBack != null)
                Positioned(
                  left: 9,
                  child: Semantics(
                    button: true,
                    label: 'Quay lại',
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onBack,
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(child: _BackDisc()),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BackDisc extends StatelessWidget {
  const _BackDisc();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: HeritageColors.silkIvory,
      border: Border.all(color: HeritageColors.gold, width: 1.2),
    ),
    child: const Icon(
      Icons.arrow_back_rounded,
      size: 18,
      color: HeritageColors.crimson,
    ),
  );
}

/// Khung trang chuẩn v15: nền giấy dó, thanh tiêu đề, cánh hoa rơi.
class HeritageScaffold extends StatelessWidget {
  const HeritageScaffold({
    required this.title,
    required this.body,
    this.onBack,
    this.trailing,
    this.trailingReserve = 116,
    this.showPetals = true,
    this.bottomBar,
    super.key,
  });

  final String title;
  final Widget body;

  /// Thanh cố định ở đáy (tự lo vùng an toàn). Đặt ở đây thay vì trong [body]
  /// để thông báo nổi hiện phía trên thanh, không che nút.
  final Widget? bottomBar;
  final VoidCallback? onBack;
  final Widget? trailing;
  final double trailingReserve;
  final bool showPetals;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: HeritageColors.parchmentMid,
    appBar: HeritageAppBar(
      title: title,
      onBack: onBack,
      trailing: trailing,
      trailingReserve: trailingReserve,
    ),
    bottomNavigationBar: bottomBar,
    body: HeritageBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(top: false, bottom: bottomBar == null, child: body),
          if (showPetals) const FallingPetals(),
        ],
      ),
    ),
  );
}

/// Vùng cuộn chuẩn của trang v15. Nội dung được cô lập trong
/// [RepaintBoundary] nên khi cuộn GPU chỉ dịch layer đã vẽ sẵn thay vì vẽ
/// lại khung 9 mảnh, bóng mờ và nút ở mỗi khung hình.
class HeritageScrollBody extends StatelessWidget {
  const HeritageScrollBody({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(14, 14, 14, 28),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: padding,
    child: RepaintBoundary(child: child),
  );
}
