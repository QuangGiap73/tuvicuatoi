import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palm_photo_picker.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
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
  /// Tệp của app đang giữ (để dọn khi đăng xuất / đổi tài khoản, lúc đó state
  /// đã bị dựng lại nên không còn đọc được từ đó).
  String? _ownedPath;

  @override
  PalmDraftState build() {
    // Đổi hoặc đăng xuất tài khoản: bỏ ảnh nháp và xoá tệp ảnh khỏi máy.
    ref.watch(authSessionUserIdProvider);
    ref.onDispose(() {
      final path = _ownedPath;
      _ownedPath = null;
      if (path != null) unawaited(_delete(path));
    });
    return const PalmDraftState();
  }

  Future<PalmPickResult> pick(PalmPhotoSource source) async {
    if (state.picking) return const PalmPickCancelled();
    state = state.copyWith(picking: true);
    try {
      final path = await ref.read(palmPhotoPickerProvider).pick(source);
      if (path == null) return const PalmPickCancelled();
      // Trên Android/iOS bộ chọn luôn trả về bản sao trong bộ nhớ tạm của app,
      // nên xoá được mà không đụng tới ảnh gốc trong thư viện.
      return await _accept(
        path,
        source,
        ownsFile: ref.read(palmPickedPhotoIsPrivateCopyProvider),
      );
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
      // Ảnh không dùng được: bản sao của app cũng không giữ lại.
      if (ownsFile) await _delete(path);
      return PalmPickFailed(PalmException.of(problem));
    }
    if (!ref.mounted) {
      if (ownsFile) await _delete(path);
      return const PalmPickCancelled();
    }
    // Chọn ảnh mới thay ảnh cũ: dọn ảnh cũ (nếu là tệp của app).
    if (_ownedPath != path) await _releaseCurrentFile();
    _ownedPath = ownsFile ? path : null;
    state = state.copyWith(photoPath: path, source: source, ownsFile: ownsFile);
    return const PalmPicked();
  }

  /// Bỏ ảnh đã chọn (chụp lại, hoặc thoát khỏi luồng quét). Ảnh chụp trong app
  /// bị xoá khỏi máy: đây là ảnh sinh trắc học, không để lại.
  void discard() {
    if (!ref.mounted) return;
    unawaited(_releaseCurrentFile());
    state = const PalmDraftState();
  }

  Future<void> _releaseCurrentFile() async {
    final path = _ownedPath;
    _ownedPath = null;
    if (path != null) await _delete(path);
  }

  static Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Đã mất hoặc đang bị khoá: tệp tạm sẽ do hệ điều hành dọn.
    }
  }
}

/// Bộ chọn ảnh có trả về bản sao riêng của app không (Android/iOS: có). Trên
/// máy tính, bộ chọn trả về chính tệp gốc của người dùng nên không được xoá.
final palmPickedPhotoIsPrivateCopyProvider = Provider<bool>(
  (_) => Platform.isAndroid || Platform.isIOS,
);

final palmDraftProvider = NotifierProvider<PalmDraft, PalmDraftState>(
  PalmDraft.new,
);
