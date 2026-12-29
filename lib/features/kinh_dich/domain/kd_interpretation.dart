import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_cast_request.dart';
import 'kd_entitlement.dart';

/// Lĩnh vực của câu hỏi.
enum KdDomain {
  auto('auto', 'Tự nhận diện'),
  congDanh('cong_danh', 'Công danh & Sự nghiệp'),
  taiLoc('tai_loc', 'Tài lộc'),
  tinhDuyen('tinh_duyen', 'Tình duyên'),
  hocTap('hoc_tap', 'Học tập'),
  sucKhoe('suc_khoe', 'Sức khỏe'),
  xuatHanh('xuat_hanh', 'Xuất hành'),
  tongQuat('tong_quat', 'Tổng quát');

  const KdDomain(this.api, this.label);

  final String api;
  final String label;

  static KdDomain? tryParse(String? api) {
    for (final d in values) {
      if (d.api == api) return d;
    }
    return null;
  }
}

/// Giới tính người hỏi (tùy chọn; giúp xác định Dụng Thần chuẩn Lục Hào).
enum KdGender {
  male('nam'),
  female('nu'),
  other('khac');

  const KdGender(this.api);
  final String api;
}

/// Độ dài câu hỏi máy chủ chấp nhận.
const kdQuestionMin = 3;
const kdQuestionMax = 500;

/// Câu hỏi hợp lệ để gửi luận giải (đã cắt khoảng trắng đầu/cuối).
bool kdIsValidQuestion(String question) {
  final n = question.trim().length;
  return n >= kdQuestionMin && n <= kdQuestionMax;
}

/// Yêu cầu luận giải AI (Giai đoạn 2, **tốn Xu / lượt**).
@immutable
class KdInterpretRequest {
  const KdInterpretRequest({
    required this.cast,
    required this.question,
    this.domain = KdDomain.auto,
    this.gender,
  });

  final KdCastRequest cast;
  final String question;
  final KdDomain domain;
  final KdGender? gender;

  Map<String, Object> toJson() => {
    ...cast.toJson(),
    'question': question.trim(),
    'domain': domain.api,
    'gender': ?gender?.api,
  };
}

/// Kết quả luận giải AI và thông tin thanh toán mới nhất.
@immutable
class KdInterpretation {
  const KdInterpretation({
    required this.text,
    required this.billing,
    this.model = '',
    this.mode = '',
    this.domain,
    this.domainLabel = '',
    this.domainAutoDetected = false,
    this.coinCost = 0,
    this.chargeSource = KdChargeSource.unknown,
  });

  factory KdInterpretation.fromJson(Map<String, dynamic> json) =>
      KdInterpretation(
        text: jsonString(json['interpretation']),
        billing: KdEntitlement.fromJson(jsonMap(json['billing'])),
        model: jsonString(json['model']),
        mode: jsonString(json['mode']),
        domain: KdDomain.tryParse(jsonStringOrNull(json['inferredDomain'])),
        domainLabel: jsonString(json['domainLabel']),
        domainAutoDetected: jsonBool(json['domainAutoDetected']),
        coinCost: jsonInt(json['coinCost']),
        chargeSource: KdChargeSource.parse(
          jsonStringOrNull(json['chargeSource']),
        ),
      );

  /// Đọc cả thân phản hồi `{success, data}` hoặc chỉ phần `data`.
  static KdInterpretation fromBody(Object? body) {
    final root = jsonMap(body);
    final data = root['data'];
    return KdInterpretation.fromJson(data is Map ? jsonMap(data) : root);
  }

  /// Bài luận giải (chữ thuần; chưa rõ có định dạng Markdown hay không).
  final String text;
  final KdEntitlement billing;
  final String model;

  /// `ai` hoặc chế độ dự phòng của máy chủ.
  final String mode;
  final KdDomain? domain;
  final String domainLabel;
  final bool domainAutoDetected;

  /// Xu đã trừ cho lượt này (0 nếu dùng lượt miễn phí / combo).
  final int coinCost;
  final KdChargeSource chargeSource;

  bool get isEmpty => text.trim().isEmpty;
}
