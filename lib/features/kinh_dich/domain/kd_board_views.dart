import 'kd_board.dart';
import 'kd_cast.dart';
import 'kd_passage.dart';

/// Bảng Lục Hào của **quẻ biến** để vẽ chung với bảng quẻ chủ. Lục Thân tính
/// theo cung của quẻ chủ (cách luận Lục Hào: hào biến so với Dụng Thần của quẻ
/// chủ), nên không có Phục Thần. Rỗng khi quẻ tĩnh hoặc máy chủ không trả đủ.
List<KdBoardLine> kdBianLines(KdCast cast) {
  if (cast.isStatic) return const [];
  final lines = cast.boardLines;
  if (lines.length != 6 || lines.any((l) => l.bianFull == null)) {
    return const [];
  }
  final roles = {
    for (final s in cast.bianBoard?.lines ?? const <KdSideLine>[])
      s.position: s.roleMarker,
  };
  return [
    for (final l in lines)
      KdBoardLine(
        position: l.position,
        value: l.bianFull!.isYang ? 7 : 8,
        isYang: l.bianFull!.isYang,
        isMoving: false,
        lucThu: l.lucThu,
        ben: l.bianFull!.entry,
        roleMarker: roles[l.position],
        monthStrength: l.bianFull!.monthStrength,
        tsDay: l.bianFull!.tsDay,
        tsMonth: l.bianFull!.tsMonth,
        thanSat: l.bianFull!.thanSat,
        isTuanKhong: l.bianFull!.isTuanKhong,
      ),
  ];
}

/// Nhãn quan hệ hào động → hào biến theo vị trí ("Hồi đầu sinh"…); chỉ có ở
/// hào động và chỉ khi máy chủ nêu quan hệ.
Map<int, String> kdBianTags(KdCast cast) => {
  for (final l in cast.boardLines)
    if (l.isMoving && kdBianRelationLabel(l.bianRelation).isNotEmpty)
      l.position: kdBianRelationLabel(l.bianRelation),
};

/// Bảng Nạp Giáp của **quẻ hỗ** (Lục Thân theo cung của chính quẻ hỗ, có Phục
/// Thần). Lục Thú lấy theo vị trí hào vì tính theo ngày gieo, dùng chung ba
/// quẻ. Rỗng khi máy chủ không trả bảng hỗ.
List<KdBoardLine> kdHoLines(KdCast cast) {
  final side = cast.hoBoard;
  if (side == null || side.lines.length != 6) return const [];
  final thu = {for (final l in cast.boardLines) l.position: l.lucThu};
  return [
    for (final s in side.lines)
      KdBoardLine(
        position: s.position,
        value: s.isYang ? 7 : 8,
        isYang: s.isYang,
        isMoving: false,
        lucThu: thu[s.position] ?? '',
        ben: s.entry,
        phucThan: s.phucThan,
        roleMarker: s.roleMarker,
        monthStrength: s.monthStrength,
        tsDay: s.tsDay,
        tsMonth: s.tsMonth,
        thanSat: s.thanSat,
        isTuanKhong: s.isTuanKhong,
      ),
  ];
}
