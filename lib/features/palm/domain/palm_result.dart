import 'dart:ui' show Color, Offset;

import 'package:flutter/foundation.dart';

import 'palm_analysis.dart';
import 'palm_enums.dart';
import 'palm_geometry.dart';
import 'palm_reading.dart';
import 'palm_scan.dart';

/// Màu 4 đường theo thiết kế (chú thích Sinh · Trí · Tâm · Định Mệnh).
Color palmLineColor(PalmLineCode code) => switch (code) {
  PalmLineCode.life => const Color(0xFFF87171),
  PalmLineCode.head => const Color(0xFFF0D388),
  PalmLineCode.heart => const Color(0xFF6EE7B7),
  PalmLineCode.fate => const Color(0xFF7DD3FC),
  PalmLineCode.other => const Color(0xFFD4AF37),
};

/// Một đường đã chuẩn bị sẵn để vẽ: toạ độ ở khung ROI 512×512, đã cắt phần
/// quay ngược. Tính một lần khi có kết quả, không tính lại mỗi lần vẽ.
@immutable
class PalmDrawLine {
  const PalmDrawLine({
    required this.code,
    required this.color,
    required this.points,
    required this.name,
    required this.descriptor,
    required this.meaning,
  });

  final PalmLineCode code;
  final Color color;
  final List<Offset> points;

  /// "Sinh Đạo", "Trí Đạo"...
  final String name;

  /// Đặc điểm ngắn: "Dài, sâu rõ".
  final String descriptor;
  final String meaning;
}

/// Mọi thứ màn kết quả cần: phân tích đường nét + luận giải + thông tin tay.
/// Dựng từ lần quét vừa xong hoặc từ lần quét đã lưu (`GET /palm/scans/{id}`).
@immutable
class PalmResultData {
  PalmResultData({
    required this.scanId,
    required this.analysis,
    required this.reading,
    this.title = '',
    this.hand,
    this.gender,
    this.roiImageUrl,
    this.neonImageUrl,
  });

  /// Lần quét đã lưu thiếu phân tích hoặc luận giải thì không dựng được.
  static PalmResultData? fromDetail(PalmScanDetail detail) {
    final analysis = detail.analysis;
    final reading = detail.reading;
    if (analysis == null || reading == null) return null;
    final summary = detail.summary;
    return PalmResultData(
      scanId: summary.scanId,
      analysis: analysis,
      reading: reading,
      title: summary.title,
      hand: summary.hand,
      gender: summary.gender,
      roiImageUrl: analysis.roiImageUrl ?? summary.roiImageUrl,
      neonImageUrl: analysis.neonImageUrl ?? summary.neonImageUrl,
    );
  }

  /// Cùng lần quét với bài luận giải mới (sau khi mở khóa).
  PalmResultData withReading(PalmReading reading) => PalmResultData(
    scanId: scanId,
    analysis: analysis,
    reading: reading,
    title: title,
    hand: hand,
    gender: gender,
    roiImageUrl: roiImageUrl,
    neonImageUrl: neonImageUrl,
  );

  final String scanId;
  final PalmAnalysis analysis;
  final PalmReading reading;
  final String title;
  final PalmHand? hand;
  final PalmGender? gender;
  final String? roiImageUrl;
  final String? neonImageUrl;

  /// "Tay trái · Tiên Thiên" (chỉ khi biết cả tay lẫn giới tính).
  String? get handLabel {
    final hand = this.hand;
    if (hand == null) return null;
    final gender = this.gender;
    return gender == null
        ? hand.label
        : '${hand.label} · ${handNatureLabel(gender, hand)}';
  }

  /// Đường gần điểm chạm nhất ([roiPoint] trong khung ROI 512×512), hoặc
  /// `null` nếu không đường nào trong [tolerance] pixel.
  PalmLineCode? lineAt(Offset roiPoint, {double tolerance = 24}) {
    PalmLineCode? best;
    var bestDistance = tolerance;
    for (final line in drawLines) {
      final d = distanceToPolyline(roiPoint, line.points);
      if (d <= bestDistance) {
        bestDistance = d;
        best = line.code;
      }
    }
    return best;
  }

  /// Bốn đường theo thứ tự Sinh · Trí · Tâm · Định Mệnh, sẵn sàng để vẽ.
  late final List<PalmDrawLine> drawLines = _prepare();

  List<PalmDrawLine> _prepare() {
    const order = [
      PalmLineCode.life,
      PalmLineCode.head,
      PalmLineCode.heart,
      PalmLineCode.fate,
    ];
    final result = <PalmDrawLine>[];
    for (final code in order) {
      final line = analysis.line(code);
      if (line == null) continue;
      final points = trimRetrace(line.points);
      if (points.length < 2) continue;
      result.add(
        PalmDrawLine(
          code: code,
          color: palmLineColor(code),
          points: [for (final p in points) Offset(p.x, p.y)],
          name: code.shortName,
          descriptor: line.lengthCategory,
          meaning: line.meaning,
        ),
      );
    }
    return result;
  }
}
