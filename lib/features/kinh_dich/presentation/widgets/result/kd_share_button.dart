import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../providers/kd_result_provider.dart';
import '../share/kd_share_sheet.dart';

/// Nút chia sẻ ở thanh tiêu đề lá quẻ: mở bảng xem trước ảnh để xuất.
class KdShareButton extends ConsumerWidget {
  const KdShareButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open() {
      final result = ref.read(kdResultProvider);
      if (result == null) return;
      showKdShareSheet(context, cast: result.cast, question: result.question);
    }

    return Semantics(
      button: true,
      label: 'Xuất ảnh lá quẻ',
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.ios_share_rounded,
            size: 22,
            color: HeritageColors.crimson,
          ),
        ),
      ),
    );
  }
}
