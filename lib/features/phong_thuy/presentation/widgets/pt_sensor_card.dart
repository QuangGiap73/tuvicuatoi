import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../state/pt_sensor_state.dart';
import '../providers/pt_sensor_provider.dart';

/// Thẻ đo bằng la bàn điện thoại (dưới mặt La Kinh, và ở phần Đo từng phòng).
/// Tắt: giải thích cách cầm máy + nút Bật. Đang đo: trạng thái ổn định,
/// nút khóa / Dừng. Máy không có la bàn: báo và để người dùng kéo tay.
class PtSensorCard extends ConsumerWidget {
  const PtSensorCard({
    required this.provider,
    this.title = 'Đo hướng thực tế bằng la bàn điện thoại',
    this.offMessage =
        'Đứng ở cửa chính, quay mặt ra ngoài, cầm máy nằm ngang, đầu máy chỉ '
        'ra phía mặt tiền. Mặt la bàn sẽ xoay theo máy.',
    this.lockLabel = 'Khóa hướng',
    this.stableMessage = 'Đã ổn định. Bấm Khóa hướng để chốt số đo này.',
    this.measuringMessage = 'Giữ máy nằm ngang và yên khoảng một giây để chốt.',
    this.onLock,
    super.key,
  });

  final NotifierProvider<PtSensorController, PtSensorState> provider;
  final String title;
  final String offMessage;
  final String lockLabel;
  final String stableMessage;
  final String measuringMessage;

  /// Việc cần làm khi bấm khóa; mặc định chỉ khóa số đo của cảm biến.
  final VoidCallback? onLock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(provider);
    final ctl = ref.read(provider.notifier);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: HeritageColors.silkIvory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: s.isLive ? HeritageColors.crimson : HeritageColors.gold,
          width: s.isLive ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.explore_outlined,
                  size: 22,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: HeritageText.sans(
                        size: 13,
                        weight: 700,
                        color: HeritageColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _message(s),
                      key: const ValueKey('pt-sensor-message'),
                      style: HeritageText.sans(
                        size: 12,
                        color: _messageColor(s),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (s.isLive)
            Row(
              children: [
                Expanded(
                  child: HeritageCapsButton(
                    label: lockLabel,
                    expand: true,
                    shrinkLabel: true,
                    leading: Icons.lock_outline_rounded,
                    onPressed: onLock ?? ctl.lock,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HeritageCapsButton(
                    label: 'Dừng',
                    tone: HeritageTone.gold,
                    expand: true,
                    shrinkLabel: true,
                    onPressed: ctl.stop,
                  ),
                ),
              ],
            )
          else
            HeritageCapsButton(
              label: switch (s.status) {
                PtSensorStatus.starting => 'Đang tìm cảm biến…',
                PtSensorStatus.unavailable => 'Thử lại la bàn điện thoại',
                _ => 'Bật la bàn điện thoại',
              },
              expand: true,
              shrinkLabel: true,
              leading: Icons.explore_rounded,
              onPressed: s.status == PtSensorStatus.starting ? null : ctl.start,
            ),
        ],
      ),
    );
  }

  String _message(PtSensorState s) => switch (s.status) {
    PtSensorStatus.off => offMessage,
    PtSensorStatus.starting => 'Đang đọc cảm biến la bàn của máy…',
    PtSensorStatus.live =>
      s.noisy
          ? 'Tín hiệu đang nhiễu. Vẽ hình số 8 vài lần với máy, tránh xa kim '
                'loại, loa, nam châm rồi đo lại.'
          : s.stable
          ? stableMessage
          : measuringMessage,
    PtSensorStatus.unavailable =>
      'Máy chưa đọc được la bàn (có thể thiếu cảm biến hoặc đang bị nhiễu). '
          'Bạn vẫn kéo tay trên mặt la bàn hoặc nhập số độ được.',
  };

  static Color _messageColor(PtSensorState s) {
    if (s.status == PtSensorStatus.unavailable || s.noisy) {
      return HeritageColors.crimson;
    }
    if (s.isLive && s.stable) return const Color(0xFF2F5D45);
    return HeritageColors.inkMuted;
  }
}
