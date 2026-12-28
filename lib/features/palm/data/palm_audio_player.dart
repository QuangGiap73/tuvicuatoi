import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Trạng thái phát rút gọn, tách khỏi gói `just_audio` để dễ thử bằng bộ phát
/// giả và dễ đổi thư viện sau này.
enum PalmPlayerStatus { idle, loading, ready, completed }

/// Bộ phát một file âm thanh (một đoạn của một hồi).
abstract interface class PalmAudioPlayer {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<PalmPlayerStatus> get statusStream;

  /// Nạp [url] (chưa phát). Ném lỗi nếu không tải được.
  Future<void> load(String url);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> stop();
  Future<void> dispose();
}

/// Bản thật dùng `just_audio`.
class JustAudioPalmPlayer implements PalmAudioPlayer {
  JustAudioPalmPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<PalmPlayerStatus> get statusStream =>
      _player.processingStateStream.map(
        (s) => switch (s) {
          ProcessingState.idle => PalmPlayerStatus.idle,
          ProcessingState.loading ||
          ProcessingState.buffering => PalmPlayerStatus.loading,
          ProcessingState.ready => PalmPlayerStatus.ready,
          ProcessingState.completed => PalmPlayerStatus.completed,
        },
      );

  @override
  Future<void> load(String url) => _player.setUrl(url);

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

/// Cách tạo bộ phát; thử nghiệm ghi đè bằng bản giả.
final palmAudioPlayerFactoryProvider = Provider<PalmAudioPlayer Function()>(
  (ref) => JustAudioPalmPlayer.new,
);
