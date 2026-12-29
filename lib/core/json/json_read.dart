/// Đọc JSON của máy chủ một cách chịu lỗi: thiếu trường hoặc sai kiểu thì trả
/// giá trị mặc định thay vì làm cả màn hình hỏng. Dùng chung cho các mô-đun
/// (Chỉ Tay, Kinh Dịch…).
Map<String, dynamic> jsonMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> jsonMaps(Object? value) => value is List
    ? [
        for (final e in value)
          if (e is Map) Map<String, dynamic>.from(e),
      ]
    : const [];

List<String> jsonStrings(Object? value) => value is List
    ? [
        for (final e in value)
          if (e != null && e.toString().trim().isNotEmpty) e.toString().trim(),
      ]
    : const [];

String jsonString(Object? value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? jsonStringOrNull(Object? value) {
  final text = jsonString(value);
  return text.isEmpty ? null : text;
}

double jsonDouble(Object? value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? fallback;
}

int jsonInt(Object? value, [int fallback = 0]) {
  if (value is num) return value.round();
  return int.tryParse('$value') ?? fallback;
}

int? jsonIntOrNull(Object? value) {
  if (value is num) return value.round();
  return int.tryParse('$value');
}

bool jsonBool(Object? value, [bool fallback = false]) =>
    value is bool ? value : fallback;

DateTime? jsonDate(Object? value) =>
    value == null ? null : DateTime.tryParse('$value');
