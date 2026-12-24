import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_settings.dart';
import 'app_settings_store.dart';

/// Nạp cài đặt một lần khi cần, rồi giữ trong bộ nhớ. Đổi cài đặt cập nhật
/// giao diện ngay (lạc quan) rồi mới ghi xuống kho; ghi lỗi thì hoàn lại.
class AppSettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final store = ref.read(appSettingsStoreProvider);
    try {
      final petals = await store.read(AppSettingsKeys.petals);
      final fontSize = int.tryParse(
        await store.read(AppSettingsKeys.readerFontSize) ?? '',
      );
      final night = await store.read(AppSettingsKeys.readerNight);
      return AppSettings(
        petalsEnabled: petals != 'false',
        readerFontSize: _clampFont(
          fontSize ?? AppSettings.defaultReaderFontSize,
        ),
        readerNight: night == 'true',
      );
    } catch (_) {
      // Không đọc được thì dùng mặc định, không chặn app.
      return const AppSettings();
    }
  }

  static int _clampFont(int value) =>
      value.clamp(AppSettings.minReaderFontSize, AppSettings.maxReaderFontSize);

  Future<bool> setPetalsEnabled(bool value) => _update(
    (s) => s.petalsEnabled == value ? null : s.copyWith(petalsEnabled: value),
    AppSettingsKeys.petals,
    value.toString(),
  );

  Future<bool> setReaderFontSize(int value) {
    final size = _clampFont(value);
    return _update(
      (s) => s.readerFontSize == size ? null : s.copyWith(readerFontSize: size),
      AppSettingsKeys.readerFontSize,
      size.toString(),
    );
  }

  Future<bool> setReaderNight(bool value) => _update(
    (s) => s.readerNight == value ? null : s.copyWith(readerNight: value),
    AppSettingsKeys.readerNight,
    value.toString(),
  );

  /// [change] trả `null` nếu không có gì đổi. Cập nhật ngay, ghi sau, lỗi thì
  /// hoàn lại.
  Future<bool> _update(
    AppSettings? Function(AppSettings current) change,
    String key,
    String value,
  ) async {
    final previous = state.asData?.value ?? const AppSettings();
    final next = change(previous);
    if (next == null) return true;
    state = AsyncData(next);
    try {
      await ref.read(appSettingsStoreProvider).write(key, value);
      return true;
    } catch (_) {
      if (ref.mounted) state = AsyncData(previous);
      return false;
    }
  }
}

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

/// Có rắc cánh hoa hay không. Trong lúc cài đặt đang nạp thì tắt, để người đã
/// tắt hoa rơi không bị thấy hoa nháy lên rồi biến mất lúc mở app.
final petalsEnabledProvider = Provider<bool>(
  (ref) => ref.watch(
    appSettingsProvider.select((s) => s.asData?.value.petalsEnabled ?? false),
  ),
);

/// Cỡ chữ và nền của màn đọc luận giải.
final readerPrefsProvider = Provider<({int fontSize, bool night})>(
  (ref) => ref.watch(
    appSettingsProvider.select((s) {
      final value = s.asData?.value ?? const AppSettings();
      return (fontSize: value.readerFontSize, night: value.readerNight);
    }),
  ),
);
