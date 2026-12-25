import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/heritage_tokens.dart';

/// Khung trang "Phòng Nghi Lễ" của v15: nền gỗ gụ tối, thanh tiêu đề tối với
/// nút quay lại viền vàng. Dùng cho các màn soi/quét cần không khí trang nghiêm.
class HeritageRitualScaffold extends StatelessWidget {
  const HeritageRitualScaffold({
    required this.title,
    required this.body,
    this.onBack,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget body;
  final VoidCallback? onBack;

  /// Nhãn nhỏ ở mép phải thanh tiêu đề (vd. "Bước 2/3").
  final Widget? trailing;

  static const _barHeight = 52.0;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: HeritageColors.ritualBottom,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              HeritageColors.ritualTop,
              HeritageColors.ritualMid,
              HeritageColors.ritualBottom,
            ],
            stops: [0, .55, 1],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RitualBar(title: title, onBack: onBack, trailing: trailing),
            Expanded(child: SafeArea(top: false, child: body)),
          ],
        ),
      ),
    ),
  );
}

class _RitualBar extends StatelessWidget {
  const _RitualBar({required this.title, this.onBack, this.trailing});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: HeritageColors.ritualBar,
      border: Border(bottom: BorderSide(color: Color(0x59D4AF37))),
    ),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: HeritageRitualScaffold._barHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: 60,
                right: trailing == null ? 60 : 110,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: HeritageText.serif(
                    size: 16,
                    weight: 600,
                    color: HeritageColors.ritualTitle,
                  ),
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
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF341A14), Color(0xFF1D0E0B)],
      ),
      border: Border.all(color: const Color(0x94D4AF37), width: 1.2),
    ),
    child: const Icon(
      Icons.arrow_back_rounded,
      size: 18,
      color: HeritageColors.ritualTitle,
    ),
  );
}
