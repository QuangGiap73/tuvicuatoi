/// Dữ liệu ngày giờ sinh dùng chung: onboarding (AU-02), Hồ Sơ Bản Mệnh (SH-05)
/// và lập lá số.
library;

enum BirthGender {
  male('Nam Mệnh', 'Nam'),
  female('Nữ Mệnh', 'Nữ');

  const BirthGender(this.label, this.shortLabel);
  final String label;
  final String shortLabel;

  /// Giá trị máy chủ chấp nhận ở `/auth/profile/update/`: "Nam" hoặc "Nữ".
  String get apiValue => shortLabel;

  /// Đọc giới tính từ các dạng máy chủ từng trả: Nam/Nữ, male/female, nu.
  static BirthGender? tryParse(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'nam' || 'male' || 'm':
        return male;
      case 'nữ' || 'nu' || 'female' || 'f':
        return female;
      default:
        return null;
    }
  }
}

/// Một trong 12 canh giờ sinh (BS-03). Giờ Tý gộp 23:00–00:59.
enum BirthHour {
  ty('Tý', '23:00 – 00:59'),
  suu('Sửu', '01:00 – 02:59'),
  dan('Dần', '03:00 – 04:59'),
  mao('Mão', '05:00 – 06:59'),
  thin('Thìn', '07:00 – 08:59'),
  ti('Tỵ', '09:00 – 10:59'),
  ngo('Ngọ', '11:00 – 12:59'),
  mui('Mùi', '13:00 – 14:59'),
  than('Thân', '15:00 – 16:59'),
  dau('Dậu', '17:00 – 18:59'),
  tuat('Tuất', '19:00 – 20:59'),
  hoi('Hợi', '21:00 – 22:59');

  const BirthHour(this.branch, this.range);
  final String branch;
  final String range;

  String get label => 'Giờ $branch ($range)';

  /// Giờ bắt đầu của canh (0–23). Giờ Tý bắt đầu lúc 23h hôm trước.
  int get startHour => this == ty ? 23 : index * 2 - 1;

  /// "Tý 23–01": nhãn ô trong lưới chọn giờ sinh.
  String get gridLabel =>
      '$branch ${startHour.toString().padLeft(2, '0')}–'
      '${((startHour + 2) % 24).toString().padLeft(2, '0')}';

  /// Giá trị gửi `solarTime`: giờ bắt đầu của canh, ví dụ "13:00".
  String get solarTimeValue => '${startHour.toString().padLeft(2, '0')}:00';

  /// Canh giờ chứa [hour] (0–23).
  static BirthHour fromHour(int hour) =>
      hour == 23 || hour == 0 ? ty : values[(hour + 1) ~/ 2];

  /// Đọc `solarTime` của máy chủ: "06:30", "05:00 - 06:59", "Giờ Mão"...
  static BirthHour? tryParse(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    final clock = RegExp(r'^(\d{1,2})\s*[:hH]').firstMatch(text);
    if (clock != null) {
      final hour = int.parse(clock.group(1)!);
      return hour <= 23 ? fromHour(hour) : null;
    }
    final lower = text.toLowerCase();
    for (final item in values) {
      if (lower.contains(item.branch.toLowerCase())) return item;
    }
    return null;
  }
}

/// Thông tin tham khảo suy ra từ năm sinh, hiển thị ở thẻ "Bản mệnh trực tiếp".
///
/// Đây là phép tính theo **năm** (Can Chi, Nạp Âm, Cung phi), không phải lá số:
/// Cục, Mệnh/Thân và vị trí sao do máy chủ an sao. Người sinh trước Tết Nguyên
/// đán có thể thuộc năm âm lịch trước; khi lập lá số máy chủ sẽ xử lý chính xác.
final class BirthSummary {
  const BirthSummary({
    required this.canChi,
    required this.napAm,
    required this.polarity,
    required this.palaceName,
    required this.palaceElement,
  });

  final String canChi;
  final String napAm;

  /// "Dương Nam", "Âm Nữ", ...
  final String polarity;

  /// Cung phi (Mệnh quái) theo giới tính, ví dụ "Khôn".
  final String palaceName;
  final String palaceElement;

