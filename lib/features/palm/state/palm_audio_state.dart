import 'package:flutter/foundation.dart';

import '../domain/palm_audio.dart';

enum PalmAudioPhase {
  /// Đang lấy danh sách giọng.
  preparing,

  /// Sẵn sàng, chưa nạp hồi nào.
  idle,

  /// Đang xin máy chủ tạo giọng đọc / nạp file.
  loadingClip,
  playing,
  paused,

  /// Hồi cuối đã đọc xong.
  finished,

  /// Chưa mở quyền nghe cho lần quét này.
  locked,
  error,
}

/// Tiến độ phát; đổi nhiều lần mỗi giây nên để riêng, không nằm trong state.
@immutable
class PalmAudioProgress {
  const PalmAudioProgress({
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final Duration position;
  final Duration duration;

  double get fraction => duration.inMilliseconds <= 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
}

@immutable
class PalmAudioState {
  const PalmAudioState({
    this.phase = PalmAudioPhase.preparing,
    this.tracks = const [],
    this.index = 0,
    this.voices = const [],
    this.voiceId,
    this.speed = 1.0,
    this.message,
  });

  /// Tốc độ phát được phép chọn.
  static const speeds = [0.8, 1.0, 1.25, 1.5];

  final PalmAudioPhase phase;
  final List<PalmAudioTrack> tracks;
  final int index;
  final List<PalmVoice> voices;
  final String? voiceId;
  final double speed;
  final String? message;

  PalmAudioTrack? get current =>
      index >= 0 && index < tracks.length ? tracks[index] : null;

  PalmVoice? get voice {
    for (final v in voices) {
      if (v.id == voiceId) return v;
    }
    return null;
  }

  bool get isPlaying => phase == PalmAudioPhase.playing;
  bool get isBusy =>
      phase == PalmAudioPhase.loadingClip || phase == PalmAudioPhase.preparing;

  /// Hồi phát được kế tiếp (bỏ qua hồi còn khóa), hoặc `null`.
  int? get nextIndex {
    for (var i = index + 1; i < tracks.length; i++) {
      if (tracks[i].playable) return i;
    }
    return null;
  }

  int? get previousIndex {
    for (var i = index - 1; i >= 0; i--) {
      if (tracks[i].playable) return i;
    }
    return null;
  }

  PalmAudioState copyWith({
    PalmAudioPhase? phase,
    List<PalmAudioTrack>? tracks,
    int? index,
    List<PalmVoice>? voices,
    String? voiceId,
    double? speed,
    String? message,
    bool clearMessage = false,
  }) => PalmAudioState(
    phase: phase ?? this.phase,
    tracks: tracks ?? this.tracks,
    index: index ?? this.index,
    voices: voices ?? this.voices,
    voiceId: voiceId ?? this.voiceId,
    speed: speed ?? this.speed,
    message: clearMessage ? null : message ?? this.message,
  );
}
