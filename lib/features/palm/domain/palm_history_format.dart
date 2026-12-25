import 'palm_enums.dart';
import 'palm_scan.dart';

/// Độ dài tối đa của tên lần quét do người dùng đặt.
const palmTitleMaxLength = 60;

/// Tên hiển thị: tên người dùng đặt, nếu trống thì tên mặc định của máy chủ.
String palmScanTitle(PalmScanSummary scan) {
  final title = scan.title.trim();
  return title.isEmpty ? 'Bản Luận Giải Chỉ Tay' : title;
}

/// "Tay trái · Tiên Thiên" (nếu biết tay và giới tính), ngược lại chuỗi rỗng.
String palmScanHandLabel(PalmScanSummary scan) {
  final hand = scan.hand;
  if (hand == null) return '';
  final side = hand == PalmHand.left ? 'Tay trái' : 'Tay phải';
  final gender = scan.gender;
  return gender == null ? side : '$side · ${handNatureLabel(gender, hand)}';
}

/// Ngày giờ quét theo giờ máy: "25/12/2026 · 09:05".
String palmScanDateLabel(PalmScanSummary scan) {
  final at = scan.createdAt?.toLocal();
  if (at == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(at.day)}/${two(at.month)}/${at.year} · '
      '${two(at.hour)}:${two(at.minute)}';
}

/// Ngày quét ngắn gọn: "25/12/2026".
String palmScanDayLabel(PalmScanSummary scan) {
  final label = palmScanDateLabel(scan);
  final cut = label.indexOf(' · ');
  return cut < 0 ? label : label.substring(0, cut);
}

/// Dòng phụ của thẻ: tay · ngày (không kèm giờ để khỏi bị cắt chữ).
String palmScanSubtitle(PalmScanSummary scan) => [
  palmScanHandLabel(scan),
  palmScanDayLabel(scan),
].where((e) => e.isNotEmpty).join(' · ');

/// Lọc theo từ khoá: tên, tay, nạp âm, tiêu đề tóm tắt. Không phân biệt hoa
/// thường; từ khoá rỗng trả về nguyên danh sách.
List<PalmScanSummary> searchPalmScans(
  List<PalmScanSummary> scans,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return scans;
  return List.unmodifiable(
    scans.where(
      (s) => [
        palmScanTitle(s),
        palmScanHandLabel(s),
        s.canChiNapAm,
        s.summaryTitle,
        s.handTypeLabel,
      ].any((v) => v.toLowerCase().contains(text)),
    ),
  );
}