  static const _stems = [
    'Giáp',
    'Ất',
    'Bính',
    'Đinh',
    'Mậu',
    'Kỷ',
    'Canh',
    'Tân',
    'Nhâm',
    'Quý',
  ];
  static const _branches = [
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

  /// 30 Nạp Âm, mỗi giá trị dùng cho hai năm liên tiếp của chu kỳ 60.
  static const _napAm = [
    'Hải Trung Kim',
    'Lư Trung Hỏa',
    'Đại Lâm Mộc',
    'Lộ Bàng Thổ',
    'Kiếm Phong Kim',
    'Sơn Đầu Hỏa',
    'Giản Hạ Thủy',
    'Thành Đầu Thổ',
    'Bạch Lạp Kim',
    'Dương Liễu Mộc',
    'Tuyền Trung Thủy',
    'Ốc Thượng Thổ',
    'Tích Lịch Hỏa',
    'Tùng Bách Mộc',
    'Trường Lưu Thủy',
    'Sa Trung Kim',
    'Sơn Hạ Hỏa',
    'Bình Địa Mộc',
    'Bích Thượng Thổ',
    'Kim Bạch Kim',
    'Phúc Đăng Hỏa',
    'Thiên Hà Thủy',
    'Đại Dịch Thổ',
    'Thoa Xuyến Kim',
    'Tang Đố Mộc',
    'Đại Khê Thủy',
    'Sa Trung Thổ',
    'Thiên Thượng Hỏa',
    'Thạch Lựu Mộc',
    'Đại Hải Thủy',
  ];

  /// Cung phi theo số 1..9 (5 không có cung riêng, xử lý riêng theo giới).
  static const _palaces = {
    1: ('Khảm', 'Thủy'),
    2: ('Khôn', 'Thổ'),
    3: ('Chấn', 'Mộc'),
    4: ('Tốn', 'Mộc'),
    6: ('Càn', 'Kim'),
    7: ('Đoài', 'Kim'),
    8: ('Cấn', 'Thổ'),
    9: ('Ly', 'Hỏa'),
  };

  /// Như [fromYear] nhưng cắt năm theo Lập Xuân (xấp xỉ 4/2): người sinh trước
  /// mốc này thuộc Can Chi của năm trước, giống Bát Trạch và Phong Thủy.
  factory BirthSummary.fromSolarDate(BirthDate date, BirthGender gender) {
    final beforeSpring = date.month < 2 || (date.month == 2 && date.day < 4);
    return BirthSummary.fromYear(
      beforeSpring ? date.year - 1 : date.year,
      gender,
    );
  }

  /// Tính từ [year] (năm Dương lịch, hoặc năm Âm lịch nếu người dùng nhập âm).
  factory BirthSummary.fromYear(int year, BirthGender gender) {
    // Giáp Tý = năm 4 sau Công nguyên; chu kỳ 60 năm.
    final cycle = (year - 4) % 60;
    final stem = cycle % 10;
    final branch = cycle % 12;

    var digits = (year % 100 ~/ 10) + (year % 10);
    while (digits > 9) {
      digits = (digits ~/ 10) + (digits % 10);
    }
    final isMale = gender == BirthGender.male;
    var number = isMale
        ? (year >= 2000 ? 9 : 10) - digits
        : digits + (year >= 2000 ? 6 : 5);
    while (number > 9) {
      number = (number ~/ 10) + (number % 10);
    }
    if (number <= 0) number += 9;
    final palace = number == 5
        ? (isMale ? _palaces[2]! : _palaces[8]!)
        : _palaces[number]!;

    return BirthSummary(
      canChi: '${_stems[stem]} ${_branches[branch]}',
      napAm: _napAm[cycle ~/ 2],
      polarity: '${stem.isEven ? 'Dương' : 'Âm'} ${gender.shortLabel}',
      palaceName: palace.$1,
      palaceElement: palace.$2,
    );
  }
}

enum BirthCalendar {
  solar('Dương'),
  lunar('Âm');

  const BirthCalendar(this.label);
  final String label;
}

/// Ngày sinh theo lịch người dùng chọn (Dương hoặc Âm).
final class BirthDate {
  const BirthDate({required this.day, required this.month, required this.year});

  final int day;
  final int month;
  final int year;

  /// Đọc ngày sinh dạng "YYYY-MM-DD" (có thể kèm giờ) hoặc "DD/MM/YYYY".
  /// Trả null nếu rỗng hoặc ngày không tồn tại.
  static BirthDate? tryParse(String? raw) {
    final text = raw?.trim() ?? '';
    int? day, month, year;
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(text);
    final vn = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(text);
    if (iso != null) {
      year = int.parse(iso.group(1)!);
      month = int.parse(iso.group(2)!);
      day = int.parse(iso.group(3)!);
    } else if (vn != null) {
      day = int.parse(vn.group(1)!);
      month = int.parse(vn.group(2)!);
      year = int.parse(vn.group(3)!);
    } else {
      return null;
    }
    if (year < 1900 || month < 1 || month > 12 || day < 1) return null;
    if (day > _solarDays(month, year)) return null;
    return BirthDate(day: day, month: month, year: year);
  }

  /// "23/08/2004": dạng hiển thị trong ô ngày sinh.
  String get display =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';

  /// "2004-08-23": dạng gửi `birthDate`.
  String get apiValue =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// Số ngày tối đa của [month]/[year]. Tháng Âm luôn có tối đa 30 ngày.
  static int maxDay(BirthCalendar calendar, int month, int year) =>
      calendar == BirthCalendar.lunar ? 30 : _solarDays(month, year);

  static int _solarDays(int month, int year) {
    if (month == 2) {
      final leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
      return leap ? 29 : 28;
    }
    return const [4, 6, 9, 11].contains(month) ? 30 : 31;
  }

  @override
  String toString() =>
      '${day.toString().padLeft(2, '0')} / '
      '${month.toString().padLeft(2, '0')} / $year';

  @override
  bool operator ==(Object other) =>
      other is BirthDate &&
      other.day == day &&
      other.month == month &&
      other.year == year;

  @override
  int get hashCode => Object.hash(day, month, year);
}
