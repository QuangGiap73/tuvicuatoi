import 'package:flutter/foundation.dart';

import '../domain/pt_advice.dart';
import '../domain/pt_error.dart';
import '../domain/pt_request.dart';

/// Lựa chọn ở phần Tư Vấn: loại nhà và điều muốn hỏi.
@immutable
class PtAdvisorForm {
  const PtAdvisorForm({
    this.propertyType = PtPropertyType.nhaDat,
    this.focus = '',
  });

  final PtPropertyType propertyType;

  /// Ghi chú của người dùng; có thể mang chuyện riêng nên **không ghi log**.
  final String focus;

  PtAdvisorForm copyWith({PtPropertyType? propertyType, String? focus}) =>
      PtAdvisorForm(
        propertyType: propertyType ?? this.propertyType,
        focus: focus ?? this.focus,
      );

  @override
  bool operator ==(Object other) =>
      other is PtAdvisorForm &&
      other.propertyType == propertyType &&
      other.focus == focus;

  @override
  int get hashCode => Object.hash(propertyType, focus);
}

enum PtAdvicePhase { idle, running, failed }

/// Tình trạng xin tư vấn. Bài đã trả tiền ([advice]) được giữ nguyên khi lần
/// gửi sau đang chạy hoặc bị lỗi.
@immutable
class PtAdviceState {
  const PtAdviceState({
    this.phase = PtAdvicePhase.idle,
    this.advice,
    this.request,
    this.error,
    this.uncertain = false,
  });

  final PtAdvicePhase phase;
  final PtAdvice? advice;

  /// Thông số đã gửi để có [advice], dùng để biết bài đã cũ chưa.
  final PtAdviseRequest? request;
  final PtException? error;

  /// Không chắc máy chủ đã trừ lượt hay chưa (mất mạng, quá giờ…): không tự
  /// gửi lại, nhắc người dùng xem số dư.
  final bool uncertain;

  bool get running => phase == PtAdvicePhase.running;

  /// Ngôi nhà đã khác so với lúc xin bài đang hiện (không tính ghi chú).
  bool isStale(PtAdviseRequest current) {
    final sent = request;
    return advice != null &&
        sent != null &&
        (sent.analysis != current.analysis ||
            sent.propertyType != current.propertyType ||
            !listEquals(sent.measuredRooms, current.measuredRooms));
  }
}
