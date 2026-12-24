import '../../../../core/birth/birth_conversion.dart';
import '../../../../core/birth/birth_profile.dart';

/// Lá số lập cho chính người dùng hay cho người thân.
enum ChartSubject { self, relative }

class ChartFormState {
  ChartFormState({
    required this.viewYear,
    this.subject = ChartSubject.self,
    this.fullName = '',
    this.gender = BirthGender.male,
    this.calendar = BirthCalendar.solar,
    this.date,
    this.isLeap = false,
    this.hour,
    this.errorMessage,
  });

  /// Năm xem Lưu Niên (dương lịch).
  final int viewYear;
  final ChartSubject subject;
  final String fullName;
  final BirthGender gender;

  /// Lịch của [date] đang nhập.
  final BirthCalendar calendar;
  final BirthDate? date;

  /// Chỉ có nghĩa khi [calendar] là Âm lịch.
  final bool isLeap;
  final BirthHour? hour;
  final String? errorMessage;

  /// Ngày sinh ở cả hai lịch; null khi chưa chọn ngày hoặc ngày âm không tồn
  /// tại. Tính một lần cho mỗi trạng thái.
  late final BirthConversion? conversion = date == null
      ? null
      : BirthConversion.of(date!, calendar, isLeap: isLeap);

  /// Năm âm lịch của ngày sinh, dùng tính tuổi âm.
  int? get lunarBirthYear => conversion?.lunar.year;

  ChartFormState copyWith({
    int? viewYear,
    ChartSubject? subject,
    String? fullName,
    BirthGender? gender,
    BirthCalendar? calendar,
    BirthDate? date,
    bool clearDate = false,
    bool? isLeap,
    BirthHour? hour,
    bool clearHour = false,
    String? errorMessage,
    bool clearError = false,
  }) => ChartFormState(
    viewYear: viewYear ?? this.viewYear,
    subject: subject ?? this.subject,
    fullName: fullName ?? this.fullName,
    gender: gender ?? this.gender,
    calendar: calendar ?? this.calendar,
    date: clearDate ? null : date ?? this.date,
    isLeap: isLeap ?? this.isLeap,
    hour: clearHour ? null : hour ?? this.hour,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  /// Thông báo lỗi đầu tiên của form, null nếu hợp lệ.
  String? validate({DateTime? now}) {
    final today = now ?? DateTime.now();
    if (fullName.trim().isEmpty) return 'Vui lòng nhập họ và tên đương số.';
    if (date == null) return 'Vui lòng chọn ngày sinh.';
    final converted = conversion;
    if (converted == null) {
      return calendar == BirthCalendar.lunar
          ? 'Ngày âm lịch này không tồn tại. Hãy kiểm tra lại ngày, tháng '
                'và ô "Tháng nhuận".'
          : 'Ngày sinh không hợp lệ.';
    }
    final solar = converted.solar;
    if (DateTime(solar.year, solar.month, solar.day).isAfter(today)) {
      return 'Ngày sinh không thể ở tương lai.';
    }
    if (hour == null) return 'Vui lòng chọn giờ sinh.';
    return null;
  }
}
