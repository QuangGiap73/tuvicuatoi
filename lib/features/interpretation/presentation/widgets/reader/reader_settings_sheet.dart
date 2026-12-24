import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/settings/app_settings.dart';
import '../../../../../core/settings/app_settings_controller.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';

/// Sheet "Aa": cỡ chữ 15–20 và nền Giấy Dó / Đêm Sepia. Đổi là áp dụng ngay
/// lên màn đọc phía sau và được lưu lại trên máy.
Future<void> showReaderSettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _ReaderSettingsSheet(),
    );

class _ReaderSettingsSheet extends ConsumerWidget {
  const _ReaderSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(readerPrefsProvider);
    final controller = ref.read(appSettingsProvider.notifier);

    Future<void> save(Future<bool> result) async {
      final ok = await result;
      if (!ok && context.mounted) {
        showHeritageSnack(context, 'Không thể lưu cài đặt này.');
      }
    }

    return HeritageSheetFrame(
      title: 'Tùy Chỉnh Đọc',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Label('CỠ CHỮ · ${prefs.fontSize}px'),
          const SizedBox(height: 4),
          Row(
            children: [
              _StepButton(
                label: 'A-',
                onTap: prefs.fontSize <= AppSettings.minReaderFontSize
                    ? null
                    : () => save(
                        controller.setReaderFontSize(prefs.fontSize - 1),
                      ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: HeritageColors.crimson,
                    inactiveTrackColor: const Color(0x4DC9A35B),
                    thumbColor: HeritageColors.crimson,
                    overlayColor: const Color(0x227D1E16),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: prefs.fontSize.toDouble(),
                    min: AppSettings.minReaderFontSize.toDouble(),
                    max: AppSettings.maxReaderFontSize.toDouble(),
                    divisions:
                        AppSettings.maxReaderFontSize -
                        AppSettings.minReaderFontSize,
                    semanticFormatterCallback: (v) => 'Cỡ chữ ${v.round()}',
                    onChanged: (v) =>
                        save(controller.setReaderFontSize(v.round())),
                  ),
                ),
              ),
              _StepButton(
                label: 'A+',
                onTap: prefs.fontSize >= AppSettings.maxReaderFontSize
                    ? null
                    : () => save(
                        controller.setReaderFontSize(prefs.fontSize + 1),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Liêm Trinh – Phá Quân thủ cung Dậu hội Song Lộc.',
            style: HeritageText.reading(
              size: prefs.fontSize.toDouble(),
              color: HeritageColors.ink,
            ),
          ),
          const SizedBox(height: 18),
          const _Label('NỀN ĐỌC'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: HeritageCapsButton(
                  label: 'Giấy Dó',
                  expand: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 11,
                  tone: prefs.night ? HeritageTone.gold : HeritageTone.crimson,
                  onPressed: () => save(controller.setReaderNight(false)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HeritageCapsButton(
                  label: 'Đêm Sepia',
                  expand: true,
                  size: HeritageCapsSize.pill,
                  fontSize: 11,
                  tone: prefs.night ? HeritageTone.crimson : HeritageTone.gold,
                  onPressed: () => save(controller.setReaderNight(true)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 10,
      weight: 700,
      color: HeritageColors.bronze,
      letterSpacing: 1.2,
    ),
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label == 'A-' ? 'Giảm cỡ chữ' : 'Tăng cỡ chữ',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFFFDF7),
            border: Border.all(color: HeritageColors.gold, width: 1.2),
          ),
          child: Text(
            label,
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      ),
    ),
  );
}
