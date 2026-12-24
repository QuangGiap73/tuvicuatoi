import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'speech_engine.dart';

/// Trạng thái nhập bằng giọng nói. Chỉ có hai giá trị đổi theo thời gian: đang
/// nghe hay không, và câu nhận được đến lúc này. [issue] kèm [issueSeq] để
/// cùng một lỗi xảy ra hai lần liên tiếp vẫn báo được hai lần.
class SpeechInputState {
  const SpeechInputState({
    this.starting = false,
    this.listening = false,
    this.transcript = '',
    this.issue,
    this.issueSeq = 0,
  });

  final bool starting;
  final bool listening;
  final String transcript;
  final SpeechIssue? issue;
  final int issueSeq;

  /// Đang bận (khởi động hoặc đang nghe): nút Mic sẽ dừng thay vì bắt đầu.
  bool get active => starting || listening;

  SpeechInputState copyWith({
    bool? starting,
    bool? listening,
    String? transcript,
    SpeechIssue? issue,
    int? issueSeq,
  }) => SpeechInputState(
    starting: starting ?? this.starting,
    listening: listening ?? this.listening,
    transcript: transcript ?? this.transcript,
    issue: issue ?? this.issue,
    issueSeq: issueSeq ?? this.issueSeq,
  );
}

final speechEngineProvider = Provider<SpeechEngine>(
  (ref) => DeviceSpeechEngine(),
);

/// Tự hủy khi rời trang dùng nó: [Notifier.build] đăng ký dừng micro, nên
/// thoát màn hình giữa chừng không để micro mở ngầm.
final speechInputProvider =
    NotifierProvider.autoDispose<SpeechInputController, SpeechInputState>(
      SpeechInputController.new,
    );

class SpeechInputController extends Notifier<SpeechInputState> {
  /// Mỗi lần bắt đầu tăng lên; callback của phiên cũ so khớp để tự bỏ qua.
  int _session = 0;

  @override
  SpeechInputState build() {
    final engine = ref.read(speechEngineProvider);
    ref.onDispose(() {
      _session++;
      engine.cancel();
    });
    return const SpeechInputState();
  }

  Future<void> start() async {
    if (state.active) return;
    final session = ++_session;
    state = SpeechInputState(starting: true, issueSeq: state.issueSeq);
    final issue = await ref
        .read(speechEngineProvider)
        .start(
          onText: (text) {
            if (session != _session) return;
            // Sau khi dừng, hệ điều hành vẫn gửi kết quả chốt: nhận chữ nhưng
            // không bật lại trạng thái đang nghe.
            state = state.copyWith(
              listening: state.starting || state.listening,
              starting: false,
              transcript: text,
            );
          },
          onEnd: () {
            if (session != _session) return;
            state = state.copyWith(starting: false, listening: false);
          },
          onIssue: (issue) {
            if (session != _session) return;
            // Đã có chữ rồi thì lỗi "không nghe rõ" lúc im lặng chỉ là kết thúc.
            if (issue == SpeechIssue.noMatch && state.transcript.isNotEmpty) {
              state = state.copyWith(starting: false, listening: false);
              return;
            }
            _fail(issue);
          },
        );
    if (session != _session) return;
    if (issue != null) {
      _fail(issue);
    } else if (state.starting) {
      state = state.copyWith(starting: false, listening: true);
    }
  }

  /// Dừng nghe, giữ lại câu đã nhận.
  Future<void> stop() async {
    if (!state.active) return;
    state = state.copyWith(starting: false, listening: false);
    await ref.read(speechEngineProvider).stop();
  }

  /// Dừng nghe và bỏ mọi kết quả đến muộn (dùng khi gửi câu hỏi đi).
  Future<void> cancel() async {
    _session++;
    state = SpeechInputState(issueSeq: state.issueSeq);
    await ref.read(speechEngineProvider).cancel();
  }

  void _fail(SpeechIssue issue) {
    state = SpeechInputState(
      transcript: state.transcript,
      issue: issue,
      issueSeq: state.issueSeq + 1,
    );
  }

  static String messageFor(SpeechIssue issue) => switch (issue) {
    SpeechIssue.permissionDenied =>
      'Bạn cần cho phép dùng micro trong Cài đặt của máy để nhập bằng giọng nói.',
    SpeechIssue.unavailable =>
      'Máy của bạn chưa có dịch vụ nhận dạng giọng nói.',
    SpeechIssue.noVietnamese =>
      'Máy của bạn chưa cài nhận dạng tiếng Việt. Bạn có thể thêm trong cài đặt giọng nói của máy.',
    SpeechIssue.noMatch => 'Mình chưa nghe rõ, bạn thử nói lại nhé.',
    SpeechIssue.network =>
      'Không kết nối được dịch vụ nhận giọng nói. Bạn kiểm tra mạng rồi thử lại nhé.',
    SpeechIssue.other => 'Chưa nhận được giọng nói, bạn thử lại sau nhé.',
  };
}
