import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_cast.dart';
import 'kd_cast_request.dart';
import 'kd_interpretation.dart';

/// Một lá quẻ trong Sổ quẻ (danh sách).
@immutable
class KdReadingSummary {
  const KdReadingSummary({
    required this.id,
    required this.question,
    required this.method,
    required this.lines,
    required this.benHexagramId,
    required this.benHexagramName,
    required this.bianHexagramId,
    required this.bianHexagramName,
    this.domain,
    this.domainLabel = '',
    this.summaryNote = '',
    this.hasInterpretation = false,
    this.castAt,
    this.castAtDisplay = '',
    this.createdAt,
  });

  factory KdReadingSummary.fromJson(Map<String, dynamic> json) =>
      KdReadingSummary(
        id: jsonString(json['id']),
        question: jsonString(json['question']),
        method:
            KdMethod.tryParse(jsonStringOrNull(json['method'])) ??
            KdMethod.threeCoins,
        lines: [
          if (json['lines'] is List)
            for (final e in json['lines'] as List)
              if (e is num) e.round(),
        ],
        benHexagramId: jsonInt(json['benHexagramId']),
        benHexagramName: jsonString(json['benHexagramName']),
        bianHexagramId: jsonInt(json['bianHexagramId']),
        bianHexagramName: jsonString(json['bianHexagramName']),
        domain: KdDomain.tryParse(jsonStringOrNull(json['domain'])),
        domainLabel: jsonString(json['domainLabel']),
        summaryNote: jsonString(json['summaryNote']),
        hasInterpretation: jsonBool(json['hasInterpretation']),
        castAt: jsonDate(json['castAt']),
        castAtDisplay: jsonString(json['castAtDisplay']),
        createdAt: jsonDate(json['createdAt']),
      );

  final String id;
  final String question;
  final KdMethod method;
  final List<int> lines;
  final int benHexagramId;
  final String benHexagramName;
  final int bianHexagramId;
  final String bianHexagramName;
  final KdDomain? domain;
  final String domainLabel;

  /// Ghi chú ngắn của người dùng.
  final String summaryNote;
  final bool hasInterpretation;
  final DateTime? castAt;

  /// Ngày hiển thị do máy chủ định dạng ("14/03 ÂL · 01/05/2026"), có thể rỗng.
  final String castAtDisplay;
  final DateTime? createdAt;

  /// Quẻ có hào động (bản quái khác biến quái).
  bool get changes => benHexagramId != bianHexagramId;
}

/// Quẻ đã lưu, đầy đủ: kèm lá quẻ gốc và bài luận giải.
@immutable
class KdReadingDetail {
  const KdReadingDetail({
    required this.summary,
    required this.interpretation,
    this.cast,
  });

  factory KdReadingDetail.fromJson(Map<String, dynamic> json) {
    KdCast? cast;
    final payload = json['readingPayload'];
    if (payload is Map) {
      try {
        cast = KdCast.fromJson(Map<String, dynamic>.from(payload));
      } on FormatException {
        // Dữ liệu lưu cũ/thiếu: vẫn xem được câu hỏi và bài luận giải.
      }
    }
    return KdReadingDetail(
      summary: KdReadingSummary.fromJson(json),
      interpretation: jsonString(json['interpretation']),
      cast: cast,
    );
  }

  /// Đọc cả thân phản hồi `{success, data}` hoặc chỉ phần `data`.
  static KdReadingDetail fromBody(Object? body) {
    final root = jsonMap(body);
    final data = root['data'];
    return KdReadingDetail.fromJson(data is Map ? jsonMap(data) : root);
  }

  final KdReadingSummary summary;
  final String interpretation;

  /// `null` nếu `readingPayload` thiếu hoặc không đọc được.
  final KdCast? cast;
}

/// Một trang của Sổ quẻ.
@immutable
class KdReadingPage {
  const KdReadingPage({
    required this.items,
    required this.total,
    required this.totalAll,
    required this.page,
    required this.pageSize,
    this.countsByDomain = const {},
    this.countsByMethod = const {},
  });

  factory KdReadingPage.fromJson(Map<String, dynamic> json) {
    Map<String, int> counts(Object? raw) => {
      for (final e in jsonMap(raw).entries) e.key: jsonInt(e.value),
    };
    final items = [
      for (final m in jsonMaps(json['items'])) KdReadingSummary.fromJson(m),
    ];
    return KdReadingPage(
      items: items,
      total: jsonInt(json['total'], items.length),
      totalAll: jsonInt(json['totalAll'], items.length),
      page: jsonInt(json['page'], 1),
      pageSize: jsonInt(json['pageSize'], items.length),
      countsByDomain: counts(json['countsByDomain']),
      countsByMethod: counts(json['countsByMethod']),
    );
  }

  final List<KdReadingSummary> items;

  /// Số quẻ khớp bộ lọc / tổng số quẻ của người dùng.
  final int total;
  final int totalAll;
  final int page;
  final int pageSize;
  final Map<String, int> countsByDomain;
  final Map<String, int> countsByMethod;

  bool get hasMore => page * pageSize < total;
}

/// Nội dung lưu một lá quẻ vào Sổ quẻ.
@immutable
class KdSaveRequest {
  const KdSaveRequest({
    required this.cast,
    required this.question,
    this.domain,
    this.interpretation,
    this.id,
    this.summaryNote,
  });

  final KdCast cast;
  final String question;
  final KdDomain? domain;

  /// Bài luận giải nếu đã mở khóa.
  final String? interpretation;

  /// Mã quẻ đã lưu để cập nhật (thêm bài luận giải) thay vì tạo mới.
  final String? id;
  final String? summaryNote;

  Map<String, Object> toJson() => {
    'id': ?id,
    'question': question.trim(),
    if (domain != null && domain != KdDomain.auto) ...{
      'domain': domain!.api,
      'domainLabel': domain!.label,
    },
    'method': cast.method.api,
    'lines': cast.lines,
    'benHexagramId': cast.ben.id,
    'benHexagramName': cast.ben.hanVietName,
    'bianHexagramId': cast.bian.id,
    'bianHexagramName': cast.bian.hanVietName,
    'summaryNote': ?summaryNote,
    'readingPayload': cast.raw,
    'interpretation': ?interpretation,
    if (cast.calendar.timestamp != null)
      'castAt': isoWithOffset(cast.calendar.timestamp!),
  };
}
