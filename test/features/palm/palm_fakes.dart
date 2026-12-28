import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:dio/dio.dart';
import 'package:tuvicuatoi/core/network/v1_session.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_audio_player.dart';
import 'package:tuvicuatoi/features/palm/data/palm_camera.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_audio.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_billing.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_coupon.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_mole.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_scan.dart';

class FakePalmAuth extends AuthController {
  FakePalmAuth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

const palmTestUser = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Nguyễn Hoàng Tùng',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  gender: 'Nam',
  birthDate: '2004-08-23',
);

const palmTestUserNoProfile = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Chưa Khai',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
);

Map<String, dynamic> palmFixture(String name) =>
    jsonDecode(File('test/fixtures/palm/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// Bộ chọn ảnh giả: trả đường dẫn đặt sẵn.
class FakePalmPicker implements PalmPhotoPicker {
  String? result;

  @override
  Future<String?> pick(PalmPhotoSource source) async => result;
}

/// Kho chỉ tay giả: ghi lại lời gọi, cho giữ/lỗi từng bước để thử thời điểm.
class FakePalmRepository extends PalmRepository {
  FakePalmRepository() : super(Dio(), V1Session(Dio()));

  final calls = <String>[];
  final profiles = <PalmProfile>[];

  /// Lỗi sẽ ném (lần lượt) ở bước có tên `upload` / `analyze` / `interpret`.
  final failures = <String, List<Object>>{};

  /// Giữ một bước cho đến khi hoàn tất completer.
  final holds = <String, Completer<void>>{};

  /// Danh sách trả về cho `history` (toàn bộ; phân trang theo limit/offset).
  List<PalmScanSummary> historyItems = [];

  /// Số lần gọi `history` (tách khỏi `calls` để không lẫn với luồng quét).
  int historyCalls = 0;

  /// Các lần quét đã mở khóa; `scan` / `products` / `quote` đọc từ đây.
  final unlockedScans = <String>{};

  /// Số dư Xu giả của ví.
  int coinBalance = 5000;

  /// Giá gói mở khóa (Xu) trong báo giá.
  int unlockCost = 1950;

  /// Các lần gọi `checkout`: (sku, expectedCost).
  final checkouts = <(String, int)>[];

  /// Mã dùng trong từng lần `checkout` (null nếu không có mã).
  final checkoutCoupons = <String?>[];

  /// Mã ưu đãi hợp lệ → số Xu được giảm. Mã khác bị máy chủ giả từ chối.
  final coupons = <String, int>{};

  /// Các mã đã được hỏi qua `quote` (không tính lần báo giá không mã).
  final quotedCoupons = <String>[];

  /// Danh sách mã gợi ý trả về cho `vouchers`.
  List<PalmVoucher> voucherList = [];

  /// Mã các lần quét đã bị xóa.
  final deleted = <String>[];

  /// Chi tiết trả về cho `scan` (mặc định: lần quét có đủ phân tích + luận giải).
  PalmScanDetail? detail;

  PalmUpload uploadResult = const PalmUpload(
    scanId: 'scan-1',
    isValidPalm: true,
    detectedHand: PalmHand.left,
  );

  Future<T> _step<T>(String name, T value, CancelToken? token) async {
    calls.add(name);
    final hold = holds[name];
    if (hold != null) await hold.future;
    if (token?.isCancelled ?? false) {
      throw PalmException.of(PalmErrorKind.cancelled);
    }
    final queue = failures[name];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    return value;
  }

  @override
  Future<PalmUpload> upload(String filePath, {CancelToken? cancelToken}) =>
      _step('upload', uploadResult, cancelToken);

  @override
  Future<PalmAnalysis> analyze(
    String scanId,
    PalmProfile profile, {
    CancelToken? cancelToken,
  }) {
    profiles.add(profile);
    return _step(
      'analyze',
      PalmAnalysis.fromJson(palmFixture('analyze_sample')),
      cancelToken,
    );
  }

  @override
  Future<PalmHistoryPage> history({
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  }) async {
    historyCalls++;
    final hold = holds['history'];
    if (hold != null) await hold.future;
    final queue = failures['history'];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    final end = (offset + limit).clamp(0, historyItems.length);
    return PalmHistoryPage(
      items: historyItems.sublist(offset.clamp(0, end), end),
      total: historyItems.length,
      offset: offset,
    );
  }

  @override
  Future<PalmScanSummary> rename(String scanId, String title) async {
    calls.add('rename');
    final queue = failures['rename'];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    final old = historyItems.firstWhere((s) => s.scanId == scanId);
    return old.copyWith(title: title);
  }

  @override
  Future<int> deleteAll() async {
    calls.add('deleteAll');
    final queue = failures['deleteAll'];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    final count = historyItems.length;
    historyItems = [];
    return count;
  }

  /// Các lần phân tích nốt ruồi: (số nốt, tay, giới tính).
  final moleCalls = <(int, PalmHand?, PalmGender?)>[];

  /// Số lần xoá nốt ruồi.
  int moleClears = 0;

  /// Phần luận giải bị khóa trong kết quả nốt ruồi trả về.
  bool moleLocked = false;

  @override
  Future<PalmMoleAnalysis> analyzeMoles(
    String scanId,
    List<PalmMolePin> pins, {
    PalmHand? hand,
    PalmGender? gender,
    CancelToken? cancelToken,
  }) {
    moleCalls.add((pins.length, hand, gender));
    return _step(
      'moles',
      palmMoleAnalysis(pins, locked: moleLocked, hand: hand),
      cancelToken,
    );
  }

  @override
  Future<void> clearMoles(String scanId) async {
    final queue = failures['clearMoles'];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    moleClears++;
  }

  /// Giọng đọc giả (4 giọng như máy chủ).
  List<PalmVoice> voiceList = [
    for (final (id, name) in [
      ('female_north', 'Nữ Hà Nội'),
      ('female_south', 'Nữ Sài Gòn'),
      ('male_north', 'Nam Hà Nội'),
      ('male_south', 'Nam Sài Gòn'),
    ])
      PalmVoice(
        id: id,
        name: name,
        artist: 'Nghệ sĩ',
        accent: 'Giọng chuẩn',
        description: '',
        region: '',
        badge: '🌸',
      ),
  ];

  /// Các lần xin giọng: (độ dài văn bản, mã giọng, mã mở khóa).
  final synthCalls = <(int, String, String?)>[];

  /// Cờ `background` của từng lần xin giọng (cùng thứ tự [synthCalls]).
  final backgroundFlags = <bool>[];

  /// Số đoạn trả về cho mỗi lần xin giọng (để thử nối nhiều đoạn).
  int clipCounter = 0;

  @override
  Future<List<PalmVoice>> voices({
    String locale = 'vi',
    CancelToken? cancelToken,
  }) => _step('voices', voiceList, cancelToken);

  @override
  Future<PalmTtsClip> synthesize({
    required String text,
    required String voiceId,
    required String scanId,
    required String? unlockToken,
    String locale = 'vi',
    bool background = false,
    CancelToken? cancelToken,
  }) {
    synthCalls.add((text.length, voiceId, unlockToken));
    backgroundFlags.add(background);
    clipCounter++;
    return _step(
      'tts',
      PalmTtsClip(
        audioUrl: 'https://cdn.test/tts/$clipCounter.mp3',
        voiceId: voiceId,
        cached: false,
        segmentIndex: 0,
        totalSegments: 1,
      ),
      cancelToken,
    );
  }

  @override
  Future<List<PalmProduct>> products(
    String scanId, {
    CancelToken? cancelToken,
  }) => _step('products', [
    for (final (sku, name, coins, pdf) in [
      ('UNLOCK_SCAN', 'Gói Mở Khóa', 1950, false),
      ('ROYAL_BUNDLE', 'Trọn Gói Ngự Thư', 2950, true),
    ])
      PalmProduct(
        skuCode: sku,
        name: name,
        description: '',
        priceVnd: coins * 20,
        coinCost: coins,
        includesRoyalPdf: pdf,
        includesAvatarFrames: true,
        isAlreadyUnlocked: unlockedScans.contains(scanId),
      ),
  ], cancelToken);

  @override
  Future<PalmCoinQuote> quote(
    String scanId,
    String skuCode, {
    String? couponCode,
    CancelToken? cancelToken,
  }) async {
    if (couponCode != null) quotedCoupons.add(couponCode);
    final discount = couponCode == null ? 0 : coupons[couponCode] ?? 0;
    final result = await _step(
      'quote',
      PalmCoinQuote(
        skuCode: skuCode,
        subtotalCoins: unlockCost,
        discountCoins: discount,
        totalCoins: unlockCost - discount,
        balance: coinBalance,
        alreadyUnlocked: unlockedScans.contains(scanId),
      ),
      cancelToken,
    );
    if (couponCode != null && !coupons.containsKey(couponCode)) {
      throw PalmException.of(PalmErrorKind.invalidCoupon);
    }
    return result;
  }

  @override
  Future<List<PalmVoucher>> vouchers({CancelToken? cancelToken}) =>
      _step('vouchers', voucherList, cancelToken);

  @override
  Future<PalmCheckout> checkout(
    String scanId,
    String skuCode, {
    required int expectedCost,
    String? couponCode,
  }) async {
    checkouts.add((skuCode, expectedCost));
    checkoutCoupons.add(couponCode);
    final result = await _step('checkout', null, null);
    assert(result == null);
    coinBalance -= expectedCost;
    unlockedScans.add(scanId);
    return PalmCheckout(
      success: true,
      balance: coinBalance,
      isUnlockedFull: true,
      hasRoyalPdf: false,
      reading: palmUnlockedReading(),
    );
  }

  @override
  Future<PalmScanDetail> scan(String scanId, {CancelToken? cancelToken}) =>
      _step(
        'scan',
        detail ??
            PalmScanDetail(
              summary: historyItems.any((h) => h.scanId == scanId)
                  ? historyItems.firstWhere((h) => h.scanId == scanId)
                  : PalmScanSummary.fromJson({
                      'scan_id': scanId,
                      'title_label': 'Bản Luận Giải Chỉ Tay',
                      'detected_hand': 'left',
                      'gender': 'male',
                    }),
              analysis: PalmAnalysis.fromJson(palmFixture('analyze_sample')),
              reading: unlockedScans.contains(scanId)
                  ? palmUnlockedReading()
                  : PalmReading.fromJson(
                      palmFixture('interpret_locked_sample'),
                    ),
            ),
        cancelToken,
      );

  @override
  Future<void> delete(String scanId) async {
    calls.add('delete');
    final hold = holds['delete'];
    if (hold != null) await hold.future;
    final queue = failures['delete'];
    if (queue != null && queue.isNotEmpty) throw queue.removeAt(0);
    deleted.add(scanId);
    historyItems = [
      for (final s in historyItems)
        if (s.scanId != scanId) s,
    ];
  }

  @override
  Future<PalmReading> interpret(
    String scanId,
    PalmProfile profile, {
    CancelToken? cancelToken,
  }) {
    profiles.add(profile);
    return _step(
      'interpret',
      PalmReading.fromJson(palmFixture('interpret_locked_sample')),
      cancelToken,
    );
  }
}

/// Tạo ảnh PNG hợp lệ [width]×[height] (xám đặc) để thử đọc kích thước thật.
List<int> palmTestPng(int width, int height) {
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    raw.addByte(0); // bộ lọc "none" của mỗi dòng
    raw.add(List.filled(width, 128));
  }
  final crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });
  int crc(List<int> data) {
    var c = 0xFFFFFFFF;
    for (final b in data) {
      c = crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
    }
    return c ^ 0xFFFFFFFF;
  }

  List<int> be32(int v) =>
      [v >> 24, v >> 16, v >> 8, v].map((e) => e & 0xFF).toList();
  List<int> chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    return [...be32(data.length), ...body, ...be32(crc(body))];
  }

  return [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
    ...chunk('IHDR', [...be32(width), ...be32(height), 8, 0, 0, 0, 0]),
    ...chunk('IDAT', ZLibEncoder().convert(raw.toBytes())),
    ...chunk('IEND', const []),
  ];
}

