import 'package:flutter/foundation.dart';

import 'palm_analysis.dart';
import 'palm_enums.dart';
import 'palm_json.dart';
import 'palm_reading.dart';

/// Thông tin một lần quét trong lịch sử (và phần đầu của chi tiết lần quét).
@immutable
class PalmScanSummary {
  const PalmScanSummary({
    required this.scanId,
    required this.title,
    required this.isSample,
    required this.gender,
    required this.hand,
    required this.handTypeLabel,
    required this.summaryTitle,
    required this.canChiNapAm,
    required this.formations,
    required this.confidence,
    required this.hasReading,
    required this.isUnlockedFull,
    required this.unlockedThemes,
    required this.hasRoyalPdf,
    this.birthYear,
    this.neonImageUrl,
    this.roiImageUrl,
    this.rawImageUrl,
    this.createdAt,
  });

  factory PalmScanSummary.fromJson(Map<String, dynamic> json) =>
      PalmScanSummary(
        scanId: jsonString(json['scan_id']),
        title: jsonString(json['title_label'], 'Bản Luận Giải Chỉ Tay'),
        isSample: jsonBool(json['is_sample']),
        gender: PalmGender.tryParse(json['gender']),
        hand: PalmHand.tryParse(json['detected_hand']),
        handTypeLabel: jsonString(json['hand_type_label']),
        summaryTitle: jsonString(json['summary_title']),
        canChiNapAm: jsonString(json['can_chi_nap_am']),
        formations: jsonStrings(json['special_formations']),
        confidence: jsonDouble(json['overall_confidence']),
        hasReading: jsonBool(json['has_interpretation']),
        isUnlockedFull: jsonBool(json['is_unlocked_full']),
        unlockedThemes: jsonStrings(json['unlocked_themes']),
        hasRoyalPdf: jsonBool(json['has_royal_pdf']),
        birthYear: jsonIntOrNull(json['birth_year']),
        neonImageUrl: resolvePalmMediaUrl(json['neon_image_url']),
        roiImageUrl: resolvePalmMediaUrl(json['roi_image_url']),
        rawImageUrl: resolvePalmMediaUrl(json['raw_image_url']),
        createdAt: jsonDate(json['created_at']),
      );

  final String scanId;
  final String title;
  final bool isSample;
  final PalmGender? gender;
  final PalmHand? hand;
  final String handTypeLabel;
  final String summaryTitle;
  final String canChiNapAm;
  final List<String> formations;
  final double confidence;
  final bool hasReading;
  final bool isUnlockedFull;
  final List<String> unlockedThemes;
  final bool hasRoyalPdf;
  final int? birthYear;
  final String? neonImageUrl;
  final String? roiImageUrl;
  final String? rawImageUrl;
  final DateTime? createdAt;

  PalmScanSummary copyWith({String? title}) => PalmScanSummary(
    scanId: scanId,
    title: title ?? this.title,
    isSample: isSample,
    gender: gender,
    hand: hand,
    handTypeLabel: handTypeLabel,
    summaryTitle: summaryTitle,
    canChiNapAm: canChiNapAm,
    formations: formations,
    confidence: confidence,
    hasReading: hasReading,
    isUnlockedFull: isUnlockedFull,
    unlockedThemes: unlockedThemes,
    hasRoyalPdf: hasRoyalPdf,
    birthYear: birthYear,
    neonImageUrl: neonImageUrl,
    roiImageUrl: roiImageUrl,
    rawImageUrl: rawImageUrl,
    createdAt: createdAt,
  );
}

/// Chi tiết một lần quét đã lưu: phân tích và luận giải đi kèm (nếu có).
@immutable
class PalmScanDetail {
  const PalmScanDetail({required this.summary, this.analysis, this.reading});

  factory PalmScanDetail.fromJson(Map<String, dynamic> json) {
    final summary = PalmScanSummary.fromJson(json);
    final analysisJson = jsonMap(json['analysis_data']);
    final readingJson = jsonMap(json['interpret_data']);
    return PalmScanDetail(
      summary: summary,
      analysis: analysisJson.isEmpty
          ? null
          : PalmAnalysis.fromJson({
              // `analysis_data` có thể không lặp lại mã quét và ảnh.
              'scan_id': summary.scanId,
              'neon_image_url': json['neon_image_url'],
              'roi_image_url': json['roi_image_url'],
              ...analysisJson,
            }),
      reading: readingJson.isEmpty ? null : PalmReading.fromJson(readingJson),
    );
  }

  final PalmScanSummary summary;
  final PalmAnalysis? analysis;
  final PalmReading? reading;
}

@immutable
class PalmHistoryPage {
  const PalmHistoryPage({
    required this.items,
    required this.total,
    required this.offset,
  });

  factory PalmHistoryPage.fromJson(Map<String, dynamic> json) {
    final items = jsonMaps(
      json['items'],
    ).map(PalmScanSummary.fromJson).where((s) => s.scanId.isNotEmpty).toList();
    return PalmHistoryPage(
      items: items,
      total: jsonInt(json['total'], items.length),
      offset: jsonInt(json['offset']),
    );
  }

  final List<PalmScanSummary> items;
  final int total;
  final int offset;

  bool get hasMore => offset + items.length < total;
}
