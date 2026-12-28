import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_audio_player.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_audio.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_scan.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_audio_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_audio_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_result_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/audio/palm_audio_seek_bar.dart';
import 'package:tuvicuatoi/features/palm/state/palm_audio_state.dart';

import 'palm_fakes.dart';

const _id = 'scan-1';

PalmScanDetail _detail(PalmReading reading) => PalmScanDetail(
  summary: palmSummary(_id),
  analysis: PalmAnalysis.fromJson(palmFixture('analyze_sample')),
  reading: reading,
);

void main() {
  group('mô hình & văn bản', () {
    test('PalmVoice đọc đúng mẫu máy chủ', () {
      final v = PalmVoice.fromJson({
        'voice_id': 'female_north',
        'display_label': 'Nữ Hà Nội',
        'artist_name': 'Ngọc Linh',
        'accent_tag': 'Giọng chuẩn',
        'avatar_code': '🌸',
      });
      expect(v.id, 'female_north');
      expect(v.name, 'Nữ Hà Nội');
      expect(v.artist, 'Ngọc Linh');
      expect(v.badge, '🌸');
    });

    test('PalmTtsClip ghép đường dẫn tương đối', () {
      final c = PalmTtsClip.fromJson({
        'audio_url': '/static/tts_cache/a.mp3',
        'voice_id': 'x',
        'cached': true,
      });
      expect(c.audioUrl, startsWith('https://'));
      expect(c.audioUrl, endsWith('/static/tts_cache/a.mp3'));
      expect(c.isPlayable, isTrue);
      expect(PalmTtsClip.fromJson({}).isPlayable, isFalse);
    });

    test('splitForTts: ngắn giữ nguyên, dài cắt ≤ giới hạn và đủ chữ', () {
      expect(splitForTts('  '), isEmpty);
      expect(splitForTts('Xin chào.'), ['Xin chào.']);
      final text = List.generate(
        40,
        (i) => 'Câu số $i rất dài dòng.',
      ).join(' ');
      final parts = splitForTts(text, limit: 100);
      expect(parts.length, greaterThan(1));
      expect(parts.every((p) => p.length <= 100), isTrue);
      expect(
        parts.join(' ').replaceAll(RegExp(r'\s+'), ' '),
        text.replaceAll(RegExp(r'\s+'), ' '),
      );
    });

    test('splitForTtsProgressive: đoạn đầu ngắn, tăng dần, không mất chữ', () {
      final text = List.generate(
        400,
        (i) => 'Đây là câu thứ $i của bài luận giải.',
      ).join(' ');
      final parts = splitForTtsProgressive(text);
      expect(parts.first.length, lessThanOrEqualTo(palmTtsHeadSizes[0]));
      expect(parts[1].length, lessThanOrEqualTo(palmTtsHeadSizes[1]));
      expect(parts.every((p) => p.length <= palmTtsChunkLimit), isTrue);
      expect(
        parts.join(' ').replaceAll(RegExp(r'\s+'), ' '),
        text.replaceAll(RegExp(r'\s+'), ' '),
      );
    });

    test(
      'splitForTtsProgressive: văn bản ngắn là một đoạn, phần dư nhỏ được gộp',
      () {
        expect(splitForTtsProgressive('Ngắn thôi.'), ['Ngắn thôi.']);
        final almost = 'a ' * 180; // ~360 ký tự, hơi quá đoạn đầu 300
        expect(splitForTtsProgressive(almost), hasLength(1));
      },
    );

    test('splitForTts cắt cứng khi không có chỗ ngắt', () {
      final parts = splitForTts('a' * 250, limit: 100);
      expect(parts.map((p) => p.length), [100, 100, 50]);
    });

    test('buildPalmAudioTracks: hồi khóa có mặt nhưng không phát được', () {
      final locked = PalmReading.fromJson(
        palmFixture('interpret_locked_sample'),
      );
      final tracks = buildPalmAudioTracks(locked);
      expect(tracks.length, locked.totalChapters);
      expect(tracks.any((t) => !t.playable), isTrue);
      expect(
        tracks.where((t) => !t.playable).every((t) => t.text.isEmpty),
        isTrue,
      );
      final open = buildPalmAudioTracks(palmUnlockedReading());
      expect(open.every((t) => t.playable && t.text.isNotEmpty), isTrue);
    });

    test('palmClock', () {
      expect(palmClock(const Duration(seconds: 5)), '0:05');
      expect(palmClock(const Duration(minutes: 12, seconds: 30)), '12:30');
    });
  });

  group('PalmAudioController', () {
    late FakePalmRepository repo;
    late FakePalmAudioPlayer player;
    late ProviderContainer container;
    var playersMade = 0;

    PalmAudioController ctl() =>
        container.read(palmAudioProvider(_id).notifier);
    PalmAudioState st() => container.read(palmAudioProvider(_id));

    Future<void> settle() async {
      for (var i = 0; i < 15; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    Future<void> start({PalmReading? reading}) async {
      repo = FakePalmRepository();
      if (reading != null) repo.detail = _detail(reading);
      player = FakePalmAudioPlayer();
      playersMade = 0;
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
          palmAudioPlayerFactoryProvider.overrideWithValue(() {
            playersMade++;
            return player;
          }),
        ],
      );
      addTearDown(container.dispose);
      await container.read(palmResultProvider(_id).future);
      container.listen(palmAudioProvider(_id), (_, _) {});
      await settle();
    }

    test('chưa mở quyền nghe: khóa, không xin giọng', () async {
      await start();
      expect(st().phase, PalmAudioPhase.locked);
      expect(st().voiceId, 'female_north');
      await ctl().togglePlay();
      await ctl().playTrack(0);
      expect(repo.synthCalls, isEmpty);
      expect(playersMade, 0);
    });

    test('đã mở quyền: sẵn sàng, mặc định giọng Nữ Hà Nội', () async {
      await start(reading: palmUnlockedReading(audio: true));
      expect(st().phase, PalmAudioPhase.idle);
      expect(st().voices.length, 4);
      expect(st().voiceId, 'female_north');
      expect(st().index, 0);
    });

    test('phát: xin giọng kèm mã mở khóa, nạp file, phát; dừng/tiếp', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.playing);
      expect(repo.synthCalls.first.$2, 'female_north');
      expect(repo.synthCalls.first.$3, 'tok-audio');
      expect(player.loaded.single, 'https://cdn.test/tts/1.mp3');
      // Đã xin sẵn hai đoạn kế (đầu hồi 2 và hồi 3) trong lúc đang phát.
      expect(repo.synthCalls.length, 3);
      expect(player.plays, 1);

      await ctl().togglePlay();
      expect(st().phase, PalmAudioPhase.paused);
      expect(player.pauses, 1);
      await ctl().togglePlay();
      expect(st().phase, PalmAudioPhase.playing);
      expect(player.plays, 2);
    });

    test('xuống nền khi đang phát: tạm dừng; xong rồi bấm phát tiếp', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      await ctl().pauseForBackground();
      expect(st().phase, PalmAudioPhase.paused);
      expect(player.pauses, 1);
      await ctl().togglePlay();
      expect(st().phase, PalmAudioPhase.playing);
    });

    test('xuống nền khi đang chờ giọng: nạp xong thì giữ tạm dừng', () async {
      await start(reading: palmUnlockedReading(audio: true));
      final hold = repo.holds['tts'] = Completer<void>();
      unawaited(ctl().togglePlay());
      await settle();
      expect(st().phase, PalmAudioPhase.loadingClip);
      await ctl().pauseForBackground();
      hold.complete();
      await settle();
      expect(st().phase, PalmAudioPhase.paused);
      expect(player.plays, 0);
      // Người dùng quay lại và bấm phát: nghe tiếp đoạn đã nạp.
      await ctl().togglePlay();
      expect(st().phase, PalmAudioPhase.playing);
      expect(player.plays, 1);
    });

    test('hết hồi: tự sang hồi kế; hết hồi cuối: finished', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      expect(st().index, 1);
      expect(st().phase, PalmAudioPhase.playing);
      // Hồi 2 dùng bản xin sẵn; xin thêm hồi 4 cho đủ hai đoạn phía trước.
      expect(repo.synthCalls.length, 4);

      await ctl().playTrack(st().tracks.length - 1);
      await settle();
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      expect(st().phase, PalmAudioPhase.finished);
      expect(st().nextIndex, isNull);
    });

    test(
      'hồi dài: đoạn đầu ngắn, đoạn sau xin sẵn rồi phát nối tiếp',
      () async {
        await start(
          reading: palmUnlockedReading(audio: true, firstChapterChars: 12000),
        );
        await ctl().togglePlay();
        await settle();
        // Đoạn đầu ngắn (phát ngay) + đã xin sẵn hai đoạn sau.
        expect(repo.synthCalls.length, 3);
        // Đoạn đang đọc xin bình thường, các đoạn tải trước xin ở chế độ nền.
        expect(repo.backgroundFlags, [false, true, true]);
        expect(repo.synthCalls[0].$1, lessThanOrEqualTo(palmTtsHeadSizes[0]));
        expect(repo.synthCalls[1].$1, greaterThan(repo.synthCalls[0].$1));
        expect(player.loaded.length, 1);

        player.statuses.add(PalmPlayerStatus.completed);
        await settle();
        // Vẫn ở hồi đầu, phát đoạn hai (không chờ thêm), xin thêm đoạn bốn.
        expect(st().index, 0);
        expect(st().phase, PalmAudioPhase.playing);
        expect(player.loaded.length, 2);
        expect(repo.synthCalls.length, 4);
      },
    );

    test('đoạn kế đã xin sẵn: chuyển đoạn không hiện vòng chờ', () async {
      await start(
        reading: palmUnlockedReading(audio: true, firstChapterChars: 12000),
      );
      await ctl().togglePlay();
      await settle();
      final phases = <PalmAudioPhase>[];
      container.listen(palmAudioProvider(_id), (_, n) => phases.add(n.phase));
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      expect(phases, isNot(contains(PalmAudioPhase.loadingClip)));
    });

    test('tải trước lỗi: im lặng, đến lúc phát thì xin lại', () async {
      await start(
        reading: palmUnlockedReading(audio: true, firstChapterChars: 12000),
      );
      await ctl().togglePlay();
      await settle();
      // Lần xin kế tiếp (tải trước đoạn ba, lúc đoạn hai bắt đầu phát) hỏng.
      repo.failures['tts'] = [PalmException.of(PalmErrorKind.offline)];
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      expect(st().phase, PalmAudioPhase.playing);
      expect(st().message, isNull);
      expect(player.loaded.length, 2);
      // Hết đoạn hai: đoạn ba chưa có sẵn nên xin lại và vẫn phát được.
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      expect(st().phase, PalmAudioPhase.playing);
      expect(player.loaded.length, 3);
    });

    test('tiến độ tính trên cả hồi, nối qua các đoạn', () async {
      await start(
        reading: palmUnlockedReading(audio: true, firstChapterChars: 12000),
      );
      await ctl().togglePlay();
      await settle();
      player.durations.add(const Duration(seconds: 30));
      player.positions.add(const Duration(seconds: 20));
      await settle();
      final first = ctl().progress.value;
      expect(first.position, const Duration(seconds: 20));
      // Tổng ước tính lớn hơn nhiều so với riêng đoạn đầu.
      expect(first.duration, greaterThan(const Duration(seconds: 60)));
      player.statuses.add(PalmPlayerStatus.completed);
      await settle();
      player.durations.add(const Duration(seconds: 60));
      player.positions.add(const Duration(seconds: 10));
      await settle();
      // 30s đoạn đầu + 10s đoạn hai.
      expect(ctl().progress.value.position, const Duration(seconds: 40));
    });

    test('hủy các lần xin thừa khi đổi giọng', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      final before = repo.synthCalls.length;
      await ctl().selectVoice('male_north');
      await settle();
      // Đoạn đang đọc và đoạn xin sẵn đều xin lại bằng giọng mới.
      expect(
        repo.synthCalls.skip(before).every((c) => c.$2 == 'male_north'),
        isTrue,
      );
      expect(repo.synthCalls.length, before + 3);
    });

    test('máy chủ báo chưa mở giọng đọc (403) → khóa kèm lời nhắn', () async {
      await start(reading: palmUnlockedReading(audio: true));
      repo.failures['tts'] = [PalmException.of(PalmErrorKind.audioLocked)];
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.locked);
      expect(st().message, contains('chưa được mở khóa'));
      expect(playersMade, 0);
    });

    test('mạng lỗi: báo lỗi, bấm lại thì thử lại', () async {
      await start(reading: palmUnlockedReading(audio: true));
      repo.failures['tts'] = [PalmException.of(PalmErrorKind.offline)];
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.error);
      expect(st().message, isNotEmpty);
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.playing);
    });

    test('file không nạp được: báo lỗi chứ không treo', () async {
      await start(reading: palmUnlockedReading(audio: true));
      player.loadError = StateError('hỏng');
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.error);
    });

    test('lấy danh sách giọng lỗi: báo lỗi, thử lại được', () async {
      repo = FakePalmRepository()
        ..detail = _detail(palmUnlockedReading(audio: true))
        ..failures['voices'] = [PalmException.of(PalmErrorKind.offline)];
      player = FakePalmAudioPlayer();
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
          palmAudioPlayerFactoryProvider.overrideWithValue(() => player),
        ],
      );
      addTearDown(container.dispose);
      await container.read(palmResultProvider(_id).future);
      container.listen(palmAudioProvider(_id), (_, _) {});
      await settle();
      expect(st().phase, PalmAudioPhase.error);
      await ctl().loadVoices();
      expect(st().phase, PalmAudioPhase.idle);
      expect(st().voices, isNotEmpty);
    });

    test('đổi giọng khi đang nghe: đọc lại hồi bằng giọng mới', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      await ctl().selectVoice('male_south');
      await settle();
      expect(repo.synthCalls.last.$2, 'male_south');
      expect(st().voice?.id, 'male_south');
      expect(st().phase, PalmAudioPhase.playing);
      expect(playersMade, 1);
    });

    test('bấm nhanh nhiều hồi liên tiếp: chỉ hồi cuối phát', () async {
      await start(reading: palmUnlockedReading(audio: true));
      unawaited(ctl().playTrack(1));
      unawaited(ctl().playTrack(2));
      final last = ctl().playTrack(3);
      await last;
      await settle();
      expect(st().index, 3);
      expect(st().phase, PalmAudioPhase.playing);
      expect(player.loaded.length, 1);
    });

    test('tốc độ: áp ngay và cho các đoạn sau', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      await ctl().setSpeed(1.5);
      expect(player.speeds.last, 1.5);
      await ctl().next();
      await settle();
      expect(player.speeds.last, 1.5);
      expect(st().speed, 1.5);
    });

    test('tua ±15 giây trong biên của đoạn', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      player.durations.add(const Duration(seconds: 100));
      player.positions.add(const Duration(seconds: 50));
      await settle();
      await ctl().skipForward();
      expect(player.seeks.last, const Duration(seconds: 65));
      player.positions.add(const Duration(seconds: 5));
      await settle();
      await ctl().skipBack();
      expect(player.seeks.last, Duration.zero);
      expect(ctl().progress.value.duration, const Duration(seconds: 100));
    });

    test('tiến độ nhỏ hơn 200ms không đánh thức giao diện', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      var ticks = 0;
      ctl().progress.addListener(() => ticks++);
      player.positions.add(const Duration(milliseconds: 100));
      player.positions.add(const Duration(milliseconds: 150));
      await settle();
      expect(ticks, 0);
      player.positions.add(const Duration(milliseconds: 400));
      await settle();
      expect(ticks, 1);
    });

    test('rời màn: giải phóng bộ phát', () async {
      await start(reading: palmUnlockedReading(audio: true));
      await ctl().togglePlay();
      await settle();
      container.dispose();
      await settle();
      expect(player.disposed, isTrue);
    });

    test('mở khóa ngay trong màn: khóa → sẵn sàng', () async {
      await start();
      expect(st().phase, PalmAudioPhase.locked);
      container
          .read(palmResultProvider(_id).notifier)
          .applyReading(palmUnlockedReading(audio: true));
      await settle();
      expect(st().phase, PalmAudioPhase.idle);
      await ctl().togglePlay();
      await settle();
      expect(st().phase, PalmAudioPhase.playing);
    });
  });

  group('PalmAudioPage', () {
    Future<(FakePalmRepository, FakePalmAudioPlayer)> pump(
      WidgetTester tester, {
      PalmReading? reading,
    }) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(HeritageArt.preload);
      final repo = FakePalmRepository();
      if (reading != null) repo.detail = _detail(reading);
      final player = FakePalmAudioPlayer();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => FakePalmAuth(palmTestUser)),
          palmRepositoryProvider.overrideWithValue(repo),
          palmAudioPlayerFactoryProvider.overrideWithValue(() => player),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(palmResultProvider(_id).future),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: PalmAudioPage(scanId: _id)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return (repo, player);
    }

    testWidgets('hiện tiêu đề hồi, giọng đọc và danh sách', (tester) async {
      await pump(tester, reading: palmUnlockedReading(audio: true));
      expect(find.text('TUỆ CHỈ AUDIO · ĐỌC TRẦM ẤM'), findsOneWidget);
      expect(find.textContaining('HỒI 1 / '), findsOneWidget);
      expect(find.textContaining('Nữ Hà Nội'), findsOneWidget);
      expect(find.text('DANH SÁCH CÁC HỒI'), findsOneWidget);
      expect(find.text('0.8x'), findsOneWidget);
      expect(find.text('1.25x'), findsOneWidget);
    });

    testWidgets('bấm phát rồi tạm dừng', (tester) async {
      final (repo, player) = await pump(
        tester,
        reading: palmUnlockedReading(audio: true),
      );
      await tester.tap(find.bySemanticsLabel('Phát'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(repo.synthCalls, isNotEmpty);
      expect(player.plays, 1);
      expect(find.bySemanticsLabel('Tạm dừng'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Tạm dừng'));
      await tester.pump();
      expect(player.pauses, 1);
    });

    testWidgets('app xuống nền: tự tạm dừng; chỉ bị che tạm thì vẫn phát', (
      tester,
    ) async {
      final (_, player) = await pump(
        tester,
        reading: palmUnlockedReading(audio: true),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PalmAudioPage)),
      );
      await tester.tap(find.bySemanticsLabel('Phát'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        container.read(palmAudioProvider(_id)).phase,
        PalmAudioPhase.playing,
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(player.pauses, 0);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(player.pauses, 1);
      expect(
        container.read(palmAudioProvider(_id)).phase,
        PalmAudioPhase.paused,
      );

      // Quay lại app: không tự phát, người dùng bấm phát để nghe tiếp.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        container.read(palmAudioProvider(_id)).phase,
        PalmAudioPhase.paused,
      );
      expect(player.plays, 1);
    });

    testWidgets('chờ tạo giọng: báo trạng thái, chờ lâu thì đổi lời', (
      tester,
    ) async {
      final (repo, player) = await pump(
        tester,
        reading: palmUnlockedReading(audio: true),
      );
      final hold = repo.holds['tts'] = Completer<void>();
      await tester.tap(find.bySemanticsLabel('Phát'));
      await tester.pump();
      expect(find.text('Đang tạo giọng đọc…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      expect(find.textContaining('cần thêm chút thời gian'), findsOneWidget);
      hold.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('Đang tạo giọng'), findsNothing);
      expect(player.plays, 1);
    });

    testWidgets('đổi giọng qua bảng chọn', (tester) async {
      final (repo, _) = await pump(
        tester,
        reading: palmUnlockedReading(audio: true),
      );
      await tester.tap(find.textContaining('Nữ Hà Nội'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Giọng Đọc AI Tuệ Chỉ'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Nam Sài Gòn'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.bySemanticsLabel('Phát'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(repo.synthCalls.first.$2, 'male_south');
    });

    testWidgets('chưa mở khóa: hiện thẻ khóa và không phát được', (
      tester,
    ) async {
      final (repo, _) = await pump(tester);
      expect(find.text('Giọng đọc chưa được mở khóa'), findsOneWidget);
      expect(find.text('MỞ KHÓA TRỌN BỘ'), findsOneWidget);
      expect(find.text('CHIA SẺ ĐỂ MỞ KHÓA'), findsOneWidget);
      // Chưa mở khóa: không có nút phát/tua/tốc độ để bấm nhầm.
      expect(find.bySemanticsLabel('Phát'), findsNothing);
      expect(find.text('1.0x'), findsNothing);
      expect(repo.synthCalls, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });
}