/// Phiên camera giả: ghi lại lời gọi, "chụp" ra một tệp thật trong [directory].
class FakeCameraSession implements PalmCameraSession {
  FakeCameraSession(this.directory, {this.torchWorks = true});

  final Directory directory;
  final bool torchWorks;
  bool disposed = false;
  bool torchOn = false;
  int shots = 0;
  Object? captureError;
  final focusCalls = <Offset>[];

  @override
  double get aspectRatio => 3 / 4;

  @override
  Widget buildPreview() => const DecoratedBox(
    key: ValueKey('fake-preview'),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6B7A8F), Color(0xFF2B3340)],
      ),
    ),
  );

  @override
  Future<String> capture() async {
    if (captureError != null) throw captureError!;
    shots++;
    final file = File('${directory.path}/shot_$shots.jpg')
      ..writeAsBytesSync([1, 2, 3, 4]);
    return file.path;
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    if (!torchWorks) return false;
    torchOn = on;
    return true;
  }

  @override
  Future<void> focusAt(Offset point) async => focusCalls.add(point);

  @override
  Future<void> dispose() async => disposed = true;
}

/// Cửa camera giả.
class FakeCameraGateway implements PalmCameraGateway {
  FakeCameraGateway(this.directory);

  final Directory directory;
  Set<PalmLens> available = {PalmLens.back, PalmLens.front};
  PalmCameraFailure? openFailure;
  Completer<void>? holdOpen;
  bool torchWorks = true;
  final sessions = <FakeCameraSession>[];
  final opened = <PalmLens>[];

