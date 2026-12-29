import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../../domain/kd_hexagram.dart';

/// Hình 6 hào của một quẻ trong thư viện (không có hào động).
List<YaoMark> kdHexagramYaos(KdHexagram h) => yaoMarksFromBits(h.bits);

/// Thẻ một quẻ trong lưới thư viện: số, cung · hành, hình quẻ, tên, ý chính.
class KdHexagramCard extends StatelessWidget {
  const KdHexagramCard({
    required this.hexagram,
    required this.onTap,
    super.key,
  });

  final KdHexagram hexagram;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palace = hexagram.palace;
    final tagline = hexagram.pureVietnameseName.split('—').first.trim();
    return RepaintBoundary(
      child: Semantics(
        button: true,
        label:
            'Quẻ ${hexagram.id}, ${hexagram.hanVietName}'
            '${palace == null ? '' : ', cung ${palace.name}'}. Chạm để xem chi tiết',
        excludeSemantics: true,
        onTap: onTap,
        child: HeritageFrame(
          style: HeritageFrameStyle.cardCompact,
          fillWidth: true,
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${hexagram.id}',
                          style: HeritageText.sans(
                            size: 13,
                            weight: 700,
                            color: HeritageColors.crimson,
                          ),
                        ),
                        if (palace != null)
                          Text(
                            '${palace.name} · ${palace.element}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HeritageText.sans(
                              size: 11,
                              color: HeritageColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  ExcludeSemantics(
                    child: HexagramGlyph(
                      yaos: kdHexagramYaos(hexagram),
                      width: 34,
                      yaoHeight: 4,
                      gap: 3.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                hexagram.hanVietName,
                style: HeritageText.serif(size: 14, height: 1.25),
              ),
              if (tagline.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  tagline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 11,
                    color: HeritageColors.inkLabel,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Chi tiết ›',
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
