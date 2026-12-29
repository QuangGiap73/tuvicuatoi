import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_board.dart';
import 'kd_calendar.dart';
import 'kd_cast_request.dart';
import 'kd_hexagram.dart';
import 'kd_hexagram_detail.dart';

/// Lời chỉ dẫn đọc Chu Hy: đọc hào từ hay quái từ của quẻ nào.
@immutable
class KdChuHyTarget {
  const KdChuHyTarget({
    required this.scope,
    required this.hexagramId,
    this.line,
  });

  factory KdChuHyTarget.fromJson(Map<String, dynamic> json) => KdChuHyTarget(
    scope: jsonString(json['scope']),
    hexagramId: jsonInt(json['hexagramId']),
    line: jsonIntOrNull(json['line']),
  );

  static KdChuHyTarget? tryParse(Object? raw) => raw is Map
      ? KdChuHyTarget.fromJson(Map<String, dynamic>.from(raw))
      : null;

  /// `ben_line` (hào từ của bản quái), `ben_guaci`, `bian_guaci`…
  final String scope;
  final int hexagramId;

  /// Hào được chỉ định khi [scope] là hào từ.
  final int? line;

  bool get isLine => line != null;
}

/// Phép Chu Hy: luận theo số hào động.
@immutable
class KdChuHy {
  const KdChuHy({
    required this.movingLines,
    required this.staticLines,
    required this.ruleSummary,
    this.primary,
    this.secondary,
  });

  factory KdChuHy.fromJson(Map<String, dynamic> json) => KdChuHy(
    movingLines: _ints(json['movingLines']),
    staticLines: _ints(json['staticLines']),
    ruleSummary: jsonString(json['ruleSummary']),
    primary: KdChuHyTarget.tryParse(json['primary']),
    secondary: KdChuHyTarget.tryParse(json['secondary']),
  );

  final List<int> movingLines;
  final List<int> staticLines;

  /// "1 hào động (Hào 3): đọc Hào từ của hào động trên Bản quái làm chủ…".
  final String ruleSummary;

  /// Phần đọc chính; [secondary] là phần tham khảo thêm (có thể không có).
  final KdChuHyTarget? primary;
  final KdChuHyTarget? secondary;
}

/// Phân tích Thể – Dụng (Mai Hoa). Chỉ giữ phần đủ dùng; toàn bộ dữ liệu gốc
/// vẫn nằm trong [KdCast.raw].
@immutable
class KdTiYong {
  const KdTiYong({required this.applicable, this.reason = '', this.stages});

  factory KdTiYong.fromJson(Map<String, dynamic> json) => KdTiYong(
    applicable: jsonBool(json['applicable']),
    reason: jsonString(json['reason']),
    stages: [
      for (final key in const [
        'benStage',
        'hoLowerStage',
        'hoUpperStage',
        'bianStage',
      ])
        if (json[key] is Map) KdTiYongStage.fromJson(key, jsonMap(json[key])),
    ],
  );

  /// Có phân Thể – Dụng được không (cần đúng một quái có hào động).
  final bool applicable;

  /// Lý do khi không áp dụng.
  final String reason;
  final List<KdTiYongStage>? stages;
}

@immutable
class KdTiYongStage {
  const KdTiYongStage({
    required this.key,
    required this.relation,
    required this.fortune,
    required this.score,
  });

  factory KdTiYongStage.fromJson(String key, Map<String, dynamic> json) =>
      KdTiYongStage(
        key: key,
        relation: jsonString(json['relation']),
        fortune: jsonString(json['fortune']),
        score: jsonDouble(json['score']),
      );

  /// `benStage`, `hoLowerStage`, `hoUpperStage`, `bianStage`.
  final String key;
  final String relation;

  /// "Tiểu Cát", "Đại Cát"…
  final String fortune;
  final double score;
}

/// Kinh văn của ba quẻ trong lá quẻ.
@immutable
class KdCastContent {
  const KdCastContent({this.ben, this.ho, this.bian});

  factory KdCastContent.fromJson(Map<String, dynamic> json) => KdCastContent(
    ben: KdHexagramDetail.tryParse(json['benQuai']),
    ho: KdHexagramDetail.tryParse(json['hoQuai']),
    bian: KdHexagramDetail.tryParse(json['bianQuai']),
  );

  final KdHexagramDetail? ben;
  final KdHexagramDetail? ho;
  final KdHexagramDetail? bian;
}

/// Kết quả lập quẻ (Giai đoạn 1: miễn phí, do máy chủ tính). Một mô hình dùng
/// cho gieo mới, quẻ từ thư viện và quẻ đã lưu.
@immutable
class KdCast {
  const KdCast({
    required this.method,
    required this.lines,
    required this.movingLines,
    required this.calendar,
    required this.ben,
    required this.bian,
    required this.ho,
    required this.thac,
    required this.tong,
    required this.boardLines,
    required this.chuHy,
    required this.tiYong,
    required this.content,
    required this.raw,
    this.benPalace,
    this.benThanChi = '',
    this.benMotto = '',
    this.bianMotto = '',
    this.missingLucThan = const [],
    this.hoBoard,
    this.bianBoard,
    this.formattedTable = '',
  });

