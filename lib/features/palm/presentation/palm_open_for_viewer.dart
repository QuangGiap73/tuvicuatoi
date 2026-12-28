import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../auth/presentation/require_authentication.dart';
import '../domain/palm_viewer.dart';
import 'providers/palm_viewer_providers.dart';

/// Từ màn lá số: mở Tuệ Chỉ với [viewer] (một lá số) làm người được xem.
void openPalmForViewer(BuildContext context, WidgetRef ref, PalmViewer viewer) {
  if (!requireAuthentication(
    context,
    ref,
    reason: 'Đăng nhập để xem chỉ tay.',
  )) {
    return;
  }
  if (!viewer.isReady) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Lá số này chưa có giới tính nên chưa xem được chỉ tay. '
          'Hãy chọn lá số khác hoặc bổ sung giới tính.',
        ),
      ),
    );
    return;
  }
  ref.read(palmViewerOverrideProvider.notifier).use(viewer);
  context.push(AppRoute.palm);
}
