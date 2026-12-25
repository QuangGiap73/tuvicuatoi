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
        const SizedBox(height: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onCompleteProfile,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Hồ sơ chưa có giới tính, cần bổ sung để xác định Tiên Thiên / '
              'Hậu Thiên. Bổ sung ngay',
              style: HeritageText.sans(
                size: 10.5,
                weight: 600,
                color: HeritageColors.crimson,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    ],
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
