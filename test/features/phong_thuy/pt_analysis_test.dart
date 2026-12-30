import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_analysis.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_compass.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_loan_dau.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_stars.dart';

import 'pt_fixtures.dart';

PtAnalysis analysisOf(String name) => PtAnalysis.fromJson(
  Map<String, dynamic>.from(ptAnalyzeResponse(name)['data'] as Map),
);

void main() {
  group('Đọc phản hồi analyze thật', () {
    test('mọi mẫu đọc được, có đủ 9 cung và đúng cung hướng / cung tọa', () {
      for (final name in ptAnalyzeFixtures) {
        final a = analysisOf(name);
        final hk = a.huyenKhong;
        expect(hk.palaces.keys.toSet(), {
          'Trung', 'Càn', 'Đoài', 'Cấn', 'Ly', 'Khảm', 'Khôn', 'Chấn', 'Tốn', //
        }, reason: name);
        expect(hk.van, inInclusiveRange(1, 9), reason: name);
        expect(hk.mode, isNot(PtChartMode.unknown), reason: name);
        expect(hk.facingPalace?.isFacing, isTrue, reason: name);
        expect(hk.sittingPalace?.isSitting, isTrue, reason: name);
        expect(hk.facingPalace?.palace, hk.compass.facing.palace, reason: name);
        for (final p in hk.palaces.values) {
          expect(
            p.vanStar,
            inInclusiveRange(1, 9),
            reason: '$name ${p.palace}',
          );
          expect(p.annualStar, isNotNull, reason: '$name ${p.palace}');
          expect(p.shanStatus, isNot(PtStarStatus.unknown), reason: name);
          expect(p.xiangStatus, isNot(PtStarStatus.unknown), reason: name);
        }
        expect(hk.shanEntry, isNotNull, reason: name);
        expect(hk.xiangEntry, isNotNull, reason: name);
        expect(a.luuNien.annualStars, hasLength(9), reason: name);
        expect(a.luuNien.tamSat.mountains, hasLength(3), reason: name);
      }
    });

    test('mẫu đầy đủ: Vận 8, Hạ Quái, trạch, cách cục và Cung Phi', () {
      final a = analysisOf('analyze_full');
      expect(a.huyenKhong.van, 8);
      expect(a.huyenKhong.mode, PtChartMode.haQuai);
      expect(a.huyenKhong.trachQuai, 'Khảm trạch');
      expect(a.huyenKhong.patternCodes, ['SONG_TINH_DAO_HUONG']);
      expect(a.huyenKhong.compass.facing.name, 'Ngọ');
      expect(a.huyenKhong.compass.sitting.name, 'Tý');
      expect(a.huyenKhong.shanEntry!.directionLabel, 'Bay Thuận (+)');
      expect(a.huyenKhong.xiangEntry!.directionLabel, 'Bay Nghịch (-)');
      final c = a.cungPhi!;
      expect(c.cungPhiName, 'Càn');
      expect(c.group, 'Tây tứ mệnh');
      expect(c.menhLyYear, 1994);
      expect(c.lapXuanCutApplied, isTrue);
      expect(c.goodDirections.map((d) => d.name), [
        'Sinh Khí', 'Diên Niên', 'Thiên Y', 'Phục Vị', //
      ]);
      expect(c.goodDirections.map((d) => d.direction), [
        'Tây', 'Tây Nam', 'Đông Bắc', 'Tây Bắc', //
      ]);
      expect(c.duNienList, hasLength(8));
      expect(c.duNienByPalace['Ly']!.name, 'Tuyệt Mệnh');
      expect(a.batTrachHouseMatch!.name, 'Tuyệt Mệnh');
      expect(a.hasOwner, isTrue);
    });

    test(
      'không nhập ngày sinh: không có Cung Phi, Bát Trạch, điểm Bát Trạch',
      () {
        final a = analysisOf('analyze_no_birth');
        expect(a.cungPhi, isNull);
        expect(a.batTrachHouseMatch, isNull);
        expect(a.scores.batTrach, isNull);
        expect(a.hasOwner, isFalse);
        expect(a.loanDauIssues, isEmpty);
      },
    );

    test('nữ, Vận 9 và nhiều lỗi: mã lỗi và điểm trừ đúng', () {
      final a = analysisOf('analyze_female_van9');
      expect(a.huyenKhong.van, 9);
      expect(a.cungPhi!.gender, 'nu');
      expect(a.loanDauIssues.map((i) => i.code), [
        'LD_XUYEN_TAM', 'LD_THIEU_SANG', 'LD_GUONG_SOI_GIUONG', //
      ]);
    });

    test('Thế Quái, Kiêm và Không Vong được nhận ra', () {
      final tq = analysisOf('analyze_the_quai').huyenKhong;
      expect(tq.mode, PtChartMode.theQuai);
      expect(tq.compass.lineStatus, PtLineStatus.kiemHuong);
      expect(tq.compass.recommendTheQuai, isTrue);
      final kiem = analysisOf('analyze_kiem').huyenKhong.compass;
      expect(kiem.kiemMountain?.name, isNotNull);
      final kv = analysisOf('analyze_khong_vong').huyenKhong.compass;
      expect(kv.khongVong, 'Tiểu Không Vong');
      expect(kv.lineStatus, PtLineStatus.tieuKhongVong);
    });
  });

  group('Điểm số', () {
    test('Loan Đầu tính tại chỗ đúng bằng điểm máy chủ ở mọi mẫu', () {
      for (final name in ptAnalyzeFixtures) {
        final a = analysisOf(name);
        final codes =
            ptAnalyzeRequest(name)['loanDauIssueCodes'] as List? ?? [];
        expect(
          ptLoanDauScore(codes.cast<String>()),
          a.scores.loanDau,
          reason: name,
        );
      }
    });

    test('điểm tổng = 40% Loan Đầu + 35% Huyền Không + 25% Bát Trạch', () {
      for (final name in ptAnalyzeFixtures) {
        final s = analysisOf(name).scores;
        final expected = s.batTrach == null
            ? (0.5 * s.loanDau + 0.5 * s.huyenKhong).round()
            : (0.4 * s.loanDau + 0.35 * s.huyenKhong + 0.25 * s.batTrach!)
                  .round();
        expect(s.total, expected, reason: name);
      }
    });

    test('điểm Bát Trạch theo hạng Du Niên của hướng cửa', () {
      const byRank = {1: 96, 2: 90, 3: 86, 4: 78, 5: 62, 6: 54, 7: 44, 8: 35};
      for (final name in ptAnalyzeFixtures) {
        final a = analysisOf(name);
        final match = a.batTrachHouseMatch;
        if (match == null) continue;
        expect(a.scores.batTrach, byRank[match.rank], reason: name);
      }
    });
  });

  group('Lưu niên', () {
    test('API riêng và trong analyze cho cùng kết quả năm 2026', () {
      final alone = PtLuuNien.fromJson(
        Map<String, dynamic>.from(ptFixtureMap('luu_nien_2026')['data'] as Map),
      );
      final inside = analysisOf('analyze_full').luuNien;
      expect(alone.solarYear, 2026);
      expect(alone.canChiYear, 'Bính Ngọ');
      expect(alone.centerStar, 1);
      expect(alone.thaiTue.direction, 'Nam');
      expect(alone.thaiTue.mountain, 'Ngọ');
      expect(alone.tuePha.direction, 'Bắc');
      expect(alone.tamSat.mountains, ['Hợi', 'Tý', 'Sửu']);
      expect(alone.nguHoangPalace, 'Ly');
      expect(inside.annualStars, alone.annualStars);
      expect(inside.thaiTue.mountain, alone.thaiTue.mountain);
      expect(inside.tamSat.direction, alone.tamSat.direction);
      expect(inside.nguHoangPalace, alone.nguHoangPalace);
    });
  });

  group('Chịu được dữ liệu thiếu', () {
    test('phản hồi rỗng không ném lỗi', () {
      final a = PtAnalysis.fromJson(const {});
      expect(a.huyenKhong.palaces, isEmpty);
      expect(a.huyenKhong.van, 0);
      expect(a.cungPhi, isNull);
      expect(a.scores.total, 0);
      expect(a.conflictAdvice, isEmpty);
    });

    test('tên Sơn lạ: dùng bảng cục bộ theo độ', () {
      final compass = PtServerCompass.fromJson({
        'normalizedDeg': 180,
        'facingMountain': {'name': 'Lạ'},
      });
      expect(compass.facing.name, 'Ngọ');
      expect(compass.sitting.name, 'Tý');
    });
  });
}