  FakeCameraSession? get last => sessions.isEmpty ? null : sessions.last;

  @override
  Future<Set<PalmLens>> lenses() async => available;

  @override
  Future<PalmCameraSession> open(PalmLens lens) async {
    opened.add(lens);
    if (holdOpen != null) await holdOpen!.future;
    if (openFailure != null) throw PalmCameraException(openFailure!);
    final session = FakeCameraSession(directory, torchWorks: torchWorks);
    sessions.add(session);
    return session;
  }
}

/// Một lần quét trong lịch sử, đủ trường để thử thẻ danh sách.
PalmScanSummary palmSummary(
  String id, {
  String title = 'Bản Luận Giải Chỉ Tay',
  bool hasReading = true,
  bool unlockedFull = false,
  String hand = 'left',
  String gender = 'MALE',
  String createdAt = '2026-12-25T02:05:00Z',
}) => PalmScanSummary.fromJson({
  'scan_id': id,
  'title_label': title,
  'detected_hand': hand,
  'gender': gender,
  'has_interpretation': hasReading,
  'is_unlocked_full': unlockedFull,
  'overall_confidence': 0.96,
  'created_at': createdAt,
});

/// Bài luận giải đã mở khóa đủ: lấy bản khóa rồi đưa các hồi khóa thành hồi mở.
PalmReading palmUnlockedReading({bool audio = false, int? firstChapterChars}) {
  final json = palmFixture('interpret_locked_sample');
  if (audio) {
    json['is_audio_unlocked'] = true;
    json['audio_unlock_token'] = 'tok-audio';
  }
  json['is_unlocked_full'] = true;
  json['unlocked_themes'] = ['personality', 'career', 'love', 'future_health'];
  final themes = Map<String, dynamic>.from(json['thematic_readings'] as Map);
  for (final key in themes.keys) {
    final theme = Map<String, dynamic>.from(themes[key] as Map);
    final chapters = Map<String, dynamic>.from(theme['chapters'] as Map);
    final headings = List<String>.from(
      theme['locked_chapter_headings'] as List? ?? const [],
    );
    var number = chapters.length;
    for (final heading in headings) {
      number++;
      final title = heading.replaceFirst(RegExp(r'^\d+\s*[.)]\s*'), '');
      chapters['chapter_$number'] = '$number. $title\n\nNội dung hồi $number.';
    }
    theme['chapters'] = chapters;
    theme['locked_chapter_headings'] = <String>[];
    theme['is_locked'] = false;
    themes[key] = theme;
  }
  if (firstChapterChars != null) {
    final theme = Map<String, dynamic>.from(themes['personality'] as Map);
    final chapters = Map<String, dynamic>.from(theme['chapters'] as Map);
    final key = chapters.keys.first;
    chapters[key] =
        '1. Hồi dài\n\n${List.filled(firstChapterChars ~/ 20, 'Câu văn khá dài. ').join()}';
    theme['chapters'] = chapters;
    themes['personality'] = theme;
  }
  json['thematic_readings'] = themes;
  return PalmReading.fromJson(json);
}

