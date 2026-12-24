import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/heritage/heritage_snack.dart';
import 'controllers/avatar_update_controller.dart';
import 'widgets/avatar_picker_sheet.dart';

/// Chọn ảnh (thư viện / máy ảnh), cắt 1:1 rồi tải lên làm ảnh đại diện.
Future<void> changeAvatarPhoto(BuildContext context, WidgetRef ref) async {
  final source = await showAvatarPickerSheet(context);
  if (source == null || !context.mounted) return;
  final success = await ref
      .read(avatarUpdateControllerProvider.notifier)
      .selectAndUpload(source);
  if (!context.mounted) return;
  final state = ref.read(avatarUpdateControllerProvider);
  showHeritageSnack(
    context,
    success
        ? 'Cập nhật ảnh đại diện thành công.'
        : state.errorMessage ?? 'Không thể cập nhật ảnh đại diện.',
  );
}
