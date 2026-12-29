import '../../../core/config/app_config.dart';
import '../../../core/json/json_read.dart';

export '../../../core/json/json_read.dart';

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
