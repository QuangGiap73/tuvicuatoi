import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palm_audio_player.dart';
import '../../data/palm_repository.dart';
import '../../domain/palm_audio.dart';
import '../../domain/palm_error.dart';
import '../../domain/palm_reading.dart';
import '../../state/palm_audio_state.dart';
import 'palm_result_provider.dart';
import 'palm_result_ui_provider.dart';

const _defaultVoiceId = 'female_north';
const _seekStep = Duration(seconds: 15);

/// Số đoạn xin sẵn phía trước đoạn đang phát. Hai đoạn đủ đệm khi máy chủ tạo
/// giọng chậm hơn tốc độ đọc, mà không xin quá nhiều (tốn mạng, máy chủ).
const _lookahead = 2;

/// Tốc độ đọc ước tính (giây mỗi ký tự) khi chưa có đoạn nào để đo.
const _defaultSecondsPerChar = 0.065;

/// Một lần xin giọng đang chạy hoặc đã xong (dùng lại khi cần lần nữa).
class _Fetch {
  _Fetch(this.future, this.token);

  final Future<PalmTtsClip> future;
  final CancelToken token;
  bool done = false;
}

/// Trình phát giọng đọc AI cho một lần quét (TC-06).
///
/// Quy tắc để nghe mượt, máy không nóng:
/// * Chỉ một bộ phát cho mỗi màn; rời màn là giải phóng ngay (autoDispose).
/// * Mỗi hồi cắt thành đoạn ngắn → dài dần ([splitForTtsProgressive]): đoạn đầu
///   ngắn nên máy chủ tạo giọng xong sớm và phát gần như ngay.
/// * Tải trước: đoạn kế được xin ngay sau đoạn hiện tại, rồi giữ sẵn hai đoạn
///   phía trước (có thể là đoạn đầu của hồi kế) nên chuyển đoạn/chuyển hồi không
///   có khoảng chờ. Các đoạn tải trước gửi ở chế độ nền để không tranh việc với
///   đoạn đang chờ; đổi hồi/giọng thì huỷ các lần xin không còn cần.
/// * Tiến độ ([progress]) tính trên cả hồi chứ không từng đoạn, nằm trong
///   `ValueNotifier` riêng (lọc <200ms) để state chính chỉ đổi khi có sự kiện.
/// * Mỗi lệnh phát mang một số thế hệ ([_generation]); kết quả đến muộn của lệnh
///   cũ bị bỏ qua nên bấm nhanh liên tiếp không bao giờ phát chồng hai giọng.
class PalmAudioController extends Notifier<PalmAudioState> {
  PalmAudioController(this.scanId);

  final String scanId;

  /// Tiến độ nghe của cả hồi đang phát.
  final ValueNotifier<PalmAudioProgress> progress = ValueNotifier(
    const PalmAudioProgress(),
  );

  PalmAudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];
  final Map<String, _Fetch> _fetches = {};
  final Map<int, List<String>> _chunkCache = {};
  int _generation = 0;
  int _chunkIndex = 0;
  String? _unlockToken;

  // Đo tiến độ: vị trí/độ dài của đoạn đang phát, tổng các đoạn đã phát xong
  // và độ dài đã biết của từng đoạn (để ước tính tổng thời lượng cả hồi).
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _before = Duration.zero;
  final Map<int, Duration> _chunkDurations = {};

  PalmRepository get _repo => ref.read(palmRepositoryProvider);

  @override
  PalmAudioState build() {
    ref.onDispose(_release);
    // Mở khóa ngay trong màn này thì bài luận giải mới mang theo mã nghe.
    ref.listen(
      palmResultProvider(scanId).select((r) => r.asData?.value.reading),
      (_, reading) {
        if (reading != null) _applyReading(reading);
      },
    );
    final reading = ref.read(palmResultProvider(scanId)).asData?.value.reading;
    Future.microtask(() {
      if (ref.mounted) loadVoices();
    });
    if (reading == null) {
      return PalmAudioState(
        phase: PalmAudioPhase.error,
        message: PalmException.of(PalmErrorKind.unknown).message,
      );
    }
    _unlockToken = _tokenOf(reading);
    final tracks = buildPalmAudioTracks(reading);
    return PalmAudioState(tracks: tracks, index: _startIndex(tracks));
  }

  static String? _tokenOf(PalmReading reading) {
    final token = reading.audioUnlockToken;
    return reading.isAudioUnlocked && token != null && token.isNotEmpty
        ? token
        : null;
  }

  /// Hồi mở đầu: đúng hồi người dùng đang xem ở màn kết quả.
  int _startIndex(List<PalmAudioTrack> tracks) {
    final ui = ref.read(palmResultUiProvider);
    var seen = 0;
    for (var i = 0; i < tracks.length; i++) {
      if (tracks[i].theme != ui.theme) continue;
      if (seen == ui.chapterOf(ui.theme) && tracks[i].playable) return i;
      seen++;
    }
    final firstPlayable = tracks.indexWhere((t) => t.playable);
    return firstPlayable < 0 ? 0 : firstPlayable;
  }

  void _applyReading(PalmReading reading) {
    _unlockToken = _tokenOf(reading);
    final tracks = buildPalmAudioTracks(reading);
    if (tracks.length != state.tracks.length) {
      // Số hồi đổi (vừa mở khóa): giữ vị trí theo chủ đề + số hồi.
      final current = state.current;
      var index = tracks.indexWhere(
        (t) => t.theme == current?.theme && t.number == current?.number,
      );
      if (index < 0) index = _startIndex(tracks);
      _chunkCache.clear();
      _pruneFetches(const {});
      state = state.copyWith(tracks: tracks, index: index);
    } else {
      state = state.copyWith(tracks: tracks);
    }
    if (state.phase == PalmAudioPhase.locked && _unlockToken != null) {
      state = state.copyWith(phase: PalmAudioPhase.idle, clearMessage: true);
    }
  }

  // ---------------------------------------------------------------- giọng

  Future<void> loadVoices() async {
    final wasError = state.phase == PalmAudioPhase.error;
    if (wasError) {
      state = state.copyWith(
        phase: PalmAudioPhase.preparing,
        clearMessage: true,
      );
    }
    try {
      final voices = await _repo.voices();
      if (!ref.mounted) return;
      if (voices.isEmpty) throw PalmException.of(PalmErrorKind.server);
      final keep = state.voiceId;
      final voiceId = voices.any((v) => v.id == keep)
          ? keep
          : voices.any((v) => v.id == _defaultVoiceId)
          ? _defaultVoiceId
          : voices.first.id;
      state = state.copyWith(
        voices: voices,
        voiceId: voiceId,
        phase: _restingPhase(),
        clearMessage: true,
      );
    } on PalmException catch (error) {
      if (!ref.mounted || error.kind == PalmErrorKind.cancelled) return;
      state = state.copyWith(
        phase: PalmAudioPhase.error,
        message: error.message,
      );
    }
  }

  PalmAudioPhase _restingPhase() {
    if (state.tracks.isEmpty) return PalmAudioPhase.error;
    return _unlockToken == null ? PalmAudioPhase.locked : PalmAudioPhase.idle;
  }

  /// Đổi giọng; đang nghe thì đọc lại hồi hiện tại bằng giọng mới.
  Future<void> selectVoice(String voiceId) async {
    if (voiceId == state.voiceId) return;
    final active =
        state.phase == PalmAudioPhase.playing ||
        state.phase == PalmAudioPhase.paused ||
        state.phase == PalmAudioPhase.loadingClip;
    state = state.copyWith(voiceId: voiceId);
    // Các đoạn đã xin là của giọng cũ.
    _pruneFetches(const {});
    if (active) await _start(state.index);
  }

  // -------------------------------------------------------------- điều khiển

  /// Nút giữa: phát / tạm dừng / phát lại tuỳ lúc.
  Future<void> togglePlay() async {
    switch (state.phase) {
      case PalmAudioPhase.playing:
        await pause();
      case PalmAudioPhase.paused:
        await resume();
      case PalmAudioPhase.idle ||
          PalmAudioPhase.finished ||
          PalmAudioPhase.error:
        if (state.voiceId == null) {
          await loadVoices();
          if (state.voiceId == null) return;
        }
        await _start(state.index);
      case PalmAudioPhase.preparing ||
          PalmAudioPhase.loadingClip ||
          PalmAudioPhase.locked:
        break;
    }
  }

  /// Đang chờ đoạn âm thanh nạp xong mà app đã xuống nền: nạp xong thì giữ ở
  /// trạng thái tạm dừng thay vì tự phát khi người dùng không còn nhìn màn hình.
  bool _holdWhenReady = false;

  /// App xuống nền / khoá máy: tạm dừng để không đọc trong im lặng, không tốn
  /// pin và mạng. Quay lại app, người dùng bấm phát để nghe tiếp.
  Future<void> pauseForBackground() async {
    if (state.phase == PalmAudioPhase.loadingClip) _holdWhenReady = true;
    await pause();
  }

  Future<void> pause() async {
    if (state.phase != PalmAudioPhase.playing) return;
    state = state.copyWith(phase: PalmAudioPhase.paused);
    await _player?.pause();
  }

  Future<void> resume() async {
    _holdWhenReady = false;
    if (state.phase != PalmAudioPhase.paused) return;
    state = state.copyWith(phase: PalmAudioPhase.playing);
    await _player?.play();
  }

  /// Chọn một hồi trong danh sách để nghe ngay.
  Future<void> playTrack(int index) async {
    if (index < 0 || index >= state.tracks.length) return;
    if (!state.tracks[index].playable || _unlockToken == null) return;
    if (state.voiceId == null) return;
    await _start(index);
  }

  Future<void> next() async {
    final i = state.nextIndex;
    if (i != null) await _jump(i);
  }

  Future<void> previous() async {
    final i = state.previousIndex;
    if (i != null) await _jump(i);
  }

  /// Đổi hồi: đang nghe thì phát hồi mới, chưa nghe thì chỉ chuyển vị trí.
  Future<void> _jump(int index) async {
    final listening = state.phase != PalmAudioPhase.idle;
    if (listening && state.phase != PalmAudioPhase.locked) {
      await _start(index);
    } else {
      state = state.copyWith(index: index);
    }
  }

  /// Tua [delta] trong đoạn đang phát (không vượt biên đoạn).
  Future<void> seekBy(Duration delta) async {
    if (_player == null || _duration == Duration.zero) return;
    await _seekLocal(_position + delta);
  }

  Future<void> skipBack() => seekBy(-_seekStep);
  Future<void> skipForward() => seekBy(_seekStep);

  /// Tua tới [position] tính trên cả hồi; nằm ngoài đoạn đang phát thì dừng ở
  /// biên đoạn đó.
  Future<void> seekTo(Duration position) => _seekLocal(position - _before);

  Future<void> _seekLocal(Duration local) async {
    final target = local < Duration.zero
        ? Duration.zero
        : local > _duration
        ? _duration
        : local;
    _position = target;
    _emit();
    await _player?.seek(target);
  }

  Future<void> setSpeed(double speed) async {
    if (speed == state.speed) return;
    state = state.copyWith(speed: speed);
    await _player?.setSpeed(speed);
  }

  // ------------------------------------------------------------ xin giọng

  List<String> _chunksOf(int track) =>
      _chunkCache[track] ??= splitForTtsProgressive(
        state.tracks[track].text,
        limit: palmTtsSteadyChunk,
      );

  String _key(int track, int chunk) => '${state.voiceId}|$track|$chunk';

  int? _playableAfter(int track) {
    for (var i = track + 1; i < state.tracks.length; i++) {
      if (state.tracks[i].playable) return i;
    }
    return null;
  }

  /// [count] đoạn đứng sau (track, chunk) theo thứ tự đọc, kể cả đoạn đầu của
  /// các hồi kế tiếp.
  List<(int, int)> _upcoming(int track, int chunk, int count) {
    final out = <(int, int)>[];
    var t = track;
    var c = chunk;
    while (out.length < count) {
      if (c + 1 < _chunksOf(t).length) {
        c++;
      } else {
        final next = _playableAfter(t);
        if (next == null) break;
        t = next;
        c = 0;
        if (_chunksOf(t).isEmpty) break;
      }
      out.add((t, c));
    }
    return out;
  }

  bool _isReady(int track, int chunk) =>
      _fetches[_key(track, chunk)]?.done ?? false;

  /// Lấy giọng của một đoạn: dùng lại lần xin sẵn có nếu có.
  Future<PalmTtsClip> _clip(int track, int chunk, {bool background = false}) {
    final key = _key(track, chunk);
    final existing = _fetches[key];
    if (existing != null) return existing.future;
    final token = CancelToken();
    final future = _repo.synthesize(
      text: _chunksOf(track)[chunk],
      voiceId: state.voiceId!,
      scanId: scanId,
      unlockToken: _unlockToken,
      background: background,
      cancelToken: token,
    );
    final fetch = _fetches[key] = _Fetch(future, token);
    final timer = Stopwatch()..start();
    // Đánh dấu xong; lỗi thì bỏ khỏi bộ nhớ để lần sau xin lại. Việc xử lý lỗi
    // thật nằm ở nơi chờ kết quả; ở đây chỉ để lỗi tải trước không bị "bỏ rơi".
    unawaited(
      future.then<void>(
        (clip) {
          fetch.done = true;
          _log(
            'tts hồi=$track đoạn=$chunk ký tự=${_chunksOf(track)[chunk].length} '
            'nền=$background cache=${clip.cached} mất=${timer.elapsedMilliseconds}ms',
          );
        },
        onError: (Object _) {
          if (_fetches[key] == fetch) _fetches.remove(key);
        },
      ),
    );
    return future;
  }

  /// Huỷ và bỏ các lần xin không nằm trong [keep].
  void _pruneFetches(Set<String> keep) {
    _fetches.removeWhere((key, fetch) {
      if (keep.contains(key)) return false;
      fetch.token.cancel();
      return true;
    });
  }

  /// Xin sẵn [count] đoạn tiếp theo (chạy nền); lỗi thì thôi, đến lúc phát sẽ
  /// xin lại.
  void _prefetch(int track, int chunk, int count) {
    if (_unlockToken == null) return;
    for (final (t, c) in _upcoming(track, chunk, count)) {
      unawaited(
        _clip(
          t,
          c,
          background: true,
        ).then<void>((_) {}, onError: (Object _) {}),
      );
    }
  }

  // ------------------------------------------------------------------ phát

  Future<void> _start(int index) async {
    _holdWhenReady = false;
    final generation = ++_generation;
    await _player?.stop();
    if (!ref.mounted || generation != _generation) return;
    _chunkIndex = 0;
    _before = Duration.zero;
    _chunkDurations.clear();
    _resetClipProgress();
    if (_chunksOf(index).isEmpty) {
      state = state.copyWith(index: index, phase: PalmAudioPhase.idle);
      return;
    }
    // Đoạn đầu đã xin sẵn (hồi kế tiếp) thì không nháy vòng chờ.
    final ready =
        state.phase == PalmAudioPhase.playing &&
        index == state.nextIndex &&
        _isReady(index, 0);
    state = state.copyWith(
      index: index,
      phase: ready ? PalmAudioPhase.playing : PalmAudioPhase.loadingClip,
      clearMessage: true,
    );
    _emit();
    await _playChunk(generation);
  }

  Future<void> _playChunk(int generation) async {
    if (state.voiceId == null) return;
    final track = state.index;
    final chunk = _chunkIndex;
    // Giữ lại đoạn đang đọc và các đoạn xin sẵn; huỷ phần còn lại.
    _pruneFetches({
      _key(track, chunk),
      for (final (t, c) in _upcoming(track, chunk, _lookahead)) _key(t, c),
    });
    final timer = Stopwatch()..start();
    // Đoạn đang đọc xin trước, đoạn kế xin ngay sau đó (cùng lúc, chế độ nền)
    // để lúc đoạn đầu phát xong thì đoạn hai gần như đã có.
    final current = _clip(track, chunk);
    _prefetch(track, chunk, 1);
    try {
      final clip = await current;
      if (!ref.mounted || generation != _generation) return;
      if (!clip.isPlayable) throw PalmException.of(PalmErrorKind.server);
      final waited = timer.elapsedMilliseconds;
      final player = _ensurePlayer();
      await player.load(clip.audioUrl);
      if (!ref.mounted || generation != _generation) return;
      _log(
        'phát hồi=$track đoạn=$chunk chờ tts=${waited}ms '
        'nạp mp3=${timer.elapsedMilliseconds - waited}ms',
      );
      await player.setSpeed(state.speed);
      if (_holdWhenReady) {
        _holdWhenReady = false;
        state = state.copyWith(phase: PalmAudioPhase.paused);
        _prefetch(track, chunk, _lookahead);
        return;
      }
      state = state.copyWith(phase: PalmAudioPhase.playing);
      // `play()` chỉ hoàn tất khi phát xong; không chờ ở đây.
      unawaited(player.play());
      _prefetch(track, chunk, _lookahead);
    } on PalmException catch (error) {
      if (!ref.mounted || generation != _generation) return;
      if (error.kind == PalmErrorKind.cancelled) return;
      _fail(error);
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        phase: PalmAudioPhase.error,
        message: 'Không phát được giọng đọc. Kiểm tra mạng rồi thử lại nhé.',
      );
    }
  }

  void _fail(PalmException error) {
    if (error.kind == PalmErrorKind.audioLocked) {
      _unlockToken = null;
      _pruneFetches(const {});
      state = state.copyWith(
        phase: PalmAudioPhase.locked,
        message: error.message,
      );
      return;
    }
    state = state.copyWith(phase: PalmAudioPhase.error, message: error.message);
  }

  PalmAudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = _player = ref.read(palmAudioPlayerFactoryProvider)();
    _subs
      ..add(player.positionStream.listen(_onPosition))
      ..add(player.durationStream.listen(_onDuration))
      ..add(player.statusStream.listen(_onStatus));
    return player;
  }

  void _onPosition(Duration position) {
    // Bỏ qua thay đổi nhỏ hơn 200ms: thanh tua không cần mịn hơn.
    if ((position - _position).inMilliseconds.abs() < 200) return;
    _position = position;
    _emit();
  }

  void _onDuration(Duration? duration) {
    _duration = duration ?? Duration.zero;
    if (_duration > Duration.zero) _chunkDurations[_chunkIndex] = _duration;
    _emit();
  }

  void _onStatus(PalmPlayerStatus status) {
    if (status != PalmPlayerStatus.completed) return;
    if (state.phase != PalmAudioPhase.playing) return;
    unawaited(_onClipDone());
  }

  /// Hết một đoạn: sang đoạn kế của hồi, hết hồi thì sang hồi kế tiếp.
  Future<void> _onClipDone() async {
    final chunks = _chunksOf(state.index);
    if (_chunkIndex + 1 < chunks.length) {
      final generation = ++_generation;
      _before += _duration;
      _chunkIndex++;
      _resetClipProgress();
      if (!_isReady(state.index, _chunkIndex)) {
        state = state.copyWith(phase: PalmAudioPhase.loadingClip);
      }
      await _playChunk(generation);
      return;
    }
    final i = state.nextIndex;
    if (i == null || _unlockToken == null) {
      _before = Duration.zero;
      _resetClipProgress();
      state = state.copyWith(phase: PalmAudioPhase.finished);
      return;
    }
    await _start(i);
  }

  // -------------------------------------------------------------- tiến độ

  void _resetClipProgress() {
    _position = Duration.zero;
    _duration = Duration.zero;
    _emit();
  }

  /// Phát tiến độ cả hồi: các đoạn đã biết độ dài lấy đúng, đoạn chưa biết
  /// ước theo tốc độ đọc đo được.
  void _emit() {
    final chunks = _chunkCache[state.index];
    var total = Duration.zero;
    if (chunks != null && chunks.isNotEmpty) {
      var knownChars = 0;
      var knownMs = 0;
      for (final e in _chunkDurations.entries) {
        knownMs += e.value.inMilliseconds;
        knownChars += chunks[e.key].length;
      }
      final perChar = knownChars == 0
          ? _defaultSecondsPerChar * 1000
          : knownMs / knownChars;
      var ms = 0.0;
      for (var i = 0; i < chunks.length; i++) {
        ms += _chunkDurations[i]?.inMilliseconds ?? chunks[i].length * perChar;
      }
      total = Duration(milliseconds: ms.round());
    }
    final position = _before + _position;
    progress.value = PalmAudioProgress(
      position: position,
      duration: total < position ? position : total,
    );
  }

  /// Chỉ ghi khi chạy bản gỡ lỗi; không chứa văn bản, mã hay dữ liệu cá nhân.
  void _log(String message) {
    if (kDebugMode) debugPrint('[palm-audio] $message');
  }

  void _release() {
    _generation++;
    _pruneFetches(const {});
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    final player = _player;
    _player = null;
    if (player != null) unawaited(player.dispose());
  }
}

final palmAudioProvider = NotifierProvider.autoDispose
    .family<PalmAudioController, PalmAudioState, String>(
      PalmAudioController.new,
    );
