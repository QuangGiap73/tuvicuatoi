import 'package:flutter/material.dart';

import '../../../../core/widgets/heritage/heritage_background.dart';

/// Tiêu đề một phần của trang dài ("CHU HY BẢN NGHĨA"…): chữ đỏ son viết hoa
/// kèm đường kẻ hoa sen, như thiết kế KD-02 / KD-04.
class KdSectionHeading extends StatelessWidget {
  const KdSectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 22, 0, 14),
    child: HeritageSectionTitle(title),
  );
}
