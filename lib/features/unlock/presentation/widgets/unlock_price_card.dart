import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/unlock_request.dart';
import '../controllers/voucher_controller.dart';

const _discountGreen = Color(0xFF1E6B3C);

/// Số Xu phải trả sau ưu đãi. Chỉ phụ thuộc state mã ưu đãi.
int unlockPayable(UnlockRequest request, VoucherState voucher) =>
    voucher.status == VoucherStatus.applied
    ? voucher.quote!.finalCost.clamp(0, request.originalCost).toInt()
    : request.originalCost;

/// Thẻ giá: chi phí gốc, dòng ưu đãi hoặc ô nhập mã, đường nét đứt, số Xu
/// phải trả thực tế.
class UnlockPriceCard extends ConsumerWidget {
  const UnlockPriceCard({required this.request, super.key});

  final UnlockRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voucher = ref.watch(unlockVoucherProvider);
    final payable = unlockPayable(request, voucher);
    return RepaintBoundary(
      child: HeritageFrame(
        style: HeritageFrameStyle.cardCompact,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Row(
              label: 'Chi phí gốc mở khóa:',
              value: '${request.originalCost} Xu',
            ),
            const SizedBox(height: 10),
            if (voucher.status == VoucherStatus.applied)
              _AppliedRow(
                code: voucher.quote!.code,
                discount: request.originalCost - payable,
                onClear: ref.read(unlockVoucherProvider.notifier).clear,
              )
            else
              _VoucherInput(request: request, voucher: voucher),
            const SizedBox(height: 12),
            const _Dashed(),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'Thanh toán thực tế:',
                    style: HeritageText.sans(
                      size: 12,
                      weight: 700,
                      color: HeritageColors.crimson,
                    ),
                  ),
                ),
                Text(
                  '$payable Xu',
                  style: HeritageText.serif(
                    size: 17,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: HeritageText.sans(
            size: 12,
            weight: 400,
            color: HeritageColors.inkMuted,
          ),
        ),
      ),
      Text(
        value,
        style: HeritageText.sans(
          size: 12,
          weight: 700,
          color: HeritageColors.ink,
        ),
      ),
    ],
  );
}

class _AppliedRow extends StatelessWidget {
  const _AppliedRow({
    required this.code,
    required this.discount,
    required this.onClear,
  });

  final String code;
  final int discount;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.confirmation_number_outlined,
        size: 16,
        color: _discountGreen,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          'Mã $code:',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HeritageText.sans(
            size: 12,
            weight: 500,
            color: _discountGreen,
          ),
        ),
      ),
      Text(
        '-$discount Xu',
        style: HeritageText.sans(size: 12, weight: 700, color: _discountGreen),
      ),
      Semantics(
        button: true,
        label: 'Bỏ mã ưu đãi',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onClear,
          child: const SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              Icons.close_rounded,
              size: 16,
              color: HeritageColors.inkMuted,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Ô nhập mã ưu đãi: nằm đúng chỗ dòng ưu đãi trong thiết kế.
class _VoucherInput extends ConsumerStatefulWidget {
  const _VoucherInput({required this.request, required this.voucher});

  final UnlockRequest request;
  final VoucherState voucher;

  @override
  ConsumerState<_VoucherInput> createState() => _VoucherInputState();
}

OutlineInputBorder _border(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );

class _VoucherInputState extends ConsumerState<_VoucherInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => ref
      .read(unlockVoucherProvider.notifier)
      .apply(_controller.text, widget.request);

  @override
  Widget build(BuildContext context) {
    final checking = widget.voucher.status == VoucherStatus.checking;
    final error = widget.voucher.status == VoucherStatus.failed
        ? widget.voucher.message
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              size: 16,
              color: HeritageColors.bronze,
            ),
            const SizedBox(width: 6),
            Expanded(
              // Con trỏ nhấp nháy vẽ lại 2 lần/giây: cô lập để không kéo theo
              // khung 9 mảnh của thẻ giá.
              child: RepaintBoundary(
                child: TextField(
                  controller: _controller,
                  enabled: !checking,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  style: HeritageText.sans(
                    size: 12,
                    weight: 600,
                    color: HeritageColors.ink,
                  ),
                  cursorColor: HeritageColors.crimson,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: HeritageColors.silkIvory,
                    hintText: 'Nhập mã ưu đãi',
                    hintStyle: HeritageText.sans(
                      size: 12,
                      weight: 400,
                      color: HeritageColors.inkMuted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: _border(HeritageColors.gold),
                    enabledBorder: _border(HeritageColors.gold),
                    disabledBorder: _border(const Color(0x66C9A35B)),
                    focusedBorder: _border(HeritageColors.crimson, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (checking)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: HeritageColors.crimson,
                ),
              )
            else
              HeritageCapsButton(
                label: 'Áp dụng',
                size: HeritageCapsSize.pill,
                tone: HeritageTone.gold,
                fontSize: 11,
                horizontalPadding: 14,
                onPressed: _submit,
              ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 22),
            child: Text(
              error,
              style: HeritageText.sans(
                size: 11,
                weight: 500,
                color: HeritageColors.crimson,
              ),
            ),
          ),
      ],
    );
  }
}

class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(painter: _DashedPainter()),
  );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x99C9A35B)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => false;
}