/// Bộ phát giả: ghi lại thao tác, phát sự kiện theo ý bài thử.
class FakePalmAudioPlayer implements PalmAudioPlayer {
  final positions = StreamController<Duration>.broadcast();
  final durations = StreamController<Duration?>.broadcast();
  final statuses = StreamController<PalmPlayerStatus>.broadcast();

  final loaded = <String>[];
  final seeks = <Duration>[];
  final speeds = <double>[];
  int plays = 0;
  int pauses = 0;
  int stops = 0;
  bool disposed = false;

  /// Lỗi khi nạp file (mô phỏng mạng hỏng).
  Object? loadError;

  @override
  Stream<Duration> get positionStream => positions.stream;
  @override
  Stream<Duration?> get durationStream => durations.stream;
  @override
  Stream<PalmPlayerStatus> get statusStream => statuses.stream;

  @override
  Future<void> load(String url) async {
    if (loadError != null) throw loadError!;
    loaded.add(url);
  }

  @override
  Future<void> play() async => plays++;
  @override
  Future<void> pause() async => pauses++;
  @override
  Future<void> seek(Duration position) async => seeks.add(position);
  @override
  Future<void> setSpeed(double speed) async => speeds.add(speed);
  @override
  Future<void> stop() async => stops++;
  @override
  Future<void> dispose() async {
    disposed = true;
    await positions.close();
    await durations.close();
    await statuses.close();
  }
}

