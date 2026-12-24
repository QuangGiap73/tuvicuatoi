import '../../../core/birth/birth_profile.dart';
import '../../auth/domain/auth_user.dart';

/// Dữ liệu form Hồ Sơ Bản Mệnh (SH-05) đã chuẩn hoá, so sánh được bằng giá trị.
///
/// Các trường sinh có thể chưa khai ([date], [hour], [gender] là null); khi gửi
/// chỉ các trường đã khai được đưa vào yêu cầu để không ghi đè dữ liệu cũ bằng
/// chuỗi rỗng.
final class BirthProfileForm {
  const BirthProfileForm({
    this.fullName = '',
    this.phone = '',
    this.date,
    this.hour,
    this.gender,
    this.savedSolarTime,
  });

  /// Dựng form từ hồ sơ máy chủ. Dữ liệu cũ sai định dạng được bỏ qua thay vì
  /// làm hỏng form.
  factory BirthProfileForm.fromUser(AuthUser? user) => BirthProfileForm(
    fullName: user?.fullName.trim() ?? '',
    phone: digitsOnly(user?.phone),
    date: BirthDate.tryParse(user?.birthDate),
    hour: BirthHour.tryParse(user?.birthTime),
    gender: BirthGender.tryParse(user?.gender),
    savedSolarTime: user?.birthTime?.trim(),
  );

  final String fullName;

  /// Chỉ chữ số, ví dụ "0912345678".
  final String phone;
  final BirthDate? date;
  final BirthHour? hour;
  final BirthGender? gender;

  /// Giờ sinh máy chủ đang lưu (ví dụ "06:30"). Giữ lại để người dùng không
  /// đổi canh giờ thì không bị làm tròn về đầu canh.
  final String? savedSolarTime;

  static final _nonDigits = RegExp(r'\D');

  static String digitsOnly(String? raw) =>
      (raw ?? '').replaceAll(_nonDigits, '');

  BirthProfileForm copyWith({
    String? fullName,
    String? phone,
    BirthDate? date,
    BirthHour? hour,
    BirthGender? gender,
  }) => BirthProfileForm(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    date: date ?? this.date,
    hour: hour ?? this.hour,
    gender: gender ?? this.gender,
    savedSolarTime: savedSolarTime,
  );

  String? get nameError =>
      fullName.trim().length < 2 ? 'Vui lòng nhập họ và tên.' : null;

  /// Số điện thoại không bắt buộc, nhưng đã nhập thì phải là 9–11 chữ số.
  String? get phoneError {
    if (phone.isEmpty) return null;
    return phone.length < 9 || phone.length > 11
        ? 'Số điện thoại cần 9–11 chữ số.'
        : null;
  }

  /// Giờ sinh gửi lên: giữ nguyên giá trị cũ nếu canh giờ không đổi.
  String? get solarTime {
    final selected = hour;
    if (selected == null) return null;
    final saved = savedSolarTime;
    if (saved != null && BirthHour.tryParse(saved) == selected) return saved;
    return selected.solarTimeValue;
  }

  /// Thân yêu cầu của `POST /auth/profile/update/`.
  Map<String, Object> toRequestBody() => {
    'fullName': fullName.trim(),
    'phone': phone,
    'birthDate': ?date?.apiValue,
    'solarTime': ?solarTime,
    'gender': ?gender?.apiValue,
  };

  @override
  bool operator ==(Object other) =>
      other is BirthProfileForm &&
      other.fullName.trim() == fullName.trim() &&
      other.phone == phone &&
      other.date == date &&
      other.hour == hour &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(fullName.trim(), phone, date, hour, gender);
}

/// Nhóm số điện thoại cho dễ đọc: "0912345678" → "0912 345 678".
String groupPhone(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i == 4 || i == 7) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
