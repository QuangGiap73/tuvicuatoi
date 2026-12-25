import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../domain/palm_enums.dart';
import '../../../domain/palm_reading.dart';
import '../../providers/palm_result_ui_provider.dart';

/// Hàng tab 4 chủ đề: Tính Cách · Sự Nghiệp · Tình Duyên · Sức Khỏe.
class PalmThemeTabs extends ConsumerWidget {
  const PalmThemeTabs({required this.themes, super.key});

  final List<PalmTheme> themes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(palmResultUiProvider.select((s) => s.theme));
    final ui = ref.read(palmResultUiProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          for (final theme in themes) ...[
            HeritageCapsButton(
              label: _label(theme.code),
              size: HeritageCapsSize.pill,
              fontSize: 11.5,
              horizontalPadding: 18,
              tone: theme.code == selected
                  ? HeritageTone.crimson
                  : HeritageTone.gold,
              onPressed: () => ui.selectTheme(theme.code),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  /// Nhãn ngắn gọn như thiết kế (tiêu đề đầy đủ nằm trong thẻ bên dưới).
  static String _label(PalmThemeCode code) => switch (code) {
    PalmThemeCode.personality => 'Tính Cách',
    PalmThemeCode.career => 'Sự Nghiệp',
    PalmThemeCode.love => 'Tình Duyên',
    PalmThemeCode.futureHealth => 'Sức Khỏe',
  };
}
