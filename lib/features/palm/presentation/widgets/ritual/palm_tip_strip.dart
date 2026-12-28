import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Hàng mẹo ngắn trên nền tối ("Đủ sáng · Mở rộng tay · Giữ chắc máy").
///
/// Là dòng chữ có dấu tích chứ không phải ô có viền: các ô viền vàng trông như
/// nút bấm nhưng chạm vào không làm gì. Chữ được phép xuống hai dòng nên màn
/// hẹp không bị cắt thành "Mở rộng t…".
class PalmTipStrip extends StatelessWidget {
  const PalmTipStrip(this.tips, {super.key});

  final List<String> tips;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < tips.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: _Tip(tips[i])),
      ],
    ],
  );
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 1),
        child: Icon(
          Icons.check_rounded,
          size: 14,
          color: HeritageColors.ritualGold,
        ),
      ),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: HeritageText.sans(
            size: 11,
            weight: 600,
            height: 1.3,
            color: HeritageColors.ritualGoldSoft,
          ),
        ),
      ),
    ],
  );
}
