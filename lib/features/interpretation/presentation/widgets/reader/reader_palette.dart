import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

/// Bảng màu của màn đọc: nền Giấy Dó hoặc Đêm Sepia.
@immutable
class ReaderPalette {
  const ReaderPalette({
    required this.night,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.toolbar,
    required this.toolbarBorder,
    required this.title,
    required this.body,
    required this.headline,
    required this.eyebrow,
    required this.muted,
    required this.accent,
    required this.chipFill,
    required this.chipBorder,
    required this.chipText,
    required this.divider,
    required this.cardFrame,
    required this.adviceFrame,
    required this.toolTone,
    required this.idleTone,
    required this.overlay,
  });

  final bool night;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color toolbar;
  final Color toolbarBorder;
  final Color title;
  final Color body;
  final Color headline;
  final Color eyebrow;
  final Color muted;
  final Color accent;
  final Color chipFill;
  final Color chipBorder;
  final Color chipText;
  final Color divider;
  final HeritageFrameStyle cardFrame;
  final HeritageFrameStyle adviceFrame;

  /// Tông nút công cụ (Aa) và nút chưa chọn.
  final HeritageTone toolTone;
  final HeritageTone idleTone;

  /// Kiểu thanh trạng thái hệ thống.
  final SystemUiOverlayStyle overlay;

  static const paper = ReaderPalette(
    night: false,
    backgroundTop: HeritageColors.parchmentTop,
    backgroundBottom: HeritageColors.parchmentBottom,
    toolbar: Color(0xFFFFFAF2),
    toolbarBorder: Color(0xFFE0D2B8),
    title: HeritageColors.ink,
    body: Color(0xFF241914),
    headline: HeritageColors.crimson,
    eyebrow: HeritageColors.bronze,
    muted: Color(0xFF6B5B53),
    accent: HeritageColors.crimson,
    chipFill: Color(0xFFFAF1DC),
    chipBorder: Color(0x99C9A35B),
    chipText: Color(0xFF6E1A13),
    divider: Color(0x66C9A35B),
    cardFrame: HeritageFrameStyle.card,
    adviceFrame: HeritageFrameStyle.field,
    toolTone: HeritageTone.gold,
    idleTone: HeritageTone.gold,
    overlay: SystemUiOverlayStyle.dark,
  );

  static const sepiaNight = ReaderPalette(
    night: true,
    backgroundTop: Color(0xFF1E1210),
    backgroundBottom: Color(0xFF0F0807),
    toolbar: Color(0xFF1A0F0D),
    toolbarBorder: Color(0xFF3A2620),
    title: Color(0xFFF6E0AC),
    body: Color(0xFFF1E4CC),
    headline: Color(0xFFF0D388),
    eyebrow: Color(0xFFD9B45A),
    muted: Color(0xFFC9B48C),
    accent: Color(0xFFF0D388),
    chipFill: Color(0x33C9A35B),
    chipBorder: Color(0x99C9A35B),
    chipText: Color(0xFFF0D388),
    divider: Color(0x66C9A35B),
    cardFrame: HeritageFrameStyle.cardDark,
    adviceFrame: HeritageFrameStyle.cardDarkTile,
    toolTone: HeritageTone.obsidian,
    idleTone: HeritageTone.obsidian,
    overlay: SystemUiOverlayStyle.light,
  );

  static ReaderPalette of({required bool night}) => night ? sepiaNight : paper;
}
