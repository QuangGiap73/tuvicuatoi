import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/data/kinh_dich_repository.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast_request.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_entitlement.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_error.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_hexagram_detail.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_interpretation.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_reading.dart';

import 'kd_fixtures.dart';

/// Đồng xu theo kịch bản: mỗi phần tử là một mặt (true = Dương). Hết kịch bản
/// thì lặp lại từ đầu.
class ScriptedRandom implements Random {
  ScriptedRandom(this.faces);

  final List<bool> faces;
  int _i = 0;

  @override
  bool nextBool() => faces[_i++ % faces.length];

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;
}

KdEntitlement fakeEntitlement({
  int coins = 1000,
  int packCredits = 0,
  KdChargeSource source = KdChargeSource.coins,
  bool authenticated = true,
}) => KdEntitlement(
  authenticated: authenticated,
  readingCost: 250,
  pack5Cost: 1000,
  pack5Credits: 5,
  coinBalance: coins,
  packCredits: packCredits,
  nextInterpretCost: source == KdChargeSource.coins ? 250 : 0,
  nextChargeSource: source,
);

/// Bộ giả của repository: không bao giờ chạm mạng hay trừ Xu thật. Đếm số lần
/// gọi từng API và cho cấu hình kết quả / lỗi / thời điểm hoàn tất.
class FakeKdRepo extends KinhDichRepository {
  FakeKdRepo() : super(Dio());

  // — cast —
  final castRequests = <KdCastRequest>[];
  KdException? castError;

  /// Khi đặt, `cast` chờ đến khi hoàn tất (để thử bấm đúp lúc đang chạy).
  Future<void>? castGate;

  // — quyền lợi / luận giải / combo —
  KdEntitlement entitlementValue = fakeEntitlement();
  int entitlementCalls = 0;
  KdException? entitlementError;

  final interpretRequests = <KdInterpretRequest>[];
  KdException? interpretError;
  Future<void>? interpretGate;
  String interpretText = '## Tổng quan\nQuẻ cho thấy **thời cơ** đang tới.';

  int purchaseCalls = 0;
  KdException? purchaseError;

  // — sổ quẻ —
  final saveRequests = <KdSaveRequest>[];
  KdException? saveError;
  int _saved = 0;

  /// Các lá quẻ đang có trong sổ giả (đã sắp mới → cũ).
  final journal = <KdReadingSummary>[];
  final readingDetails = <String, KdReadingDetail>{};
  final readingsCalls =
      <({String? domain, String? method, String? query, int page})>[];
  KdException? readingsError;
  Future<void>? readingsGate;
  final openedIds = <String>[];
  KdException? openError;
  Future<void>? openGate;
  final deletedIds = <String>[];
  KdException? deleteError;

  @override
  Future<KdCast> cast(KdCastRequest request, {CancelToken? cancelToken}) async {
    castRequests.add(request);
    if (castGate != null) await castGate;
    final error = castError;
    if (error != null) throw error;
    return KdCast.fromBody(kdFixture('cast_one_moving'));
  }

  // — thư viện 64 quẻ —
  int hexagramsCalls = 0;
  KdException? hexagramsError;
  final detailCalls = <int>[];
  KdException? detailError;

  @override
  Future<List<KdHexagram>> hexagrams({CancelToken? cancelToken}) async {
    hexagramsCalls++;
    final error = hexagramsError;
    if (error != null) throw error;
    return kdLibrary().all;
  }

  /// Chỉ có mẫu thật của quẻ 14 (Hỏa Thiên Đại Hữu) và quẻ 1.
  @override
  Future<KdHexagramDetail> hexagram(int id, {CancelToken? cancelToken}) async {
    detailCalls.add(id);
    final error = detailError;
    if (error != null) throw error;
    final fixture = switch (id) {
      1 => 'hexagram_1',
      14 => 'hexagram_14',
      _ => throw KdException.of(KdErrorKind.notFound),
    };
    return KdHexagramDetail.fromJson(
      Map<String, dynamic>.from(kdFixture(fixture)['data'] as Map),
    );
  }

  @override
  Future<KdEntitlement> entitlement({CancelToken? cancelToken}) async {
    entitlementCalls++;
    final error = entitlementError;
    if (error != null) throw error;
    return entitlementValue;
  }

  @override
  Future<KdInterpretation> interpret(
    KdInterpretRequest request, {
    CancelToken? cancelToken,
  }) async {
    interpretRequests.add(request);
    if (interpretGate != null) await interpretGate;
    final error = interpretError;
    if (error != null) throw error;
    final before = entitlementValue;
    final paid = before.nextChargeSource == KdChargeSource.coins;
    final after = fakeEntitlement(
      coins: paid ? before.coinBalance - 250 : before.coinBalance,
      packCredits: before.nextChargeSource == KdChargeSource.packCredit
          ? before.packCredits - 1
          : before.packCredits,
      source: before.nextChargeSource,
    );
    entitlementValue = after;
    return KdInterpretation(
      text: interpretText,
      billing: after,
      domainLabel: request.domain.label,
      coinCost: paid ? 250 : 0,
      chargeSource: before.nextChargeSource,
    );
  }

