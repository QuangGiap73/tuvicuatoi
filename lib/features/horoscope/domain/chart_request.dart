class ChartRequest {
  const ChartRequest({
    required this.name,
    required this.gender,
    required this.day,
    required this.month,
    required this.year,
    required this.hour,
    required this.calendarType,
    this.viewYear,
  });

  final String name;
  final String gender;
  final int day;
  final int month;
  final int year;
  final int hour;
  final String calendarType;

  /// Năm xem Lưu Niên người dùng chọn ở form. Máy chủ không nhận trường này
  /// khi an sao; màn lá số dùng nó để chọn năm hạn hiển thị nên không đưa vào
  /// [toJson].
  final int? viewYear;

  Map<String, Object> toJson() => {
    'name': name.trim(),
    'gender': gender,
    'day': day,
    'month': month,
    'year': year,
    'hour': hour,
    'calendarType': calendarType,
  };
}
