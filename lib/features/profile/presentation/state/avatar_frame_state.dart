import '../../../../core/avatar/avatar_frame.dart';

enum AvatarFrameStatus { idle, saving, failure }

/// Trạng thái màn Avatar Hoàng Gia: khung đang xem thử (chưa lưu) và tiến
/// trình lưu.
class AvatarFrameState {
  const AvatarFrameState({
    required this.preview,
    this.status = AvatarFrameStatus.idle,
    this.errorMessage,
  });

  final AvatarFrame preview;
  final AvatarFrameStatus status;
  final String? errorMessage;

  bool get isSaving => status == AvatarFrameStatus.saving;

  AvatarFrameState copyWith({
    AvatarFrame? preview,
    AvatarFrameStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => AvatarFrameState(
    preview: preview ?? this.preview,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
