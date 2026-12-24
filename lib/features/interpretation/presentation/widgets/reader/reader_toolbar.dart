import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import 'reader_palette.dart';

/// Thanh công cụ của màn đọc: Quay lại · tên mục · "Aa" · nghe đọc.
class ReaderToolbar extends StatelessWidget {
  const ReaderToolbar({
    required this.palette,
    required this.title,
    required this.onBack,
    required this.onOpenSettings,
    required this.onListen,
    super.key,
  });

  final ReaderPalette palette;
  final String title;
  final VoidCallback onBack;
  final VoidCallback onOpenSettings;
  final VoidCallback onListen;

  static const height = 52.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.toolbar,
      border: Border(bottom: BorderSide(color: palette.toolbarBorder)),
    ),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              _RoundButton(
                palette: palette,
                icon: Icons.arrow_back_rounded,
                label: 'Quay lại',
                onTap: onBack,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: HeritageText.serif(
                      size: 15,
                      weight: 700,
                      color: palette.title,
                    ),
                  ),
                ),
              ),
              HeritageCapsButton(
                label: palette.night ? 'Aa Đêm' : 'Aa Giấy',
                size: HeritageCapsSize.pill,
                fontSize: 10.5,
                horizontalPadding: 12,
                tone: palette.toolTone,
                onPressed: onOpenSettings,
              ),
              const SizedBox(width: 8),
              _RoundButton(
                palette: palette,
                icon: Icons.graphic_eq_rounded,
                label: 'Nghe đọc',
                onTap: onListen,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final ReaderPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.night
                  ? const Color(0x33C9A35B)
                  : HeritageColors.silkIvory,
              border: Border.all(color: HeritageColors.gold, width: 1.2),
            ),
            child: Icon(icon, size: 18, color: palette.accent),
          ),
        ),
      ),
    ),
  );
}
