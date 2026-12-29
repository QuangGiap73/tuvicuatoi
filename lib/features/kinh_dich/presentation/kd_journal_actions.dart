import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../data/kinh_dich_repository.dart';
import '../domain/kd_error.dart';
import '../domain/kd_interpretation.dart';
import '../domain/kd_journal.dart';
import '../domain/kd_reading.dart';
import 'providers/kd_journal_provider.dart';
import 'providers/kd_opening_provider.dart';
import 'providers/kd_result_provider.dart';

/// Thao tác trên một lá quẻ trong Sổ Quẻ: mở lại và xóa.
abstract final class KdJournalActions {
  /// Mở lại lá quẻ đã lưu ở màn Lá Quẻ & Luận Giải (kèm bài luận nếu có).
  static Future<void> open(
    BuildContext context,
    WidgetRef ref,
    KdReadingSummary reading,
  ) async {
    final opening = ref.read(kdOpeningProvider.notifier);
    if (!opening.begin(reading.id)) return;
    try {
      final detail = await ref
          .read(kinhDichRepositoryProvider)
          .reading(reading.id);
      if (!context.mounted) return;
      final cast = detail.cast;
      if (cast == null) {
        showHeritageSnack(
          context,
          'Lá quẻ này thiếu dữ liệu chi tiết nên chưa mở lại được.',
        );
        return;
      }
      ref
          .read(kdResultProvider.notifier)
          .open(
            cast,
            request: kdRequestFromCast(cast),
            question: detail.summary.question,
            savedId: detail.summary.id,
            interpretation: detail.interpretation,
            domain: detail.summary.domain ?? KdDomain.auto,
          );
      await context.push(AppRoute.kinhDichResult);
    } on KdException catch (e) {
      if (context.mounted) {
        showHeritageSnack(
          context,
          e.kind == KdErrorKind.notFound
              ? 'Lá quẻ này không còn trong sổ. Danh sách sẽ được làm mới.'
              : e.message,
        );
        if (e.kind == KdErrorKind.notFound) {
          ref.read(kdJournalProvider.notifier).load();
        }
      }
    } finally {
      opening.end();
    }
  }

  /// Hỏi xác nhận rồi xóa. Danh sách chỉ đổi khi máy chủ đã xóa.
  static Future<void> confirmDelete(
    BuildContext context,
    WidgetRef ref,
    KdReadingSummary reading,
  ) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeritageConfirmSheet(
        eyebrow: 'SỔ QUẺ',
        title: 'Xóa lá quẻ này?',
        message: kdReadingTitle(reading),
        tone: HeritageConfirmTone.danger,
        warningTitle: 'Không thể khôi phục',
        bullets: [
          'Lá quẻ${reading.hasInterpretation ? ' và bài luận giải' : ''} '
              'sẽ bị xóa khỏi sổ.',
          if (reading.hasInterpretation)
            'Xu đã dùng để luận giải không được hoàn lại.',
        ],
        confirmLabel: 'Xóa lá quẻ',
        cancelLabel: 'Giữ lại',
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await ref.read(kdJournalProvider.notifier).delete(reading.id);
    if (!context.mounted) return;
    showHeritageSnack(context, error?.message ?? 'Đã xóa khỏi Sổ Quẻ.');
  }
}
