import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_analysis.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_grid_guidance.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_rating.dart';

import 'pt_fixtures.dart';

Map<String, dynamic> _data(String name) =>
    Map<String, dynamic>.from(ptAnalyzeResponse(name)['data'] as Map);

PtAnalysis analysisOf(String name) => PtAnalysis.fromJson(_data(name));

/// Dựng phân tích từ mẫu thật nhưng đặt lại sao của cung [palace] và Du Niên
/// của cung đó ([fit] null = chưa có gia chủ).
PtAnalysis scenario({
  required String palace,
  required int shan,
  required int xiang,
  required int annual,
  required bool? fit,
}) {
  final data = _data('analyze_example_van9');
  final palaces = Map<String, dynamic>.from(
    (data['huyenKhong'] as Map)['palaces'] as Map,
  );
  palaces[palace] = {
    ...Map<String, dynamic>.from(palaces[palace] as Map),
    'shanStar': shan,
    'xiangStar': xiang,
    'annualStar': annual,
  };
  (data['huyenKhong'] as Map)['palaces'] = palaces;
  if (fit == null) {
    data.remove('cungPhi');
  } else {
    final cung = Map<String, dynamic>.from(data['cungPhi'] as Map);
    final by = Map<String, dynamic>.from(cung['duNienByPalace'] as Map);
    by[palace] = {
      ...Map<String, dynamic>.from(by[palace] as Map),
      'isAuspicious': fit,
    };
    cung['duNienByPalace'] = by;
    data['cungPhi'] = cung;
  }
  return PtAnalysis.fromJson(data);
}