  @override
  Future<KdEntitlement> purchasePack5({CancelToken? cancelToken}) async {
    purchaseCalls++;
    final error = purchaseError;
    if (error != null) throw error;
    final before = entitlementValue;
    entitlementValue = fakeEntitlement(
      coins: before.coinBalance - 1000,
      packCredits: before.packCredits + 5,
      source: KdChargeSource.packCredit,
    );
    return entitlementValue;
  }

  @override
  Future<KdReadingPage> readings({
    String? domain,
    String? method,
    String? query,
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) async {
    readingsCalls.add((
      domain: domain,
      method: method,
      query: query,
      page: page,
    ));
    if (readingsGate != null) await readingsGate;
    final error = readingsError;
    if (error != null) throw error;
    final q = (query ?? '').trim().toLowerCase();
    final matched = [
      for (final r in journal)
        if ((domain == null || r.domain?.api == domain) &&
            (method == null || r.method.api == method) &&
            (q.isEmpty || r.question.toLowerCase().contains(q)))
          r,
    ];
    final from = (page - 1) * pageSize;
    final slice = from >= matched.length
        ? <KdReadingSummary>[]
        : matched.sublist(from, (from + pageSize).clamp(0, matched.length));
    Map<String, int> count(String Function(KdReadingSummary) key) {
      final out = <String, int>{};
      for (final r in journal) {
        out.update(key(r), (v) => v + 1, ifAbsent: () => 1);
      }
      return out;
    }

    return KdReadingPage(
      items: slice,
      total: matched.length,
      totalAll: journal.length,
      page: page,
      pageSize: pageSize,
      countsByDomain: count((r) => r.domain?.api ?? 'tong_quat'),
      countsByMethod: count((r) => r.method.api),
    );
  }

  @override
  Future<KdReadingDetail> reading(String id, {CancelToken? cancelToken}) async {
    openedIds.add(id);
    if (openGate != null) await openGate;
    final error = openError;
    if (error != null) throw error;
    final detail = readingDetails[id];
    if (detail == null) throw KdException.of(KdErrorKind.notFound);
    return detail;
  }

  @override
  Future<void> deleteReading(String id, {CancelToken? cancelToken}) async {
    deletedIds.add(id);
    final error = deleteError;
    if (error != null) throw error;
    journal.removeWhere((r) => r.id == id);
  }

  @override
  Future<String> saveReading(
    KdSaveRequest request, {
    CancelToken? cancelToken,
  }) async {
    saveRequests.add(request);
    final error = saveError;
    if (error != null) throw error;
    return request.id ?? 'saved-${++_saved}';
  }
}

/// Một dòng trong sổ giả.
KdReadingSummary fakeReading(
  String id, {
  String question = 'Có nên nhận việc mới?',
  String ben = 'Hỏa Thiên Đại Hữu',
  String bian = 'Hỏa Trạch Khuê',
  List<int> lines = const [7, 7, 9, 7, 8, 7],
  bool interpreted = false,
  KdDomain? domain,
  KdMethod method = KdMethod.threeCoins,
  String castAtDisplay = '14/03 ÂL · 01/05/2026',
  bool withDate = true,
}) => KdReadingSummary(
  id: id,
  question: question,
  method: method,
  lines: lines,
  benHexagramId: 14,
  benHexagramName: ben,
  bianHexagramId: bian.isEmpty ? 14 : 38,
  bianHexagramName: bian,
  domain: domain,
  domainLabel: domain?.label ?? '',
  hasInterpretation: interpreted,
  castAt: withDate ? DateTime.utc(2026, 3, 1, 2, 30) : null,
  castAtDisplay: castAtDisplay,
);

/// Chi tiết đầy đủ của một lá quẻ trong sổ giả (lá quẻ gốc là `cast_one_moving`).
KdReadingDetail fakeReadingDetail(
  KdReadingSummary summary, {
  String interpretation = '',
}) => KdReadingDetail(
  summary: summary,
  interpretation: interpretation,
  cast: KdCast.fromBody(kdFixture('cast_one_moving')),
);

/// Kiểm tra trợ năng theo bộ quy chuẩn của Flutter: mọi mục chạm được có vùng
/// chạm tối thiểu 48×48 (Android) và có nhãn đọc màn hình. Gọi sau khi gọi
/// `tester.ensureSemantics()`.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}
