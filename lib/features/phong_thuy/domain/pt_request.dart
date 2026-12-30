import 'package:flutter/foundation.dart';

import 'pt_room_meta.dart';

/// Giới tính gia chủ (để tính Cung Phi Bát Trạch).
enum PtGender {
  nam('nam', 'Nam'),
  nu('nu', 'Nữ');

  const PtGender(this.api, this.label);

  final String api;
  final String label;

  static PtGender? parse(String? api) {
    for (final g in values) {
      if (g.api == api) return g;
    }
    return null;
  }
}

/// Loại hình không gian sống (chỉ dùng cho tư vấn AI).
enum PtPropertyType {
  nhaDat('nha_dat', 'Nhà mặt đất'),
  chungCu('chung_cu', 'Căn hộ chung cư');

  const PtPropertyType(this.api, this.label);

  final String api;
  final String label;
}

/// Số đo la bàn của một phòng.
@immutable
class PtRoomMeasurement {
  const PtRoomMeasurement({required this.roomType, required this.degree});

  final PtRoomType roomType;

  /// 0–359,9.
  final double degree;

  Map<String, Object?> toJson() => {'roomType': roomType.api, 'degree': degree};

  @override
  bool operator ==(Object other) =>
      other is PtRoomMeasurement &&
      other.roomType == roomType &&
      other.degree == degree;

  @override
  int get hashCode => Object.hash(roomType, degree);
}

/// Thông số gửi lên `POST /phong-thuy/analyze`.
@immutable
class PtAnalyzeRequest {
  const PtAnalyzeRequest({
    required this.facingDeg,
    required this.buildYear,
    required this.annualYear,
    this.birthDate,
    this.gender,
    this.loanDauIssueCodes = const [],
    this.explicitVan,
    this.forceTheQuai,
  });

  /// Độ la bàn hướng mặt tiền (0–360) và hai năm (xây / xem Lưu niên).
  final double facingDeg;
  final int buildYear;
  final int annualYear;

  /// Ngày sinh gia chủ; chỉ gửi khi có **cả** ngày sinh và giới tính.
  final DateTime? birthDate;
  final PtGender? gender;
  final List<String> loanDauIssueCodes;

  /// Ép Vận (1–9) / ép Thế Quái (true) hoặc Hạ Quái (false); null để tự xét.
  final int? explicitVan;
  final bool? forceTheQuai;

  /// Ngày sinh dạng `YYYY-MM-DD`; null nếu chưa đủ thông tin gia chủ.
  String? get birthDateText =>
      birthDate == null || gender == null ? null : _dateText(birthDate!);

  /// Nội dung JSON. Bỏ trường trống để máy chủ dùng giá trị mặc định.
  Map<String, Object?> toJson() {
    final birth = birthDateText;
    return {
      'facingDeg': facingDeg,
      'buildYear': buildYear,
      'annualYear': annualYear,
      'birthDate': ?birth,
      if (birth != null) 'gender': gender!.api,
      if (loanDauIssueCodes.isNotEmpty) 'loanDauIssueCodes': loanDauIssueCodes,
      'explicitVan': ?explicitVan,
      'forceTheQuai': ?forceTheQuai,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PtAnalyzeRequest &&
      other.facingDeg == facingDeg &&
      other.buildYear == buildYear &&
      other.annualYear == annualYear &&
      other.birthDateText == birthDateText &&
      other.gender == gender &&
      listEquals(other.loanDauIssueCodes, loanDauIssueCodes) &&
      other.explicitVan == explicitVan &&
      other.forceTheQuai == forceTheQuai;

  @override
  int get hashCode => Object.hash(
    facingDeg,
    buildYear,
    annualYear,
    birthDateText,
    gender,
    Object.hashAll(loanDauIssueCodes),
    explicitVan,
    forceTheQuai,
  );
}

/// Thông số gửi lên `POST /phong-thuy/advise/` (tốn Xu).
@immutable
class PtAdviseRequest {
  const PtAdviseRequest({
    required this.analysis,
    this.propertyType = PtPropertyType.nhaDat,
    this.userFocus = '',
    this.measuredRooms = const [],
  });

  /// Tối đa 5 phòng và độ dài ghi chú (web giới hạn 300, tài liệu ghi 500).
  static const maxRooms = 5;
  static const maxFocusLength = 300;

  final PtAnalyzeRequest analysis;
  final PtPropertyType propertyType;
  final String userFocus;
  final List<PtRoomMeasurement> measuredRooms;

  Map<String, Object?> toJson() {
    final focus = userFocus.trim();
    return {
      ...analysis.toJson(),
      'propertyType': propertyType.api,
      if (focus.isNotEmpty)
        'userFocus': focus.length > maxFocusLength
            ? focus.substring(0, maxFocusLength)
            : focus,
      if (measuredRooms.isNotEmpty)
        'measuredRooms': [
          for (final r in measuredRooms.take(maxRooms)) r.toJson(),
        ],
    };
  }
}

String _dateText(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
