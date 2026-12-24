import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/settings/app_settings_controller.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_controls.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../ai_chat/presentation/controllers/ai_chat_launcher_preference_controller.dart';
import 'settings_row.dart';

/// Thẻ "Trải nghiệm": các công tắc hiển thị. Hoa sen rơi, nút Chat
/// AI nổi và cỡ chữ đọc đã hoạt động; các dòng còn lại làm mờ, ghi "Sắp có".
class SettingsExperienceCard extends StatelessWidget {
  const SettingsExperienceCard({super.key});

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsRow(
          icon: Icons.graphic_eq_rounded,
          title: 'Nhạc nền thiền cổ điển',
          subtitle: 'Đàn tranh & tiếng chuông chùa · 60%',
          trailing: SettingsOffSwitch(label: 'Nhạc nền thiền cổ điển'),
          comingSoon: true,
        ),
        _PetalsRow(),
        _ChatLauncherRow(),
        SettingsRow(
          icon: Icons.notifications_none_rounded,
          title: 'Thông báo Giờ Hoàng Đạo',
          subtitle: 'Nhắc vận ngày vào 07:00 mỗi sáng',
          trailing: SettingsOffSwitch(label: 'Thông báo Giờ Hoàng Đạo'),
          comingSoon: true,
        ),
        SettingsRow(
          icon: Icons.visibility_outlined,
          title: 'Chế độ đọc Giấy Dó / giấy ngà',
          subtitle: 'Đang dùng Giấy Dó Hoàng Gia',
          trailing: HeritageCapsButton(
            label: 'Giấy Dó',
            tone: HeritageTone.gold,
            size: HeritageCapsSize.pill,
            fontSize: 10.5,
            horizontalPadding: 16,
            onPressed: null,
            decorative: true,
          ),
          comingSoon: true,
        ),
        _FontSizeRow(),
      ],
    ),
  );
}

class _FontSizeRow extends ConsumerWidget {
  const _FontSizeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(readerPrefsProvider.select((p) => p.fontSize));
    final controller = ref.read(appSettingsProvider.notifier);
    Future<void> change(int value) async {
      final ok = await controller.setReaderFontSize(value);
      if (!ok && context.mounted) {
        showHeritageSnack(context, 'Không thể lưu cài đặt này.');
      }
    }

    return SettingsRow(
      icon: Icons.text_fields_rounded,
      title: 'Cỡ chữ đọc cổ thư',
      subtitle: 'Hiện tại: ${size}px',
      last: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SettingsRoundButton(
            label: 'A-',
            filled: false,
            onTap: size <= AppSettings.minReaderFontSize
                ? null
                : () => change(size - 1),
          ),
          const SizedBox(width: 6),
          SettingsRoundButton(
            label: 'A+',
            filled: true,
            onTap: size >= AppSettings.maxReaderFontSize
                ? null
                : () => change(size + 1),
          ),
        ],
      ),
    );
  }
}

class _PetalsRow extends ConsumerWidget {
  const _PetalsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(petalsEnabledProvider);
    return SettingsRow(
      icon: Icons.local_florist_outlined,
      title: 'Hiệu ứng cánh hoa sen rơi',
      subtitle: 'Rơi dịu nhẹ, tự dừng sau ít giây',
      trailing: HeritageSwitch(
        value: on,
        label: 'Hiệu ứng cánh hoa sen rơi',
        onChanged: (value) async {
          final ok = await ref
              .read(appSettingsProvider.notifier)
              .setPetalsEnabled(value);
          if (!ok && context.mounted) {
            showHeritageSnack(context, 'Không thể lưu cài đặt này.');
          }
        },
      ),
    );
  }
}

class _ChatLauncherRow extends ConsumerWidget {
  const _ChatLauncherRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      aiChatLauncherPreferenceProvider.select((s) => s.asData?.value ?? true),
    );
    return SettingsRow(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'Nút Chat AI nổi',
      subtitle: 'Hiện ở góc màn hình, kéo để di chuyển',
      trailing: HeritageSwitch(
        value: on,
        label: 'Nút Chat AI nổi',
        onChanged: (value) async {
          final ok = await ref
              .read(aiChatLauncherPreferenceProvider.notifier)
              .setVisible(value);
          if (!ok && context.mounted) {
            showHeritageSnack(context, 'Không thể lưu cài đặt này.');
          }
        },
      ),
    );
  }
}
