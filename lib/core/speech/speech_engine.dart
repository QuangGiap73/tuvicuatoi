import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Lý do nhận giọng nói không chạy được, đã gom về các nhóm người dùng hiểu.
enum SpeechIssue {
  /// Chưa cho phép micro (hoặc nhận dạng giọng nói trên iOS).
  permissionDenied,

  /// Máy không có dịch vụ nhận dạng giọng nói nào.
  unavailable,

  /// Máy có dịch vụ nhưng chưa cài tiếng Việt.
  noVietnamese,

  /// Không nghe thấy hoặc không nhận ra lời nói.
  noMatch,

  /// Lỗi mạng khi dịch vụ nhận dạng cần kết nối.
  network,

  /// Lỗi khác.
  other,
}

/// Phần việc [SpeechInputController] cần từ dịch vụ nhận giọng nói. Tách ra để
/// kiểm thử bằng bản giả, không cần micro thật.
abstract class SpeechEngine {
  /// Bắt đầu nghe. [onText] nhận câu đang nhận ra (kể cả chưa chốt), [onEnd]
  /// báo phiên nghe đã kết thúc (tự ngắt vì im lặng hay do người dùng dừng),
  /// [onIssue] báo lỗi. Trả về `null` nếu đã bắt đầu nghe, ngược lại là lý do
  /// không bắt đầu được.
  Future<SpeechIssue?> start({
    required void Function(String text) onText,
    required void Function() onEnd,
    required void Function(SpeechIssue issue) onIssue,
  });

  /// Dừng nghe và chốt kết quả đang có.
  Future<void> stop();

  /// Dừng nghe và bỏ phiên hiện tại.
  Future<void> cancel();
}

/// Bản thật, dùng dịch vụ nhận dạng giọng nói sẵn có của Android/iOS.
class DeviceSpeechEngine implements SpeechEngine {
  DeviceSpeechEngine([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  void Function(SpeechIssue issue)? _onIssue;
  void Function()? _onEnd;
  String? _localeId;
  bool _ready = false;

  /// Ưu tiên giọng Việt Nam, rồi bất kỳ giọng tiếng Việt nào.
  static String? pickVietnameseLocale(Iterable<String> ids) {
    String? any;
    for (final id in ids) {
      final normalized = id.replaceAll('-', '_').toLowerCase();
      if (normalized == 'vi_vn') return id;
      if (normalized.startsWith('vi')) any ??= id;
    }
    return any;
  }

  @override
  Future<SpeechIssue?> start({
    required void Function(String text) onText,
    required void Function() onEnd,
    required void Function(SpeechIssue issue) onIssue,
  }) async {
    _onIssue = onIssue;
    _onEnd = onEnd;
    if (!_ready) {
      final ok = await _speech.initialize(
        onError: _handleError,
        onStatus: _handleStatus,
      );
      if (!ok) {
        return await _speech.hasPermission
            ? SpeechIssue.unavailable
            : SpeechIssue.permissionDenied;
      }
      final locales = await _speech.locales();
      _localeId = pickVietnameseLocale(locales.map((l) => l.localeId));
      if (_localeId == null) return SpeechIssue.noVietnamese;
      _ready = true;
    }
    await _speech.listen(
      onResult: (SpeechRecognitionResult r) => onText(r.recognizedWords),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        localeId: _localeId,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 3),
      ),
    );
    return null;
  }

  void _handleStatus(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _onEnd?.call();
    }
  }

  void _handleError(SpeechRecognitionError error) {
    _onIssue?.call(mapError(error.errorMsg));
  }

  /// Gom mã lỗi của hệ điều hành về [SpeechIssue].
  static SpeechIssue mapError(String code) {
    switch (code) {
      case 'error_no_match':
      case 'error_speech_timeout':
        return SpeechIssue.noMatch;
      case 'error_permission':
        return SpeechIssue.permissionDenied;
      case 'error_network':
      case 'error_network_timeout':
        return SpeechIssue.network;
      case 'error_language_not_supported':
      case 'error_language_unavailable':
        return SpeechIssue.noVietnamese;
      default:
        return SpeechIssue.other;
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}
