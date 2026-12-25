import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/support_repository.dart';
import '../../domain/support_models.dart';
import '../state/support_chat_state.dart';

/// Cuộc trò chuyện CSKH của tài khoản đang đăng nhập.
///
/// - Chỉ một yêu cầu tải/làm mới chạy cùng lúc ([_loading]); tin gửi đi xếp
///   hàng và gửi lần lượt để không mở hai phiếu khi gửi nhanh tin đầu tiên.
/// - Làm mới ([poll]) âm thầm: lỗi mạng không làm hỏng màn hình, và chỉ đổi
///   state khi thật sự có tin/trạng thái mới.
class SupportChatController extends Notifier<SupportChatState> {
  bool _loading = false;
  bool _delivering = false;
  int _localSeq = 0;

  SupportRepository get _repository => ref.read(supportRepositoryProvider);

  @override
  SupportChatState build() {
    Future.microtask(() {
      if (ref.mounted) load();
    });
    return const SupportChatState();
  }

  /// Tải phiếu đang xử lý gần nhất (nếu có) cùng tin nhắn.
  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    state = state.copyWith(phase: SupportChatPhase.loading, clearError: true);
    try {
      final ticket = await _repository.latestOpenTicket();
      if (!ref.mounted) return;
      if (ticket == null) {
        state = state.copyWith(phase: SupportChatPhase.ready);
      } else {
        _apply(await _repository.conversation(ticket.id));
      }
    } on SupportException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: SupportChatPhase.failed,
        loadError: error.message,
      );
    } finally {
      _loading = false;
    }
  }

  /// Làm mới tin mới từ đội hỗ trợ (gọi định kỳ khi màn hình đang hiện).
  Future<void> poll() async {
    final ticket = state.ticket;
    if (_loading ||
        _delivering ||
        ticket == null ||
        // Phiếu đã xong thì không có tin mới để chờ: khỏi gọi máy chủ vô ích.
        ticket.status.isFinished ||
        state.phase != SupportChatPhase.ready) {
      return;
    }
    _loading = true;
    try {
      final conversation = await _repository.conversation(ticket.id);
      if (ref.mounted) _apply(conversation);
    } on SupportException {
      // Âm thầm: lần sau thử lại, không làm phiền người đang đọc.
    } finally {
      _loading = false;
    }
  }

  /// Xếp tin vào hàng gửi. Trả về `false` nếu không có gì để gửi.
  bool send(String text, {String? attachmentPath}) {
    final body = text.trim();
    if (body.isEmpty && attachmentPath == null) return false;
    final message = PendingSupportMessage(
      localId: ++_localSeq,
      // Máy chủ bắt buộc có `message`; gửi riêng ảnh thì ghi chú ngắn.
      body: body.isEmpty ? 'Ảnh đính kèm' : body,
      attachmentPath: attachmentPath,
    );
    state = state.copyWith(pending: [...state.pending, message]);
    unawaited(_deliverQueue());
    return true;
  }

  /// Gửi lại tin bị lỗi.
  void retry(int localId) {
    state = state.copyWith(
      pending: [
        for (final p in state.pending)
          p.localId == localId ? p.withError(null) : p,
      ],
    );
    unawaited(_deliverQueue());
  }

  /// Bỏ tin gửi lỗi.
  void discard(int localId) {
    state = state.copyWith(
      pending: [
        for (final p in state.pending)
          if (p.localId != localId) p,
      ],
    );
  }

  Future<void> _deliverQueue() async {
    if (_delivering) return;
    _delivering = true;
    try {
      while (ref.mounted) {
        final next = state.pending.where((p) => !p.failed).firstOrNull;
        if (next == null) break;
        await _deliver(next);
      }
    } finally {
      _delivering = false;
    }
  }

  Future<void> _deliver(PendingSupportMessage message) async {
    try {
      final ticket = state.ticket;
      if (ticket == null || ticket.status.isFinished) {
        final id = await _repository.createTicket(
          message: message.body,
          attachmentPath: message.attachmentPath,
        );
        if (!ref.mounted) return;
        // Phiếu đã tạo: bỏ tin chờ trước để lỡ tải lại lỗi cũng không gửi trùng.
        state = state.copyWith(
          ticket: SupportTicket(
            id: id,
            code: '',
            status: SupportTicketStatus.open,
          ),
          messages: const [],
          pending: _without(message.localId),
        );
        try {
          final conversation = await _repository.conversation(id);
          if (ref.mounted) _apply(conversation);
        } on SupportException {
          // Lần làm mới sau sẽ kéo tin về.
        }
      } else {
        final sent = await _repository.sendMessage(
          ticket.id,
          message: message.body,
          attachmentPath: message.attachmentPath,
        );
        if (!ref.mounted) return;
        state = state.copyWith(
          messages: _merge(state.messages, [sent]),
          pending: _without(message.localId),
        );
      }
    } on SupportException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        pending: [
          for (final p in state.pending)
            p.localId == message.localId ? p.withError(error.message) : p,
        ],
      );
    }
  }

  List<PendingSupportMessage> _without(int localId) => [
    for (final p in state.pending)
      if (p.localId != localId) p,
  ];

  /// Gộp kết quả máy chủ; không đổi state khi không có gì mới.
  void _apply(SupportConversation conversation) {
    final sameMessages = _sameMessages(state.messages, conversation.messages);
    final oldTicket = state.ticket;
    final sameTicket =
        oldTicket != null &&
        oldTicket.id == conversation.ticket.id &&
        oldTicket.status == conversation.ticket.status &&
        oldTicket.code == conversation.ticket.code;
    if (state.phase == SupportChatPhase.ready && sameMessages && sameTicket) {
      return;
    }
    state = state.copyWith(
      phase: SupportChatPhase.ready,
      ticket: conversation.ticket,
      messages: sameMessages ? state.messages : conversation.messages,
      clearError: true,
    );
  }

  static List<SupportMessage> _merge(
    List<SupportMessage> current,
    List<SupportMessage> incoming,
  ) {
    final known = {for (final m in current) m.id};
    final added = [
      for (final m in incoming)
        if (known.add(m.id)) m,
    ];
    return added.isEmpty ? current : [...current, ...added];
  }

  static bool _sameMessages(List<SupportMessage> a, List<SupportMessage> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }
}

final supportChatControllerProvider =
    NotifierProvider.autoDispose<SupportChatController, SupportChatState>(
      SupportChatController.new,
    );