  /// Đọc phần `data` của `POST /kinh-dich/cast` (hoặc `readingPayload` đã lưu).
  /// Ném [FormatException] khi thiếu hẳn phần cốt lõi (6 hào hoặc bản quái).
  factory KdCast.fromJson(Map<String, dynamic> json) {
    final casting = jsonMap(json['casting']);
    final board = jsonMap(json['lucHaoBoard']);
    final transformations = jsonMap(board['transformations']);
    final lines = _ints(casting['lines']);
    final benRaw = transformations['benQuai'];
    if (lines.length != 6 || benRaw is! Map) {
      throw const FormatException('Lá quẻ thiếu 6 hào hoặc bản quái.');
    }
    KdHexagram hex(String key, KdHexagram fallback) {
      final raw = transformations[key];
      return raw is Map
          ? KdHexagram.fromJson(Map<String, dynamic>.from(raw))
          : fallback;
    }

    final ben = KdHexagram.fromJson(Map<String, dynamic>.from(benRaw));
    final palace = board['palace'];
    return KdCast(
      method:
          KdMethod.tryParse(jsonStringOrNull(casting['method'])) ??
          KdMethod.threeCoins,
      lines: lines,
      movingLines: _ints(transformations['movingLines']),
      calendar: KdCalendar.fromJson(jsonMap(json['calendar'])),
      ben: ben,
      // Quẻ tĩnh: máy chủ trả biến quái trùng bản quái.
      bian: hex('bianQuai', ben),
      ho: hex('hoQuai', ben),
      thac: hex('thacQuai', ben),
      tong: hex('tongQuai', ben),
      benPalace: palace is Map
          ? KdPalaceInfo.fromJson(Map<String, dynamic>.from(palace))
          : ben.palace,
      benThanChi: jsonString(board['benQuaiThanChi']),
      benMotto: jsonString(board['benMotto']),
      bianMotto: jsonString(board['bianMotto']),
      missingLucThan: jsonStrings(board['missingLucThan']),
      boardLines: [
        for (final l in jsonMaps(board['lines'])) KdBoardLine.fromJson(l),
      ],
      hoBoard: KdBoardSide.tryParse(board['hoBoard']),
      bianBoard: KdBoardSide.tryParse(board['bianBoard']),
      chuHy: KdChuHy.fromJson(jsonMap(json['chuHy'])),
      tiYong: KdTiYong.fromJson(jsonMap(json['tiYong'])),
      content: KdCastContent.fromJson(jsonMap(json['content'])),
      formattedTable: jsonString(json['formattedLucHaoTable']),
      raw: json,
    );
  }

  /// Đọc cả thân phản hồi `{success, data}` hoặc chỉ phần `data`.
  static KdCast fromBody(Object? body) {
    final root = jsonMap(body);
    final data = root['data'];
    return KdCast.fromJson(data is Map ? jsonMap(data) : root);
  }

  final KdMethod method;

  /// 6 hào đã gieo, hào 1 trước; mỗi hào là 6, 7, 8 hoặc 9.
  final List<int> lines;

  /// Các hào động (1..6); rỗng là quẻ tĩnh.
  final List<int> movingLines;
  final KdCalendar calendar;
  final KdHexagram ben;
  final KdHexagram bian;
  final KdHexagram ho;
  final KdHexagram thac;
  final KdHexagram tong;
  final KdPalaceInfo? benPalace;
  final String benThanChi;

  /// Câu tượng của bản quái / biến quái ("Nhật Lệ Trung Thiên").
  final String benMotto;
  final String bianMotto;
  final List<String> missingLucThan;

  /// Bảng Lục Hào của bản quái, 6 hào (hào 1 trước).
  final List<KdBoardLine> boardLines;
  final KdBoardSide? hoBoard;
  final KdBoardSide? bianBoard;
  final KdChuHy chuHy;
  final KdTiYong tiYong;
  final KdCastContent content;

  /// Bảng Lục Hào dạng chữ thuần (để sao chép / đưa cho AI).
  final String formattedTable;

  /// Toàn bộ `data` gốc của máy chủ: **gửi nguyên khi lưu vào sổ quẻ**
  /// (`readingPayload`), để mở lại không cần tính lại.
  final Map<String, dynamic> raw;

  bool get isStatic => movingLines.isEmpty;
  bool get hasMoving => movingLines.isNotEmpty;
}

List<int> _ints(Object? value) => value is List
    ? [
        for (final e in value)
          if (e is num) e.round(),
      ]
    : const [];
