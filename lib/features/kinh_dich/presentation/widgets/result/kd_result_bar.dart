import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../kd_result_actions.dart';
import '../../providers/kd_interpret_provider.dart';
import '../../providers/kd_save_provider.dart';

/// Thanh đáy của lá quẻ: Lưu Sổ Quẻ · Gieo Quẻ Mới.
class KdResultBar extends ConsumerWidget {
  const KdResultBar({required this.onNewCast, super.key});

  final VoidCallback onNewCast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.watch(kdSaveProvider);
    final interpreting = ref.watch(
      kdInterpretProvider.select((s) => s.running),
    );
    final hasText = ref.watch(kdInterpretProvider.select((s) => s.hasText));
    final update = save.needsUpdate(hasInterpretation: hasText);
    final done = save.isSaved && !update;
    final label = save.saving
        ? 'Đang lưu…'
        : done
        ? 'Đã lưu'
        : update
        ? 'Cập nhật Sổ Quẻ'
        : 'Lưu Sổ Quẻ';
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xF2F5EAD4),
        border: Border(top: BorderSide(color: Color(0x66C9A35B))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: HeritageCapsButton(
                  label: label,
                  tone: HeritageTone.gold,
                  expand: true,
                  fontSize: 12,
                  leading: done ? Icons.check_rounded : null,
                  onPressed: save.saving || done || interpreting
                      ? null
                      : () => KdResultActions.save(context, ref),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HeritageCapsButton(
                  label: 'Gieo Quẻ Mới',
                  expand: true,
                  fontSize: 12,
                  onPressed: interpreting ? null : onNewCast,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
