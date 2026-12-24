import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';

/// "Số dư Ví Xu hiện tại: 250 Xu → còn 200 Xu"; thiếu Xu thì báo đỏ số còn
/// thiếu thay cho số còn lại.
class UnlockBalanceBar extends StatelessWidget {
  const UnlockBalanceBar({
    required this.balance,
    required this.balanceAfter,
    super.key,
  });

  final int balance;
  final int balanceAfter;

  @override
  Widget build(BuildContext context) {
    final short = balanceAfter < 0;
    return HeritageFrame(
      style: HeritageFrameStyle.tile,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Số dư Ví Xu hiện tại:',
              style: HeritageText.sans(
                size: 11,
                weight: 400,
                color: HeritageColors.inkMuted,
              ),
            ),
          ),
          Flexible(
            child: Text(
              short
                  ? '$balance Xu · thiếu ${-balanceAfter} Xu'
                  : '$balance Xu → còn $balanceAfter Xu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: HeritageText.sans(
                size: 11,
                weight: 700,
                color: short ? HeritageColors.crimson : HeritageColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
