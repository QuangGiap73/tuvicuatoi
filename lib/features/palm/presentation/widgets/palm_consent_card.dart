import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../providers/palm_consent_provider.dart';

/// Cam kết bảo mật sinh trắc học theo NĐ13: phải tích mới được quét.
class PalmConsentCard extends ConsumerWidget {
  const PalmConsentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(palmConsentProvider);
    void toggle() =>
        ref.read(palmConsentProvider.notifier).set(!consent.accepted);
    final body = HeritageText.sans(
      size: 11,
      color: HeritageColors.inkLabel,
      height: 1.5,
    );
    final bold = body.copyWith(fontWeight: FontWeight.w700);
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
      child: Semantics(
        checked: consent.accepted,
        label: 'Cam kết bảo mật sinh trắc học NĐ13',
        child: InkWell(
          onTap: consent.loaded ? toggle : null,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: _Box(checked: consent.accepted),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: HeritageColors.crimson,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Cam kết bảo mật sinh trắc học NĐ13',
                            style: HeritageText.sans(
                              size: 11,
                              weight: 700,
                              color: HeritageColors.crimson,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        style: body,
                        children: [
                          const TextSpan(
                            text: 'Đồng ý xử lý ảnh bàn tay theo ',
                          ),
                          TextSpan(text: 'NĐ13 / Luật 91/2025', style: bold),
                          const TextSpan(
                            text:
                                '. Ảnh được mã hóa riêng tư và bạn có quyền '
                                'xóa vĩnh viễn bất cứ lúc nào.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 120),
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: checked ? HeritageColors.crimson : Colors.transparent,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: HeritageColors.crimson, width: 1.6),
    ),
    child: checked
        ? const Icon(
            Icons.check_rounded,
            size: 15,
            color: HeritageColors.onCrimson,
          )
        : null,
  );
}
