import '../../../core/widgets/heritage/hexagram_glyph.dart';
import 'kd_cast.dart';
import 'kd_cast_request.dart';
import 'kd_reading.dart';

/// Các hào của lá quẻ đã lưu (hào 1 trước), kèm dấu hào động từ giá trị gieo.
List<YaoMark> kdReadingYaos(KdReadingSummary reading) => [
  for (final v in reading.lines) YaoMark.fromValue(v),
];

String _two(int v) => v.toString().padLeft(2, '0');

/// Ngày gieo để hiện trên thẻ: ưu tiên chuỗi máy chủ định dạng sẵn (có âm
/// lịch), nếu thiếu thì tự định dạng ngày giờ gieo.
String kdReadingDateLabel(KdReadingSummary reading) {
  if (reading.castAtDisplay.trim().isNotEmpty) {
    return reading.castAtDisplay.trim();
  }
  final at = (reading.castAt ?? reading.createdAt)?.toLocal();
  if (at == null) return '';
  return '${_two(at.day)}/${_two(at.month)}/${at.year} '
      '${_two(at.hour)}:${_two(at.minute)}';
}

/// "Bản → Biến", hoặc chỉ tên quẻ khi không có hào động.
String kdReadingTitle(KdReadingSummary reading) {
  final ben = reading.benHexagramName.trim();
  final bian = reading.bianHexagramName.trim();
  if (!reading.changes || bian.isEmpty) return ben;
  return '$ben → $bian';
}

/// Tìm trong các quẻ đã tải: câu hỏi, tên quẻ, lĩnh vực, ngày. Không phân biệt
/// hoa thường; từ khóa rỗng trả nguyên danh sách.
List<KdReadingSummary> searchKdReadings(
  List<KdReadingSummary> items,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return items;
  bool match(String value) => value.toLowerCase().contains(text);
  return List.unmodifiable(
    items.where(
      (r) =>
          match(r.question) ||
          match(r.benHexagramName) ||
          match(r.bianHexagramName) ||
          match(r.domainLabel) ||
          match(r.summaryNote) ||
          match(kdReadingDateLabel(r)),
    ),
  );
}

/// Dựng lại tham số gieo từ lá quẻ đã lưu để vẫn luận giải được. Mai Hoa chưa
/// có đủ dữ liệu gốc (số / giờ nhập) nên trả `null`: lá quẻ đó chỉ xem lại.
KdCastRequest? kdRequestFromCast(KdCast cast) {
  final lines = cast.lines;
  if (lines.length != 6) return null;
  final at = cast.calendar.timestamp;
  return switch (cast.method) {
    KdMethod.threeCoins => KdCastRequest.threeCoins(lines, timestamp: at),
    KdMethod.yarrowStalks => KdCastRequest.yarrow(lines, timestamp: at),
    _ => null,
  };
}
