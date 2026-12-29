import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// Một trụ Can Chi.
@immutable
class KdPillar {
  const KdPillar({
    required this.can,
    required this.chi,
    required this.label,
    this.canElement = '',
    this.chiElement = '',
  });

  factory KdPillar.fromJson(Map<String, dynamic> json) => KdPillar(
    can: jsonString(json['can']),
    chi: jsonString(json['chi']),
    label: jsonString(json['label']),
    canElement: jsonString(json['canElement']),
    chiElement: jsonString(json['chiElement']),
  );

  final String can;
  final String chi;

  /// "Bính Ngọ".
  final String label;
  final String canElement;
  final String chiElement;
}

/// Thời điểm gieo quẻ: dương lịch, âm lịch, tiết khí, Tứ Trụ, Tuần Không.
@immutable
class KdCalendar {
  const KdCalendar({
    required this.timestamp,
    required this.lunarYear,
    required this.lunarMonth,
    required this.lunarDay,
    required this.isLeapMonth,
    required this.hourChiIndex,
    required this.solarTerm,
    required this.tuanKhong,
    this.year,
    this.month,
    this.day,
    this.hour,
    this.nguyetPhaChi = '',
    this.nhatXungChi = '',
  });

  factory KdCalendar.fromJson(Map<String, dynamic> json) {
    final lunar = jsonMap(json['lunar']);
    final pillars = jsonMap(json['pillars']);
    KdPillar? pillar(String key) {
      final raw = pillars[key];
      return raw is Map
          ? KdPillar.fromJson(Map<String, dynamic>.from(raw))
          : null;
    }

    return KdCalendar(
      timestamp: jsonDate(json['isoTimestamp']),
      lunarYear: jsonInt(lunar['year']),
      lunarMonth: jsonInt(lunar['month']),
      lunarDay: jsonInt(lunar['day']),
      isLeapMonth: jsonBool(lunar['isLeapMonth']),
      hourChiIndex: jsonInt(lunar['hourChiIndex']),
      solarTerm: jsonString(jsonMap(json['solarTerm'])['name']),
      tuanKhong: jsonStrings(json['tuanKhong']),
      year: pillar('year'),
      month: pillar('month'),
      day: pillar('day'),
      hour: pillar('hour'),
      nguyetPhaChi: jsonString(json['nguyetPhaChi']),
      nhatXungChi: jsonString(json['nhatXungChi']),
    );
  }

  /// Thời điểm gieo (có múi giờ).
  final DateTime? timestamp;
  final int lunarYear;
  final int lunarMonth;
  final int lunarDay;
  final bool isLeapMonth;

  /// 0 = giờ Tý … 11 = giờ Hợi.
  final int hourChiIndex;

  /// Tiết khí đang ở ("Đông Chí").
  final String solarTerm;

  /// Hai địa chi bị Không Vong: ["Thân", "Dậu"].
  final List<String> tuanKhong;
  final KdPillar? year;
  final KdPillar? month;
  final KdPillar? day;
  final KdPillar? hour;
  final String nguyetPhaChi;
  final String nhatXungChi;

  /// "Tứ Trụ: Bính Ngọ / Canh Tý / Bính Tý / Quý Tỵ"; rỗng nếu thiếu.
  String get fourPillars {
    final all = [year, month, day, hour];
    if (all.any((p) => p == null || p.label.isEmpty)) return '';
    return all.map((p) => p!.label).join(' / ');
  }

  /// "Không Vong: Thân - Dậu".
  String get tuanKhongLabel => tuanKhong.join(' - ');
}
