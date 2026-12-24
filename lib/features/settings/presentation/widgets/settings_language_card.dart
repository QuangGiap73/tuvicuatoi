import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../domain/app_language.dart';

/// Thẻ chọn ngôn ngữ (lưới 2×2). Chỉ tiếng Việt chọn được; chạm ngôn ngữ khác
/// chỉ báo "sắp hỗ trợ" và giữ nguyên lựa chọn.
class SettingsLanguageCard extends StatelessWidget {
  const SettingsLanguageCard({super.key});

  static const _current = AppLanguage.vi;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.language_rounded,
              size: 17,
              color: HeritageColors.crimson,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Ngôn Ngữ Hệ Sinh Thái (4 Thứ Tiếng)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.serif(
                  size: 13,
                  color: HeritageColors.crimson,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < AppLanguage.values.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var j = i; j < i + 2; j++) ...[
                if (j > i) const SizedBox(width: 8),
                Expanded(
                  child: _LanguageTile(
                    language: AppLanguage.values[j],
                    selected: AppLanguage.values[j] == _current,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.language, required this.selected});

  final AppLanguage language;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final titleColor = selected
        ? const Color(0xFFFFF5DC)
        : const Color(0xFF4A2E20);
    final subColor = selected
        ? const Color(0xFFEAD7B4)
        : const Color(0xFF7B685B);
    return Semantics(
      button: true,
      selected: selected,
      label: '${language.label}, ${language.subtitle}',
      excludeSemantics: true,
      child: HeritageFrame(
        style: selected
            ? HeritageFrameStyle.tileCrimson
            : HeritageFrameStyle.tile,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
        onTap: () {
          if (!language.supported) {
            showHeritageSnack(context, 'Ngôn ngữ này sẽ sớm được hỗ trợ.');
          }
        },
        child: SizedBox(
          height: 36,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 11.5,
                        weight: 700,
                        color: titleColor,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      language.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.sans(
                        size: 9.5,
                        weight: 400,
                        color: subColor,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x3DD4AF37),
                    border: Border.all(color: const Color(0xFFD4AF37)),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 11,
                    color: Color(0xFFF5D98E),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
