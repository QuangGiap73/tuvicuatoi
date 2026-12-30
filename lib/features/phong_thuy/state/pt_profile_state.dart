import 'package:flutter/foundation.dart';

import '../../../core/birth/birth_profile.dart';
import '../domain/pt_compass.dart';
import '../domain/pt_request.dart';

/// Chế độ lập tinh bàn người dùng chọn (Chuyên sâu).
enum PtChartChoice {
  auto('Tự động', null),
  haQuai('Hạ Quái', false),
  theQuai('Thế Quái', true);

  const PtChartChoice(this.label, this.forceTheQuai);

  final String label;

  /// Giá trị gửi `forceTheQuai`: null để máy chủ tự xét ngưỡng Kiêm hướng.
  final bool? forceTheQuai;
}

/// Hồ sơ ngôi nhà đang nhập ở phần La Kinh. Chỉ giữ giá trị hợp lệ: ô nhập
/// sai không đổi hồ sơ, nên không bao giờ gửi tham số xấu lên máy chủ.
@immutable
class PtHouseProfile {
  const PtHouseProfile({
    required this.buildYear,
    required this.annualYear,
    this.birth,
    this.gender,
    this.chart = PtChartChoice.auto,
  });

  /// Khoảng năm máy chủ chấp nhận.
  static const minBuildYear = 1864;
  static const maxBuildYear = 2083;
  static const minAnnualYear = 1900;
  static const maxAnnualYear = 2199;

  /// Hồ sơ mặc định theo năm hiện tại: xây cách đây 5 năm, xem năm nay.
  factory PtHouseProfile.initial(DateTime now) => PtHouseProfile(
    buildYear: (now.year - 5).clamp(minBuildYear, maxBuildYear),
    annualYear: now.year.clamp(minAnnualYear, maxAnnualYear),
  );

  final int buildYear;
  final int annualYear;
  final BirthDate? birth;
  final PtGender? gender;
  final PtChartChoice chart;

  static bool validBuildYear(int y) => y >= minBuildYear && y <= maxBuildYear;
  static bool validAnnualYear(int y) =>
      y >= minAnnualYear && y <= maxAnnualYear;

  /// Vận của năm xây (hiện ở nhãn Chuyên sâu).
  int get van => ptVanForYear(buildYear);

  /// Đủ cả ngày sinh và giới tính để tính Cung Phi / hướng hợp tuổi.
  bool get hasOwner => birth != null && gender != null;

  /// Mới có một trong hai: cần nhắc người dùng nhập nốt.
  bool get ownerIncomplete => (birth != null) != (gender != null);

  PtHouseProfile copyWith({
    int? buildYear,
    int? annualYear,
    PtChartChoice? chart,
  }) => PtHouseProfile(
    buildYear: buildYear ?? this.buildYear,
    annualYear: annualYear ?? this.annualYear,
    birth: birth,
    gender: gender,
    chart: chart ?? this.chart,
  );

  /// Đổi / xóa ngày sinh và giới tính (null là xóa).
  PtHouseProfile withOwner({BirthDate? birth, PtGender? gender}) =>
      PtHouseProfile(
        buildYear: buildYear,
        annualYear: annualYear,
        birth: birth,
        gender: gender,
        chart: chart,
      );

  /// Thông số gửi `analyze` cho số đo [facingDeg].
  PtAnalyzeRequest toRequest(
    double facingDeg, {
    List<String> issueCodes = const [],
  }) => PtAnalyzeRequest(
    facingDeg: facingDeg,
    loanDauIssueCodes: issueCodes,
    buildYear: buildYear,
    annualYear: annualYear,
    birthDate: birth == null
        ? null
        : DateTime(birth!.year, birth!.month, birth!.day),
    gender: gender,
    forceTheQuai: chart.forceTheQuai,
  );

  @override
  bool operator ==(Object other) =>
      other is PtHouseProfile &&
      other.buildYear == buildYear &&
      other.annualYear == annualYear &&
      other.birth == birth &&
      other.gender == gender &&
      other.chart == chart;

  @override
  int get hashCode => Object.hash(buildYear, annualYear, birth, gender, chart);
}