/// Luận giải nốt ruồi giả dựng từ các ghim ([locked]: chỉ có phần tóm tắt).
PalmMoleAnalysis palmMoleAnalysis(
  List<PalmMolePin> pins, {
  bool locked = false,
  PalmHand? hand,
}) => PalmMoleAnalysis.tryParse({
  'mole_count': pins.length,
  'hand_side': (hand ?? PalmHand.left).apiValue,
  'is_unlocked_all': !locked,
  'overall_synthesis': 'Tổng quan các nốt ruồi.',
  'holistic_narrative': 'Nhận định chung về bàn tay.',
  'medical_disclaimer_plain': 'Chỉ mang tính tham khảo.',
  'items': [
    for (final (i, p) in pins.indexed)
      {
        'index': i + 1,
        'mole_id': p.id,
        'x': p.x,
        'y': p.y,
        'tone_id': p.tone.apiValue,
        'elevation': p.elevation.apiValue,
        'size': p.size.apiValue,
        'fist_hidden': p.hidden.apiValue,
        'zone_name': 'Gò số ${i + 1}',
        'classic_title': 'Tên cổ ${i + 1}',
        'badge_label': i.isEven ? 'Cát' : 'Cần lưu ý',
        'auspicious_tier': i.isEven ? 'cat' : 'caution',
        'summary_short': 'Tóm tắt nốt ${i + 1}.',
        'explanation_plain': locked ? '' : 'Ý nghĩa nốt ${i + 1}.',
        'character_insight': locked ? '' : 'Tính cách nốt ${i + 1}.',
        'strengths': ['Điểm mạnh'],
        'is_locked': locked,
      },
  ],
})!;
