import 'package:flutter/foundation.dart';

/// Cài đặt ứng dụng lưu trên máy (không đồng bộ lên tài khoản). Mỗi cài đặt
/// mới thêm một trường ở đây, một khoá ở [AppSettingsKeys] và một dòng đọc/ghi
/// trong `AppSettingsController`.
@immutable
class AppSettings {
  const AppSettings({
    this.petalsEnabled = true,
    this.readerFontSize = defaultReaderFontSize,
    this.readerNight = false,
  });

  static const minReaderFontSize = 15;
  static const maxReaderFontSize = 20;
  static const defaultReaderFontSize = 16;

  /// Hiệu ứng cánh hoa sen rơi.
  final bool petalsEnabled;

  /// Cỡ chữ bài đọc luận giải (px thật, 15–20).
  final int readerFontSize;

  /// Nền "Đêm Sepia" của màn đọc (`false` = Giấy Dó).
  final bool readerNight;

  AppSettings copyWith({
    bool? petalsEnabled,
    int? readerFontSize,
    bool? readerNight,
  }) => AppSettings(
    petalsEnabled: petalsEnabled ?? this.petalsEnabled,
    readerFontSize: readerFontSize ?? this.readerFontSize,
    readerNight: readerNight ?? this.readerNight,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.petalsEnabled == petalsEnabled &&
      other.readerFontSize == readerFontSize &&
      other.readerNight == readerNight;

  @override
  int get hashCode => Object.hash(petalsEnabled, readerFontSize, readerNight);
}

abstract final class AppSettingsKeys {
  static const petals = 'settings_petals_enabled';
  static const readerFontSize = 'settings_reader_font_size';
  static const readerNight = 'settings_reader_night';
}
