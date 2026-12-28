import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../domain/palm_mole.dart';
import '../../providers/palm_mole_provider.dart';

/// Bảng khai báo đặc điểm một nốt ruồi (màu, nổi/phẳng, cỡ, có bị giấu khi nắm
/// tay không).
///
/// Các lựa chọn là bản nháp: chỉ "LƯU NỐT RUỒI" mới ghi vào nốt. "Đóng" (hoặc
/// vuốt xuống, chạm ra ngoài) bỏ các thay đổi; nốt vừa đặt mà đóng không lưu
/// thì bị gỡ đi để không để lại ghim ngoài ý muốn.
Future<void> showPalmMoleSheet(
  BuildContext context,
  String scanId,
  String pinId, {
  bool isNew = false,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PinSheet(scanId: scanId, pinId: pinId),
  );
  if (saved != true && isNew && context.mounted) {
    final container = ProviderScope.containerOf(context);
    container.read(palmMoleProvider(scanId).notifier).removePin(pinId);
  }
}

class _PinSheet extends ConsumerStatefulWidget {
  const _PinSheet({required this.scanId, required this.pinId});

  final String scanId;
  final String pinId;

  @override
  ConsumerState<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends ConsumerState<_PinSheet> {
  late PalmMoleTone _tone;
  late PalmMoleElevation _elevation;
  late PalmMoleSize _size;
  late PalmMoleHidden _hidden;

  @override
  void initState() {
    super.initState();
    final pin = ref.read(palmMoleProvider(widget.scanId)).pinById(widget.pinId);
    _tone = pin?.tone ?? PalmMoleTone.brownDark;
    _elevation = pin?.elevation ?? PalmMoleElevation.flat;
    _size = pin?.size ?? PalmMoleSize.small;
    _hidden = pin?.hidden ?? PalmMoleHidden.unknown;
  }

  void _save() {
    ref
        .read(palmMoleProvider(widget.scanId).notifier)
        .updatePin(
          widget.pinId,
          tone: _tone,
          elevation: _elevation,
          size: _size,
          hidden: _hidden,
        );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final number = ref.watch(
      palmMoleProvider(widget.scanId).select((s) => s.numberOf(widget.pinId)),
    );
    return HeritageSheetFrame(
      title: 'Nốt Ruồi Số $number',
      onClose: () => Navigator.of(context).pop(false),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Các lựa chọn cuộn được; nút Lưu luôn nằm sát đáy nên màn thấp
            // cũng không phải cuộn mới thấy.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Chọn đúng đặc điểm để luận giải chính xác hơn. Máy '
                        'sẽ tự nhận vùng bàn tay sau khi phân tích.',
                        style: HeritageText.sans(
                          size: 12,
                          height: 1.5,
                          color: HeritageColors.inkMuted,
                        ),
                      ),
                    ),
                    _Group('MÀU SẮC', [
                      for (final t in PalmMoleTone.values)
                        _Choice(
                          label: t.label,
                          dot: t.color,
                          selected: _tone == t,
                          onTap: () => setState(() => _tone = t),
                        ),
                    ]),
                    _Group('BỀ MẶT', [
                      for (final e in PalmMoleElevation.values)
                        _Choice(
                          label: e.label,
                          selected: _elevation == e,
                          onTap: () => setState(() => _elevation = e),
                        ),
                    ]),
                    _Group('KÍCH CỠ', [
                      for (final s in PalmMoleSize.values)
                        _Choice(
                          label: s.label,
                          selected: _size == s,
                          onTap: () => setState(() => _size = s),
                        ),
                    ]),
                    _Group('NẮM TAY LẠI, NỐT CÓ BỊ GIẤU KÍN KHÔNG?', [
                      for (final h in PalmMoleHidden.values)
                        _Choice(
                          label: h.label,
                          selected: _hidden == h,
                          onTap: () => setState(() => _hidden = h),
                        ),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            HeritageCapsButton(
              label: 'LƯU NỐT RUỒI',
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.choices);

  final String title;
  final List<Widget> choices;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: HeritageText.sans(
            size: 10,
            weight: 700,
            letterSpacing: .8,
            color: HeritageColors.bronze,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: choices),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dot,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        // Không đặt `alignment`: Container có alignment sẽ giãn hết bề ngang.
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? HeritageColors.crimson : const Color(0x14000000),
          border: Border.all(
            color: selected ? const Color(0xFFE2BA60) : const Color(0x55765A3C),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: dot,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white70),
                ),
              ),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: HeritageText.sans(
                size: 11.5,
                weight: 700,
                color: selected ? HeritageColors.onCrimson : HeritageColors.ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