void main() {
  group('Nhãn 9 góc', () {
    PtPalaceStars palaceOf(String p, [String name = 'analyze_full']) =>
        analysisOf(name).huyenKhong.palaces[p]!;

    test('Vận 8: từng cung của mẫu thật ra đúng nhãn', () {
      const expected = {
        'Càn': PtGridTone.quiet, // Sơn tinh 5
        'Chấn': PtGridTone.quiet, // Hướng tinh 5
        'Ly': PtGridTone.quiet, // 8 – 8 nhưng Lưu niên 2026 là 5
        'Cấn': PtGridTone.good, // Hướng tinh 9 = Vận kế
        'Khảm': PtGridTone.good, // Sơn tinh 9
        'Trung': PtGridTone.study, // 4 + 1
        'Đoài': PtGridTone.normal,
        'Khôn': PtGridTone.normal,
        'Tốn': PtGridTone.normal,
      };
      expected.forEach((palace, tone) {
        final g = ptGridGuidance(palaceOf(palace), 8);
        expect(g.tone, tone, reason: palace);
        expect(g.advice, isNotEmpty);
        expect(g.badge, isNotEmpty);
        expect(g.compactBadge, isNotEmpty);
      });
    });

    test('Ngũ Hoàng thắng mọi nhãn khác; chỉ nhãn tốt nhất là isBest', () {
      // Cung Ly mẫu Vận 8 có Sơn 8, Hướng 8 nhưng Lưu niên 5 → yên tĩnh.
      final ly = palaceOf('Ly');
      expect(ly.annualStar, 5);
      expect(ptGridGuidance(ly, 8).tone, PtGridTone.quiet);
      expect(ptGridGuidance(ly, 8).isBest, isFalse);
      // Cùng cung nhưng Lưu niên khác 5 thì thành "tốt nhất" (đương vận 8).
      final best = scenario(
        palace: 'Ly',
        shan: 8,
        xiang: 8,
        annual: 7,
        fit: true,
      ).huyenKhong.palaces['Ly']!;
      expect(ptGridGuidance(best, 8).isBest, isTrue);
      expect(ptGridGuidance(best, 7).isBest, isFalse);
    });
  });

  group('Đánh giá phòng', () {
    test('khớp ví dụ trong tài liệu API `advise` (chủ nhà 1994, Vận 9)', () {
      final a = analysisOf('analyze_example_van9');
      final kitchen = ptEvaluateRoom(
        roomType: PtRoomType.kitchen,
        degree: 225,
        analysis: a,
      )!;
      expect(kitchen.rating, PtRating.ratTot);
      expect(kitchen.rating.label, 'Rất tốt');
      expect(kitchen.duNien!.name, 'Diên Niên');
      expect(kitchen.directionName, 'Tây Nam');
      expect(kitchen.isCompatibleWithAge, isTrue);

      final bedroom = ptEvaluateRoom(
        roomType: PtRoomType.bedroom,
        degree: 180,
        analysis: a,
      )!;
      expect(bedroom.rating, PtRating.nenDieuChinh);
      expect(bedroom.duNien!.name, 'Tuyệt Mệnh');
      expect(bedroom.directionName, 'Nam');
      expect(bedroom.isCompatibleWithAge, isFalse);

      // Phòng khách 180° cùng cung Ly có Ngũ Hoàng (Lưu niên 5) nên công thức
      // của web cho "Nên điều chỉnh". Lời văn trong tài liệu API ghi "Khá ổn"
      // (không có trong `evaluatedRooms` của chính ví dụ đó) — chưa thể xác
      // nhận bên nào đúng nếu không gọi `advise` (tốn Xu), xem kế hoạch.
      final living = ptEvaluateRoom(
        roomType: PtRoomType.livingRoom,
        degree: 180,
        analysis: a,
      )!;
      expect(living.rating, PtRating.nenDieuChinh);
      expect(living.hasHeavyEarthSat, isTrue);
      expect(living.directionName, 'Nam');
    });

    test('gợi ý xoay: phòng ngủ 180° nên xoay sang Tây Nam (~225°)', () {
      final a = analysisOf('analyze_example_van9');
      final r = ptEvaluateRoom(
        roomType: PtRoomType.bedroom,
        degree: 180,
        analysis: a,
      )!;
      expect(r.rotation!.direction, 'Tây Nam');
      expect(r.rotation!.centerDeg, 225);
      expect(r.rotation!.absDeltaDeg, 45);
      expect(r.rotation!.turnSide, 'phải');
      expect(
        r.rotation!.label,
        'Xoay sang Tây Nam (~225°, lệch khoảng 45° về bên phải)',
      );
      expect(r.tips.first, contains('xoay đầu giường'));
      expect(r.tips.first, contains(r.rotation!.label));
    });

    test('lệch ≤ 10° chỉ "chỉnh nhẹ"; âm là bên trái', () {
      final a = analysisOf('analyze_example_van9');
      final cung = a.cungPhi!;
      final near = ptNearestAuspicious(215, cung)!;
      expect(near.direction, 'Tây Nam');
      expect(near.absDeltaDeg, 10);
      expect(near.label, 'Chỉnh nhẹ hướng về phía Tây Nam (~225°)');
      final left = ptNearestAuspicious(260, cung)!;
      expect(left.direction, 'Tây');
      expect(left.turnSide, 'phải');
      final onLeft = ptNearestAuspicious(280, cung)!;
      expect(onLeft.direction, 'Tây');
      expect(onLeft.turnSide, 'trái');
      expect(onLeft.deltaDeg, -10);
    });

    test('phòng đã "Rất tốt" thì không gợi ý xoay, mẹo là mẹo giữ nếp', () {
      final a = analysisOf('analyze_example_van9');
      final k = ptEvaluateRoom(
        roomType: PtRoomType.kitchen,
        degree: 225,
        analysis: a,
      )!;
      expect(k.rotation, isNull);
      expect(k.tips, PtRoomType.kitchen.meta.goodTips);
    });

    test('chưa nhập ngày sinh: không hợp tuổi, không gợi ý xoay', () {
      final a = analysisOf('analyze_no_birth');
      final r = ptEvaluateRoom(
        roomType: PtRoomType.bedroom,
        degree: 90,
        analysis: a,
      )!;
      expect(r.duNien, isNull);
      expect(r.isCompatibleWithAge, isNull);
      expect(r.rotation, isNull);
      expect(r.friendlySummary, contains('nhập thêm ngày sinh'));
      expect(r.researcherSummary, contains('Chưa nhập ngày sinh gia chủ'));
    });

    test('mọi phòng × mọi góc 0–359: luôn ra kết quả, không ngoại lệ', () {
      for (final name in ptAnalyzeFixtures) {
        final a = analysisOf(name);
        for (final type in PtRoomType.values) {
          for (var d = 0.0; d < 360; d += 7.5) {
            final r = ptEvaluateRoom(roomType: type, degree: d, analysis: a);
            expect(r, isNotNull, reason: '$name ${type.api} $d°');
            expect(r!.headline, contains(type.meta.name));
            expect(r.friendlySummary, isNotEmpty);
            expect(r.researcherSummary, contains('Huyền Không Vận'));
            expect(r.tips, isNotEmpty);
          }
        }
      }
    });

    test('tinh bàn thiếu cung: trả null thay vì ném lỗi', () {
      expect(
        ptEvaluateRoom(
          roomType: PtRoomType.kitchen,
          degree: 10,
          analysis: PtAnalysis.fromJson(const {}),
        ),
        isNull,
      );
    });
  });

  group('Bảng xếp loại (Khôn 225°, Vận 9, Vận kế 1)', () {
    // (fit, sáng, sát) → xếp loại của [khách, bàn làm việc, các phòng còn lại].
    // fit null = chưa có gia chủ. "Sáng": Sơn tinh 9. "Sát": Lưu niên 5.
    const R = PtRating.ratTot;
    const K = PtRating.khaOn;
    const N = PtRating.nenDieuChinh;
    const table = <(bool?, bool, bool), List<PtRating>>{
      (null, true, false): [R, R, R],
      (null, false, false): [K, K, K],
      (null, true, true): [N, N, N],
      (null, false, true): [N, N, N],
      (true, true, false): [R, R, R],
      (true, false, false): [R, R, R],
      (true, true, true): [K, K, K],
      (true, false, true): [K, K, K],
      (false, true, false): [K, K, N],
      (false, false, false): [N, N, N],
      (false, true, true): [N, N, N],
      (false, false, true): [N, N, N],
    };

    table.forEach((key, expected) {
      final (fit, bright, heavy) = key;
      test('hợp tuổi=$fit, sao sáng=$bright, sát=$heavy', () {
        final a = scenario(
          palace: 'Khôn',
          shan: bright ? 9 : 2,
          xiang: 3,
          annual: heavy ? 5 : 7,
          fit: fit,
        );
        for (final (i, type) in [
          PtRoomType.livingRoom,
          PtRoomType.workspace,
          PtRoomType.kitchen,
        ].indexed) {
          final r = ptEvaluateRoom(roomType: type, degree: 225, analysis: a)!;
          expect(r.hasBrightStars, bright);
          expect(r.hasHeavyEarthSat, heavy);
          expect(r.rating, expected[i], reason: type.api);
        }
        // Phòng ngủ và bàn thờ xếp như bếp.
        for (final type in [PtRoomType.bedroom, PtRoomType.altar]) {
          expect(
            ptEvaluateRoom(roomType: type, degree: 225, analysis: a)!.rating,
            expected[2],
            reason: type.api,
          );
        }
      });
    });

    test('bàn làm việc: cặp sao 1 và 4 cũng tính là sao sáng', () {
      final a = scenario(
        palace: 'Khôn',
        shan: 4,
        xiang: 3,
        annual: 1,
        fit: true,
      );
      final work = ptEvaluateRoom(
        roomType: PtRoomType.workspace,
        degree: 225,
        analysis: a,
      )!;
      final bed = ptEvaluateRoom(
        roomType: PtRoomType.bedroom,
        degree: 225,
        analysis: a,
      )!;
      expect(work.hasBrightStars, isTrue);
      expect(bed.hasBrightStars, isFalse);
    });

    test('có sát nặng: thêm mẹo "giữ góc yên tĩnh"', () {
      final a = scenario(
        palace: 'Khôn',
        shan: 2,
        xiang: 3,
        annual: 5,
        fit: false,
      );
      for (final type in PtRoomType.values) {
        final r = ptEvaluateRoom(roomType: type, degree: 225, analysis: a)!;
        expect(r.tips, contains(ptCalmTip), reason: type.api);
      }
    });
  });
}
