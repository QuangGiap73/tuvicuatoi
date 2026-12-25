import 'package:flutter/foundation.dart';

/// Việc đồng ý cam kết bảo mật sinh trắc học (NĐ13).
@immutable
class PalmConsentState {
  const PalmConsentState({this.accepted = false, this.loaded = false});

  final bool accepted;

  /// Đã đọc xong giá trị đã lưu; trước đó ô tích chưa nên cho bấm.
  final bool loaded;

  PalmConsentState copyWith({bool? accepted, bool? loaded}) => PalmConsentState(
    accepted: accepted ?? this.accepted,
    loaded: loaded ?? this.loaded,
  );
}
