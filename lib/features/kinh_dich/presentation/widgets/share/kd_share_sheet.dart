import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/share/share_image.dart';
import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/kd_cast.dart';
import 'kd_share_card.dart';

/// Bảng xem trước ảnh lá quẻ trước khi chia sẻ. Câu hỏi mặc định **không**
/// đưa vào ảnh; người dùng tự bật nếu muốn.
Future<void> showKdShareSheet(
  BuildContext context, {
  required KdCast cast,
  String question = '',
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => _ShareSheet(cast: cast, question: question),
);

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.cast, required this.question});

  final KdCast cast;
  final String question;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _cardKey = GlobalKey();
  bool _withQuestion = false;
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final png = boundary == null ? null : await capturePng(boundary);
      if (png == null) throw StateError('no image');
      await ref.read(shareImageProvider)(png, 'la-que-kinh-dich.png');
    } catch (_) {
      // Không ghi lại nội dung: thẻ có thể chứa câu hỏi riêng tư.
      if (mounted) {
        showHeritageSnack(context, 'Chưa xuất được ảnh. Bạn thử lại nhé.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuestion = widget.question.isNotEmpty;
    final maxPreview = MediaQuery.sizeOf(context).height * .4;
    final media = MediaQuery.of(context);
    // Phần khung bảng (tay nắm, tiêu đề, lề) chiếm khoảng 130px; phần còn lại
    // là của nội dung, cuộn được khi màn thấp hoặc chữ hệ thống lớn.
    final maxBody = (media.size.height - media.padding.vertical - 150).clamp(
      220.0,
      900.0,
    );
    return HeritageSheetFrame(
      title: 'Xuất ảnh lá quẻ',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBody),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxPreview),
                        child: AspectRatio(
                          aspectRatio: kKdShareCardSize.aspectRatio,
                          child: FittedBox(
                            // Ảnh xuất luôn theo cỡ thiết kế, không phụ thuộc
                            // cỡ chữ hệ thống của máy.
                            child: MediaQuery.withNoTextScaling(
                              child: RepaintBoundary(
                                key: _cardKey,
                                child: KdShareCard(
                                  cast: widget.cast,
                                  question: _withQuestion
                                      ? widget.question
                                      : '',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (hasQuestion)
                      _QuestionSwitch(
                        value: _withQuestion,
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _withQuestion = v),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            HeritageCapsButton(
              label: _busy ? 'Đang tạo ảnh…' : 'Chia sẻ ảnh',
              leading: Icons.ios_share_rounded,
              onPressed: _busy ? null : _share,
              expand: true,
              shrinkLabel: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionSwitch extends StatelessWidget {
  const _QuestionSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    dense: true,
    activeThumbColor: HeritageColors.crimson,
    value: value,
    onChanged: onChanged,
    title: Text(
      'Kèm câu hỏi trong ảnh',
      style: HeritageText.sans(size: 14, color: HeritageColors.ink),
    ),
    subtitle: Text(
      'Câu hỏi có thể là chuyện riêng, mặc định không đưa vào ảnh.',
      style: HeritageText.sans(size: 12, color: HeritageColors.inkMuted),
    ),
  );
}
