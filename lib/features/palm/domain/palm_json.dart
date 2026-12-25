import '../../../core/config/app_config.dart';

/// Đọc JSON của máy chủ chỉ tay một cách chịu lỗi: thiếu trường hoặc sai kiểu
/// thì trả giá trị mặc định thay vì làm cả màn hình hỏng.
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

/// Ảnh sinh trắc học trả về dạng đường dẫn tương đối `/api/v1/palm/media/...`
/// (đã ký, sống ~15 phút): ghép với địa chỉ gốc của máy chủ, không phải địa
/// chỉ `/api` của Dio. Ảnh đã ký nên tải trực tiếp, không cần token.
String? resolvePalmMediaUrl(Object? raw, {String? base}) {
  final path = jsonStringOrNull(raw);
  if (path == null) return null;
  final uri = Uri.tryParse(path);
  if (uri == null) return null;
  if (uri.hasScheme) return path;
  return Uri.parse(base ?? AppConfig.apiBaseUrl).resolveUri(uri).toString();
}
