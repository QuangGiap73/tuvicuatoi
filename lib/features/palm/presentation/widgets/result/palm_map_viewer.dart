import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../domain/palm_result.dart';
import '../ritual/palm_ritual_page.dart';
import 'palm_hand_map.dart';

/// Xem ảnh bàn tay và 4 đường ở cỡ lớn, chụm hai ngón để phóng to.
Future<void> showPalmMapViewer(BuildContext context, PalmResultData data) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _PalmMapViewer(data: data),
      ),
    );

class _PalmMapViewer extends StatelessWidget {
  const _PalmMapViewer({required this.data});

  final PalmResultData data;

  @override
  Widget build(BuildContext context) => PalmRitualPage(
    title: 'Bản Đồ Chỉ Tay',
    onBack: () => Navigator.of(context).maybePop(),
    body: Column(
      children: [
        Expanded(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                // Phóng to thì tắt chạm chọn đường để kéo/thu phóng mượt.
                child: PalmHandMap(data: data, interactive: false),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Chụm hai ngón để phóng to',
            style: HeritageText.sans(
              size: 10.5,
              color: HeritageColors.ritualText,
            ),
          ),
        ),
      ],
    ),
  );
}
