import 'package:flutter/material.dart';

import '../../../core/widgets/heritage/heritage_confirm_sheet.dart';

/// Mở bảng xác nhận (BS-01) của Chỉ Tay; trả `true` khi người dùng đồng ý.
Future<bool> showPalmConfirm(
  BuildContext context,
  HeritageConfirmSheet sheet,
) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    ) ??
    false;
