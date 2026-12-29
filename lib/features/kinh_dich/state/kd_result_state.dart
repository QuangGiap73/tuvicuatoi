import 'package:flutter/foundation.dart';

import '../domain/kd_cast.dart';
import '../domain/kd_cast_request.dart';
import '../domain/kd_interpretation.dart';

/// Một lá quẻ đang xem: từ gieo mới, từ thư viện hoặc từ sổ quẻ.
@immutable
class KdResult {
  const KdResult({
    required this.cast,
    required this.serial,
    this.request,
    this.question = '',
    this.domain = KdDomain.auto,
    this.savedId,
    this.interpretation = '',
  });

  final KdCast cast;

  /// Số thứ tự lần mở: đổi khi mở một lá quẻ khác, để các trạng thái đi kèm
  /// (luận giải, lưu sổ) biết phải làm lại từ đầu.
  final int serial;

  /// Tham số đã dùng để lập quẻ (máy chủ tính lại bảng quẻ từ chính chúng khi
  /// luận giải). `null` với quẻ mở từ sổ đã lưu: chưa luận giải mới được.
  final KdCastRequest? request;
  final String question;

  /// Lĩnh vực chọn cho lần luận giải.
  final KdDomain domain;

  /// Mã lá quẻ trong sổ nếu đã lưu (mở từ sổ, hoặc vừa lưu).
  final String? savedId;

  /// Bài luận giải đã có (mở từ sổ); rỗng nếu chưa luận giải.
  final String interpretation;

  KdResult copyWith({String? question, KdDomain? domain}) => KdResult(
    cast: cast,
    serial: serial,
    request: request,
    question: question ?? this.question,
    domain: domain ?? this.domain,
    savedId: savedId,
    interpretation: interpretation,
  );
}
