import 'package:flutter/foundation.dart';

import '../../domain/support_models.dart';

enum SupportChatPhase { loading, ready, failed }

/// Tin đang gửi (hoặc gửi lỗi) ở phía máy; chưa có trên máy chủ.
@immutable
class PendingSupportMessage {
  const PendingSupportMessage({
    required this.localId,
    required this.body,
    this.attachmentPath,
    this.error,
  });

  final int localId;
  final String body;
  final String? attachmentPath;

  /// Có giá trị = gửi lỗi, chờ người dùng bấm "Gửi lại" hoặc bỏ.
  final String? error;

  bool get failed => error != null;

  PendingSupportMessage withError(String? message) => PendingSupportMessage(
    localId: localId,
    body: body,
    attachmentPath: attachmentPath,
    error: message,
  );
}

@immutable
class SupportChatState {
  const SupportChatState({
    this.phase = SupportChatPhase.loading,
    this.ticket,
    this.messages = const [],
    this.pending = const [],
    this.loadError,
  });

  final SupportChatPhase phase;
  final SupportTicket? ticket;

  /// Tin trên máy chủ, cũ → mới. Giữ nguyên danh sách khi không có gì đổi để
  /// các widget `select` không dựng lại.
  final List<SupportMessage> messages;
  final List<PendingSupportMessage> pending;
  final String? loadError;

  SupportChatState copyWith({
    SupportChatPhase? phase,
    SupportTicket? ticket,
    List<SupportMessage>? messages,
    List<PendingSupportMessage>? pending,
    String? loadError,
    bool clearError = false,
  }) => SupportChatState(
    phase: phase ?? this.phase,
    ticket: ticket ?? this.ticket,
    messages: messages ?? this.messages,
    pending: pending ?? this.pending,
    loadError: clearError ? null : loadError ?? this.loadError,
  );
}
