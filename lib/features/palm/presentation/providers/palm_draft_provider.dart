import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palm_photo_picker.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_photo_policy.dart';
import '../../state/palm_draft_state.dart';

/// Kết quả một lần chọn ảnh.
sealed class PalmPickResult {
  const PalmPickResult();
}

/// Đã có ảnh hợp lệ, sang bước xem lại.
final class PalmPicked extends PalmPickResult {
  const PalmPicked();
}

/// Người dùng đóng bộ chọn ảnh mà không chọn.
final class PalmPickCancelled extends PalmPickResult {
  const PalmPickCancelled();
}

final class PalmPickFailed extends PalmPickResult {
  const PalmPickFailed(this.error);

  final PalmException error;
}

class PalmDraft extends Notifier<PalmDraftState> {
  @override
  PalmDraftState build() => const PalmDraftState();

  Future<PalmPickResult> pick(PalmPhotoSource source) async {
    if (state.picking) return const PalmPickCancelled();
    state = state.copyWith(picking: true);
    try {
      final path = await ref.read(palmPhotoPickerProvider).pick(source);
      if (path == null) return const PalmPickCancelled();
      return await _accept(path, source, ownsFile: false);
    } on PalmException catch (error) {
      return PalmPickFailed(error);
    } finally {
      if (ref.mounted) state = state.copyWith(picking: false);
    }
  }

  /// Nhận ảnh vừa chụp bằng camera trong app. Tệp này do app tạo nên sẽ được
  /// xoá khi người dùng bỏ ảnh.
  Future<PalmPickResult> useCapturedPhoto(String path) async {
    try {
      final result = await _accept(
        path,
        PalmPhotoSource.camera,
        ownsFile: true,
      );
      if (result is PalmPickFailed) await _delete(path);
      return result;
    } on PalmException catch (error) {
      await _delete(path);
      return PalmPickFailed(error);
    }
  }

  Future<PalmPickResult> _accept(
    String path,
    PalmPhotoSource source, {
    required bool ownsFile,
  }) async {
    final problem = PalmPhotoPolicy.check(
      path: path,
      bytes: await File(path).length(),
    );
    if (problem != null) {
      return PalmPickFailed(PalmException.of(problem));
    }
    await _releaseCurrentFile();
    state = state.copyWith(photoPath: path, source: source, ownsFile: ownsFile);
    return const PalmPicked();
  }

  /// Bỏ ảnh đã chọn (chụp lại, hoặc thoát khỏi luồng quét). Ảnh chụp trong app
  /// bị xoá khỏi máy: đây là ảnh sinh trắc học, không để lại.
  void discard() {
    unawaited(_releaseCurrentFile());
    state = const PalmDraftState();
  }

  Future<void> _releaseCurrentFile() async {
    final path = state.photoPath;
    if (path != null && state.ownsFile) await _delete(path);
  }

  static Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Đã mất hoặc đang bị khoá: tệp tạm sẽ do hệ điều hành dọn.
    }
  }
}

final palmDraftProvider = NotifierProvider<PalmDraft, PalmDraftState>(
  PalmDraft.new,
);
