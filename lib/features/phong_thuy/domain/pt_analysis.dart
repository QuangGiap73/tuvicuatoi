import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'pt_cung_phi.dart';
import 'pt_huyen_khong.dart';
import 'pt_loan_dau.dart';
import 'pt_luu_nien.dart';

export 'pt_cung_phi.dart';
export 'pt_huyen_khong.dart';
export 'pt_luu_nien.dart';

/// Lỗi hình thế mà máy chủ ghi nhận cho các mã đã gửi.
@immutable
class PtLoanDauIssue {
  const PtLoanDauIssue({
    required this.code,
    required this.title,
    required this.severity,
    required this.penaltyScore,
    required this.classicalNote,
    required this.environmentalNote,
    required this.mitigation,
  });

  factory PtLoanDauIssue.fromJson(Map<String, dynamic> json) => PtLoanDauIssue(
    code: jsonString(json['code']),
    title: jsonString(json['title']),
    severity: PtLoanDauSeverity.parse(jsonStringOrNull(json['severity'])),
    penaltyScore: jsonInt(json['penaltyScore']),
    classicalNote: jsonString(json['classicalNote']),
    environmentalNote: jsonString(json['environmentalPsychologyNote']),
    mitigation: jsonString(json['mitigation']),
  );

  final String code;
  final String title;
  final PtLoanDauSeverity severity;
  final int penaltyScore;
  final String classicalNote;
  final String environmentalNote;
  final String mitigation;
}

/// Điểm hài hòa theo 3 tầng: Loan Đầu (không gian), Huyền Không (vận nhà),
/// Bát Trạch (hợp tuổi, chỉ có khi nhập ngày sinh) và điểm tổng.
@immutable
class PtScores {
  const PtScores({
    required this.loanDau,
    required this.huyenKhong,
    required this.total,
    this.batTrach,
  });

  factory PtScores.fromJson(Map<String, dynamic> json) => PtScores(
    loanDau: jsonInt(json['loanDauScore']),
    huyenKhong: jsonInt(json['huyenKhongScore']),
    batTrach: jsonIntOrNull(json['batTrachScore']),
    total: jsonInt(json['totalScore']),
  );

  final int loanDau;
  final int huyenKhong;

  /// Null khi chưa có ngày sinh và giới tính.
  final int? batTrach;
  final int total;
}

/// Kết quả phân tích Phong Thủy của một ngôi nhà (`POST /phong-thuy/analyze`).
@immutable
class PtAnalysis {
  const PtAnalysis({
    required this.huyenKhong,
    required this.luuNien,
    required this.loanDauIssues,
    required this.scores,
    required this.conflictAdvice,
    this.cungPhi,
    this.batTrachHouseMatch,
  });

  /// Đọc `data` của phản hồi. Mọi trường tùy chọn đều an toàn khi thiếu.
  factory PtAnalysis.fromJson(Map<String, dynamic> json) => PtAnalysis(
    huyenKhong: PtHuyenKhong.fromJson(jsonMap(json['huyenKhong'])),
    luuNien: PtLuuNien.fromJson(jsonMap(json['luuNien'])),
    cungPhi: json['cungPhi'] is Map
        ? PtCungPhi.fromJson(jsonMap(json['cungPhi']))
        : null,
    batTrachHouseMatch: json['batTrachHouseMatch'] is Map
        ? PtDuNien.fromJson(jsonMap(json['batTrachHouseMatch']))
        : null,
    loanDauIssues: [
      for (final m in jsonMaps(json['loanDauIssues']))
        PtLoanDauIssue.fromJson(m),
    ],
    scores: PtScores.fromJson(jsonMap(json['scores'])),
    conflictAdvice: jsonStrings(json['conflictAdvice']),
  );

  final PtHuyenKhong huyenKhong;
  final PtLuuNien luuNien;

  /// Có khi đã nhập ngày sinh và giới tính.
  final PtCungPhi? cungPhi;

  /// Du Niên của đúng hướng cửa chính đối với gia chủ.
  final PtDuNien? batTrachHouseMatch;
  final List<PtLoanDauIssue> loanDauIssues;
  final PtScores scores;

  /// Các lưu ý khi hai trường phái (Huyền Không, Bát Trạch) lệch nhau.
  final List<String> conflictAdvice;

  /// Đã đủ thông tin gia chủ để xét "hợp tuổi".
  bool get hasOwner => cungPhi != null;
}
