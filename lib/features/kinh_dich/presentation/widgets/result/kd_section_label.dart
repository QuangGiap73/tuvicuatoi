import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Nhãn chữ hoa nhỏ đầu một khối nội dung ("QUÁI TỪ", "CÁCH ĐỌC"…).
class KdSectionLabel extends StatelessWidget {
  const KdSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 11.5,
      weight: 700,
      color: HeritageColors.bronze,
      letterSpacing: 1,
    ),
  );
}
