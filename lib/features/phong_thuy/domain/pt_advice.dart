import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'pt_advice_texts.dart';
import 'pt_entitlement.dart';
import 'pt_room_rating.dart';

export 'pt_advice_texts.dart';

/// Một phần của bài tư vấn (thường có 4 phần đánh số).
@immutable
class PtAdviceSection {
  const PtAdviceSection({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;
}

final _numbered = RegExp(r'^(\d+)\.\s*([^:\n]{4,85}):\s*(.+)$', dotAll: true);
final _blank = RegExp(r'\n{2,}');
final _leadNumber = RegExp(r'^\d+\.\s*');

/// Tách bài tư vấn thành các phần như bản web: ngắt theo dòng trống; mỗi đoạn
/// dạng "1. Tiêu đề: nội dung" thành (số, tiêu đề, nội dung); đoạn không đúng
/// dạng lấy tiêu đề mặc định theo thứ tự (hoặc "Gợi ý số N").
List<PtAdviceSection> ptParseAdvice(String text) {
  final chunks = text
      .split(_blank)
      .map((c) => c.trim())
      .where((c) => c.isNotEmpty)
      .toList();
  return [
    for (var i = 0; i < chunks.length; i++)
      if (_numbered.firstMatch(chunks[i]) case final m?)
        PtAdviceSection(
          number: m.group(1)!,
          title: m.group(2)!.trim(),
          body: m.group(3)!.trim(),
        )
      else
        PtAdviceSection(
          number: '${i + 1}',
          title: i < ptAdviceSectionTitles.length
              ? ptAdviceSectionTitles[i]
              : 'Gợi ý số ${i + 1}',
          body: chunks[i].replaceFirst(_leadNumber, '').trim(),
        ),
  ];
}

/// Đánh giá một phòng do **máy chủ** tính (kèm bài tư vấn).
@immutable
class PtServerRoom {
  const PtServerRoom({
    required this.roomType,
    required this.roomName,
    required this.degree,
    required this.direction,
    required this.rating,
    required this.ratingLabel,
    required this.isCompatibleWithAge,
  });

  factory PtServerRoom.fromJson(Map<String, dynamic> json) => PtServerRoom(
    roomType: jsonString(json['roomType']),
    roomName: jsonString(json['roomName']),
    degree: jsonDouble(json['degree']),
    direction: jsonString(json['direction']),
    rating: PtRating.parse(jsonStringOrNull(json['rating'])),
    ratingLabel: jsonString(json['ratingLabel']),
    isCompatibleWithAge: json['isCompatibleWithAge'] is bool
        ? json['isCompatibleWithAge'] as bool
        : null,
  );

  final String roomType;
  final String roomName;
  final double degree;
  final String direction;
  final PtRating? rating;
  final String ratingLabel;
  final bool? isCompatibleWithAge;
}

/// Kết quả `POST /phong-thuy/advise/`.
@immutable
class PtAdvice {
  const PtAdvice({
    required this.adviceText,
    required this.sections,
    required this.mode,
    required this.coinCost,
    required this.chargeSource,
    required this.rooms,
    this.model,
    this.totalScore,
    this.billing,
  });

  factory PtAdvice.fromJson(Map<String, dynamic> json) {
    final text = jsonString(json['advice_for_homeowner']);
    final billing = jsonMap(json['billing']);
    final scores = jsonMap(jsonMap(json['analysis'])['scores']);
    return PtAdvice(
      adviceText: text,
      sections: ptParseAdvice(text),
      mode: jsonString(json['mode']),
      model: jsonStringOrNull(json['model']),
      coinCost: jsonInt(json['coinCost']),
      chargeSource: PtChargeSource.parse(
        jsonStringOrNull(json['chargeSource']),
      ),
      totalScore: jsonIntOrNull(scores['totalScore']),
      rooms: [
        for (final m in jsonMaps(json['evaluatedRooms']))
          PtServerRoom.fromJson(m),
      ],
      billing: billing.isEmpty ? null : PtEntitlement.fromJson(billing),
    );
  }

  /// Bài tư vấn nguyên văn và đã tách phần.
  final String adviceText;
  final List<PtAdviceSection> sections;

  /// "ai" khi do AI viết, hoặc bản hướng dẫn chuẩn hóa dự phòng.
  final String mode;
  final String? model;

  /// Xu đã trừ (0 nếu dùng lượt miễn phí / combo) và nguồn trừ.
  final int coinCost;
  final PtChargeSource chargeSource;
  final int? totalScore;
  final List<PtServerRoom> rooms;

  /// Quyền lợi mới nhất sau khi trừ.
  final PtEntitlement? billing;

  bool get isAi => mode == 'ai';
}
