import 'package:flutter/foundation.dart';

import '../../../core/birth/birth_profile.dart';
import '../../../core/birth/lunar_date.dart';
import '../../auth/domain/auth_user.dart';
import '../../horoscope/domain/chart_result.dart';
import '../../horoscope/domain/saved_chart.dart';
import 'palm_enums.dart';

/// Người được xem chỉ tay: giới tính quyết định tay nào là Tiên Thiên, ngày
/// sinh (nếu có) để luận Bát Tự.
@immutable
class PalmViewer {
  const PalmViewer({
    required this.key,
    required this.name,
    required this.gender,
    this.birth,
    this.menh,
  });

  /// Hồ sơ của chính người dùng.
  static const ownKey = '__own__';

  factory PalmViewer.fromAuthUser(AuthUser user) => PalmViewer(
    key: ownKey,
    name: _firstNonEmpty([user.displayName, user.fullName]) ?? 'Tôi',
    gender: _genderOf(user.gender),
    birth: BirthDate.tryParse(user.birthDate),
  );

  factory PalmViewer.fromChart(SavedChart chart) => PalmViewer(
    key: chart.id,
    name: chart.displayName,
    gender: _genderOf(chart.gender),
    birth: BirthDate.tryParse(chart.solarDate),
    menh: chart.menh,
  );

  /// Từ lá số vừa lập (có thể chưa lưu): [chartId] là mã lá số nếu đã lưu.
  factory PalmViewer.fromChartResult(ChartResult result, {String? chartId}) =>
      PalmViewer.fromChart(
        SavedChart(
          id: (chartId != null && chartId.isNotEmpty) ? chartId : result.id,
          name: result.fullName,
          gender: result.gender,
          solarDate: result.solarDate,
          lunarDate: result.lunarDate,
          createdAt: '',
          menh: result.menh,
        ),
      );

  final String key;
  final String name;

  /// `null`: hồ sơ chưa khai giới tính, cần bổ sung trước khi quét.
  final PalmGender? gender;
  final BirthDate? birth;

  /// Mệnh nạp âm của lá số ("Tuyền Trung Thủy"), nếu lấy từ lá số.
  final String? menh;

  bool get isOwn => key == ownKey;

  /// Đủ thông tin để phân tích (chỉ cần giới tính; ngày sinh có thể thiếu).
  bool get isReady => gender != null;

  /// "Nguyễn Hoàng Tùng · Nam".
  String get headline => gender == null ? name : '$name · ${gender!.label}';

  /// "2004 · Giáp Thân · Tuyền Trung Thủy".
  String get detail {
    final b = birth;
    if (b == null) {
      return gender == null
          ? 'Chưa có giới tính và ngày sinh'
          : 'Chưa có ngày sinh · vẫn xem được hình dáng bàn tay';
    }
    final canChi = LunarDate.fromSolar(
      DateTime(b.year, b.month, b.day),
    ).yearCanChi;
    final menhText = menh?.trim();
    return [
      '${b.year}',
      canChi,
      if (menhText != null && menhText.isNotEmpty) menhText,
    ].join(' · ');
  }

  static PalmGender? _genderOf(String? raw) {
    final gender = BirthGender.tryParse(raw);
    return switch (gender) {
      BirthGender.male => PalmGender.male,
      BirthGender.female => PalmGender.female,
      null => null,
    };
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PalmViewer &&
      other.key == key &&
      other.name == name &&
      other.gender == gender &&
      other.birth?.year == birth?.year &&
      other.birth?.month == birth?.month &&
      other.birth?.day == birth?.day &&
      other.menh == menh;

  @override
  int get hashCode => Object.hash(
    key,
    name,
    gender,
    birth?.year,
    birth?.month,
    birth?.day,
    menh,
  );
}
