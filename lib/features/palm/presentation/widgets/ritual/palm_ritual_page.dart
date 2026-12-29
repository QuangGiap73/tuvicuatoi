import 'package:flutter/material.dart';

import '../../../../../core/widgets/heritage/heritage_ritual_scaffold.dart';
import '../../../../ai_chat/presentation/widgets/ai_launcher_hidden.dart';

/// Khung các màn "Phòng Nghi Lễ" của Chỉ Tay: nền tối, và ẩn nút AI nổi để
/// nó không đè lên nút ở đáy màn.
class PalmRitualPage extends StatelessWidget {
  const PalmRitualPage({
    required this.title,
    required this.body,
    this.onBack,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget body;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AiLauncherHidden(
    child: HeritageRitualScaffold(
      title: title,
      onBack: onBack,
      trailing: trailing,
      body: body,
    ),
  );
}
