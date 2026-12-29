import 'kd_calendar.dart';
import 'kd_cast.dart';

const _branches = [
  'Tý',
  'Sửu',
  'Dần',
  'Mão',
  'Thìn',
  'Tỵ',
  'Ngọ',
  'Mùi',
  'Thân',
  'Dậu',
  'Tuất',
  'Hợi',
];

/// Các dòng chữ của khối "Chi tiết lập quẻ", dựng sẵn từ lịch của lá quẻ để
/// giao diện chỉ việc vẽ. Trường nào máy chủ không trả thì để rỗng (và ẩn).
class KdCastFacts {
  const KdCastFacts({
    required this.method,
    required this.shortTime,
    required this.solarTime,
    required this.lunarTime,
    required this.pillars,
    required this.solarTerm,
    required this.nhatThan,
    required this.nguyetLenh,
    required this.tuanKhong,
    required this.nguyetPha,
    required this.nhatXung,
  });

  factory KdCastFacts.of(KdCast cast) {
    final cal = cast.calendar;
    final time = cal.timestamp?.toUtc().add(const Duration(hours: 7));
    String two(int v) => v.toString().padLeft(2, '0');
    // Giờ lấy từ trụ giờ do máy chủ tính; thiếu mới dùng chỉ số giờ.
    final hourChi = cal.hour?.chi.isNotEmpty == true
        ? cal.hour!.chi
        : (cal.hourChiIndex >= 0 && cal.hourChiIndex < 12
              ? _branches[cal.hourChiIndex]
              : '');
    final lunar = cal.lunarDay > 0
        ? 'ngày ${cal.lunarDay}/${cal.lunarMonth}'
              '${cal.isLeapMonth ? ' (nhuận)' : ''}/${cal.lunarYear}'
        : '';
    final yearLabel = cal.year?.label ?? '';
    return KdCastFacts(
      method: cast.method.label,
      shortTime: time == null
          ? ''
          : '${two(time.hour)}:${two(time.minute)} '
                '${two(time.day)}/${two(time.month)}',
      solarTime: time == null
          ? ''
          : '${two(time.hour)}:${two(time.minute)} · '
                '${two(time.day)}/${two(time.month)}/${time.year} (UTC+7)',
      lunarTime: [
        if (hourChi.isNotEmpty) 'Giờ $hourChi',
        if (lunar.isNotEmpty) lunar,
        if (yearLabel.isNotEmpty) '(năm $yearLabel)',
      ].join(' · ').replaceAll(' · (', ' ('),
      pillars: [
        ('Giờ', cal.hour?.label ?? ''),
        ('Ngày', cal.day?.label ?? ''),
        ('Tháng', cal.month?.label ?? ''),
        ('Năm', cal.year?.label ?? ''),
      ],
      solarTerm: cal.solarTerm,
      nhatThan: _chiWithElement(cal.day),
      nguyetLenh: _chiWithElement(cal.month),
      tuanKhong: cal.tuanKhong,
      nguyetPha: cal.nguyetPhaChi,
      nhatXung: cal.nhatXungChi,
    );
  }

  /// "3 Đồng Xu".
  final String method;

  /// "11:49 29/12" (một dòng gọn ở đầu lá quẻ).
  final String shortTime;

  /// "11:49 · 29/12/2026 (UTC+7)".
  final String solarTime;

  /// "Giờ Ngọ · ngày 21/11/2026 (năm Bính Ngọ)".
  final String lunarTime;

  /// Giờ, Ngày, Tháng, Năm; nhãn rỗng nếu thiếu trụ đó.
  final List<(String, String)> pillars;
  final String solarTerm;

  /// "Sửu (Thổ)": địa chi của ngày gieo.
  final String nhatThan;

  /// "Tý (Thủy)": địa chi của tháng gieo.
  final String nguyetLenh;
  final List<String> tuanKhong;
  final String nguyetPha;
  final String nhatXung;

  bool get hasPillars => pillars.every((p) => p.$2.isNotEmpty);

  /// Có gì để hiện trong khối chi tiết không.
  bool get hasDetails =>
      solarTime.isNotEmpty ||
      hasPillars ||
      solarTerm.isNotEmpty ||
      tuanKhong.isNotEmpty;
}

String _chiWithElement(KdPillar? p) {
  if (p == null || p.chi.isEmpty) return '';
  return p.chiElement.isEmpty ? p.chi : '${p.chi} (${p.chiElement})';
}
