import 'package:flutter/material.dart';

/// Nút quay lại dùng chung cho toàn bộ màn hình Mystic Gold.
class MysticBackButton extends StatelessWidget {
  const MysticBackButton({
    required this.onPressed,
    this.tooltip = 'Quay lại',
    super.key,
  });

  final VoidCallback? onPressed;
  final String tooltip;

  static const double size = 38;
  static const double iconSize = 18;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Tooltip(
      message: tooltip,
      child: UnconstrainedBox(
        child: SizedBox.square(
          dimension: size,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: Ink(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onPressed == null
                    ? const Color(0x99091622)
                    : const Color(0xE6091826),
                border: Border.all(
                  color: onPressed == null
                      ? const Color(0x667C6A43)
                      : const Color(0xFFD7A947),
                  width: 1.2,
                ),
                boxShadow: onPressed == null
                    ? const []
                    : const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                        BoxShadow(color: Color(0x33E0B34F), blurRadius: 7),
                      ],
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Center(
                  child: Transform.translate(
                    offset: Offset(-iconSize * .04, 0),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: iconSize,
                      color: onPressed == null
                          ? const Color(0xFF81765D)
                          : const Color(0xFFFFDC82),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
