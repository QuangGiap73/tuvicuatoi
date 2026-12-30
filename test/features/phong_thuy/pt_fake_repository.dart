import 'dart:async';

import 'package:dio/dio.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_advice.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_analysis.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_entitlement.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';

import 'pt_fixtures.dart';

/// Bộ giả của repository: KHÔNG chạm mạng. `analyze` trả mẫu thật đã thu
/// ([fixture], mặc định `analyze_full`), ghi lại từng thông số đã gửi; có thể
/// giả lỗi hoặc chờ.
class FakePtRepository extends PhongThuyRepository {
  FakePtRepository({this.fixture = 'analyze_full'}) : super(Dio());

  final String fixture;

  final requests = <PtAnalyzeRequest>[];

  /// Số lần gọi tới sẽ lỗi (rồi thành công).
  int failures = 0;
  PtErrorKind failKind = PtErrorKind.offline;

  /// Nếu có, mỗi lần gọi chờ Completer này (để kiểm tra trạng thái đang tải).
  Completer<void>? gate;

  int get calls => requests.length;

  @override
  Future<PtEntitlement> entitlement({CancelToken? cancelToken}) async =>
      PtEntitlement.fromJson(
        Map<String, dynamic>.from(
          ptFixtureMap('entitlement_guest')['data'] as Map,
        ),
      );

  @override
  Future<PtAnalysis> analyze(
    PtAnalyzeRequest request, {
    CancelToken? cancelToken,
  }) async {
    requests.add(request);
    if (gate != null) await gate!.future;
    if (failures > 0) {
      failures--;
      throw PtException.of(failKind);
    }
    return PtAnalysis.fromJson(
      Map<String, dynamic>.from(ptAnalyzeResponse(fixture)['data'] as Map),
    );
  }
}

/// Bộ giả cho phần Tư Vấn: số dư, bài tư vấn và combo đều dựng tại chỗ,
/// **không có lệnh trả phí nào ra mạng**.
class FakePtWalletRepository extends FakePtRepository {
  int balance = 1000;
  int packCredits = 0;
  bool authenticated = true;

  int entitlementCalls = 0;
  int packCalls = 0;
  final adviceRequests = <PtAdviseRequest>[];

  /// Lỗi ném ra cho lần tư vấn / mua combo kế tiếp (rồi bỏ).
  PtException? adviseError;
  PtException? packError;
  Completer<void>? adviseGate;

  String adviceText =
      '1. Tổng quan ngôi nhà: Nhà thoáng, nên giữ cửa chính gọn.\n\n'
      '2. Góc nên tận dụng: Góc Đông Nam đón sáng tốt.';

  Map<String, Object?> _wallet() {
    final cost = packCredits > 0 ? 0 : 300;
    return {
      'authenticated': authenticated,
      'adviseCost': 300,
      'pack5Cost': 1200,
      'pack5Credits': 5,
      'coinBalance': authenticated ? balance : 0,
      'packCredits': packCredits,
      'nextAdviseCost': authenticated ? cost : 300,
      'nextChargeSource': !authenticated
          ? 'login_required'
          : packCredits > 0
          ? 'pack_credit'
          : 'coins',
    };
  }

  @override
  Future<PtEntitlement> entitlement({CancelToken? cancelToken}) async {
    entitlementCalls++;
    return PtEntitlement.fromJson(_wallet());
  }

  @override
  Future<PtAdvice> advise(
    PtAdviseRequest request, {
    CancelToken? cancelToken,
  }) async {
    adviceRequests.add(request);
    if (adviseGate != null) await adviseGate!.future;
    final error = adviseError;
    if (error != null) {
      adviseError = null;
      throw error;
    }
    final usePack = packCredits > 0;
    if (usePack) {
      packCredits--;
    } else {
      balance -= 300;
    }
    return PtAdvice.fromJson({
      'advice_for_homeowner': adviceText,
      'mode': 'ai',
      'coinCost': usePack ? 0 : 300,
      'chargeSource': usePack ? 'pack_credit' : 'coins',
      'billing': _wallet(),
    });
  }

  @override
  Future<PtEntitlement> purchasePack5({CancelToken? cancelToken}) async {
    packCalls++;
    final error = packError;
    if (error != null) {
      packError = null;
      throw error;
    }
    balance -= 1200;
    packCredits += 5;
    return PtEntitlement.fromJson(_wallet());
  }
}

/// Cổng chờ mới cho [FakePtRepository.gate].
Completer<void> newGate() => Completer<void>();
