import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/palm_viewer.dart';
import '../providers/palm_viewer_providers.dart';

/// Thẻ "Người xem": tên · giới tính, năm sinh · can chi · mệnh, và nút "Đổi".
class PalmViewerCard extends ConsumerWidget {
  const PalmViewerCard({
    required this.onChange,
    required this.onCompleteProfile,
    super.key,
  });

  final VoidCallback onChange;
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(palmViewerProvider);
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
      child: viewer == null
          ? const _ViewerSkeleton()
          : _ViewerBody(
              viewer: viewer,
              onChange: onChange,
              onCompleteProfile: onCompleteProfile,
            ),
    );
  }
}

class _ViewerBody extends StatelessWidget {
  const _ViewerBody({
    required this.viewer,
    required this.onChange,
    required this.onCompleteProfile,
  });

  final PalmViewer viewer;
  final VoidCallback onChange;
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const _Avatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewer.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(size: 11.5, weight: 700),
                ),
                const SizedBox(height: 2),
                Text(
                  viewer.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.sans(
                    size: 10,
                    color: HeritageColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          HeritageCapsButton(
            label: 'Đổi',
            tone: HeritageTone.gold,
            size: HeritageCapsSize.pill,
            fontSize: 10.5,
            horizontalPadding: 16,
            onPressed: onChange,
          ),
        ],
      ),
      if (!viewer.isReady) ...[
        const SizedBox(height: 10),
        _ProfileGap(onTap: onCompleteProfile),
      ],
    ],
  );
}

/// Nhắc bổ sung giới tính: cả dải đều bấm được và có nút "Bổ sung" rõ ràng
/// (trước đây chỉ là một câu chữ đỏ, khó nhận ra là bấm được).
class _ProfileGap extends StatelessWidget {
  const _ProfileGap({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Bổ sung giới tính vào hồ sơ',
    child: Material(
      color: HeritageColors.crimson.withValues(alpha: .07),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: HeritageColors.crimson.withValues(alpha: .3)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 9, 6, 9),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: HeritageColors.crimson,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Thêm giới tính để xác định tay Tiên Thiên / Hậu Thiên.',
                  style: HeritageText.sans(
                    size: 10.5,
                    color: HeritageColors.inkLabel,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Bổ sung',
                style: HeritageText.sans(
                  size: 11,
                  weight: 700,
                  color: HeritageColors.crimson,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: HeritageColors.crimson,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: HeritageColors.gold),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [HeritageColors.lacquerTop, HeritageColors.lacquerBottom],
      ),
    ),
    child: const Icon(
      Icons.person_outline_rounded,
      size: 18,
      color: HeritageColors.onCrimson,
    ),
  );
}

/// Khung giữ chỗ cùng chiều cao với thẻ thật, tránh nhảy bố cục khi tải xong.
class _ViewerSkeleton extends StatelessWidget {
  const _ViewerSkeleton();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 36,
    child: Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: 160,
        height: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0x22000000),
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
        ),
      ),
    ),
  );
}
