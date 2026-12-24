/// 12 canh giờ (địa chi). Mỗi canh dài 2 giờ, canh Tý bắt đầu lúc 23:00.
enum HourBranch {
  ty('Tý'),
  suu('Sửu'),
  dan('Dần'),
  mao('Mão'),
  thin('Thìn'),
  ty2('Tỵ'),
  ngo('Ngọ'),
  mui('Mùi'),
  than('Thân'),
  dau('Dậu'),
  tuat('Tuất'),
  hoi('Hợi');

  const HourBranch(this.label);

  final String label;

  /// Giờ bắt đầu (0–23) của canh; Tý là 23.
  int get startHour => (index * 2 + 23) % 24;
  int get endHour => (startHour + 2) % 24;

  /// "09:00 – 11:00".
  String get range => '${_hh(startHour)}:00 – ${_hh(endHour)}:00';

  static String _hh(int hour) => hour.toString().padLeft(2, '0');

  /// Canh giờ chứa thời điểm [time].
  static HourBranch at(DateTime time) =>
      values[((time.hour + 1) ~/ 2) % values.length];

  /// Khớp tên địa chi trong dữ liệu server ("Tỵ", "Giờ Tỵ"...).
  static HourBranch? tryParse(String raw) {
    final text = raw.trim().toLowerCase();
    for (final branch in values) {
      if (text.endsWith(branch.label.toLowerCase())) return branch;
    }
    return null;
  }

  /// Canh kế tiếp, vòng lại sau Hợi.
  HourBranch get next => values[(index + 1) % values.length];
}
