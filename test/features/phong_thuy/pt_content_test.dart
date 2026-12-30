import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_analysis.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_loan_dau.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_room_meta.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_advice.dart';

import 'pt_fixtures.dart';

void main() {
  group('12 lỗi Loan Đầu', () {
    // Mã chính thức trong mô tả API (`loanDauIssueCodes`).
    const apiCodes = {
      'LD_XUYEN_TAM',
      'LD_THIEU_SANG',
      'LD_DOI_CUA',
      'LD_CUA_THANG_MAY',
      'LD_XA_NGANG',
      'LD_BEP_BON_RUA',
      'LD_BEP_WC',
      'LD_WC_TRUNG_TAM',
      'LD_DAU_GIUONG_HO',
      'LD_LUNG_GHE_CUA',
      'LD_GUONG_SOI_GIUONG',
      'LD_HANH_LANG_DAM',
    };

    test('đủ 12 mã đúng danh sách API, đủ chữ, không trùng', () {
      expect(ptLoanDauItems.map((i) => i.code).toSet(), apiCodes);
      expect(ptLoanDauItems, hasLength(12));
      for (final i in ptLoanDauItems) {
        expect(i.title, isNotEmpty, reason: i.code);
        expect(i.classical, isNotEmpty, reason: i.code);
        expect(i.friendly, isNotEmpty, reason: i.code);
        expect(i.mitigation, isNotEmpty, reason: i.code);
        expect(i.penalty, inInclusiveRange(1, 20), reason: i.code);
      }
    });

    test('nhóm lọc đúng số lượng như web: 4 · 3 · 5', () {
      int count(PtLoanDauGroup g) =>
          ptLoanDauItems.where((i) => i.group == g).length;
      expect(count(PtLoanDauGroup.doorWind), 4);
      expect(count(PtLoanDauGroup.kitchenWc), 3);
      expect(count(PtLoanDauGroup.bedDesk), 5);
    });

    test('điểm trừ và mức độ khớp từng lỗi máy chủ trả (mẫu thật)', () {
      var seen = 0;
      for (final name in ptAnalyzeFixtures) {
        final data = Map<String, dynamic>.from(
          ptAnalyzeResponse(name)['data'] as Map,
        );
        for (final issue in PtAnalysis.fromJson(data).loanDauIssues) {
          final local = ptLoanDauByCode(issue.code)!;
          expect(local.penalty, issue.penaltyScore, reason: issue.code);
          expect(local.severity, issue.severity, reason: issue.code);
          expect(local.title, issue.title, reason: issue.code);
          expect(local.classical, issue.classicalNote, reason: issue.code);
          expect(local.friendly, issue.environmentalNote, reason: issue.code);
          expect(local.mitigation, issue.mitigation, reason: issue.code);
          seen++;
        }
      }
      expect(seen, greaterThanOrEqualTo(4));
    });

    test('độ thoáng sáng: 100 khi không lỗi, trừ điểm, thấp nhất 20', () {
      expect(ptLoanDauScore(const []), 100);
      expect(ptLoanDauScore(['LD_BEP_BON_RUA']), 92);
      expect(ptLoanDauScore(['LD_BEP_BON_RUA', 'LD_BEP_BON_RUA']), 92);
      expect(ptLoanDauScore(['KHONG_CO']), 100);
      expect(ptLoanDauScore(apiCodes), 20);
      expect(ptLoanDauByCode('KHONG_CO'), isNull);
    });
  });

  group('5 phòng', () {
    test('đủ chữ hướng dẫn và mẹo, khớp 5 loại phòng của API', () {
      expect(PtRoomType.values.map((t) => t.api), [
        'living_room', 'kitchen', 'bedroom', 'workspace', 'altar', //
      ]);
      for (final t in PtRoomType.values) {
        final m = t.meta;
        expect(m.name, isNotEmpty, reason: t.api);
        expect(m.holdInstruction, isNotEmpty, reason: t.api);
        expect(m.directionMeaning, isNotEmpty, reason: t.api);
        expect(m.goodTips, hasLength(2), reason: t.api);
        expect(m.adjustTips, hasLength(2), reason: t.api);
        expect(PtRoomType.parse(t.api), t);
        if (t == PtRoomType.livingRoom) {
          expect(m.rotateTip, isNull);
        } else {
          expect(m.rotateTip, contains('{rotation}'), reason: t.api);
        }
      }
      expect(PtRoomType.parse('wc'), isNull);
      expect(PtRoomType.kitchen.meta.magneticNote, isTrue);
      expect(PtRoomType.workspace.meta.magneticNote, isTrue);
      expect(PtRoomType.bedroom.meta.magneticNote, isFalse);
      expect(ptMagneticNote, contains('50cm'));
    });
  });

  group('Tách bài tư vấn', () {
    const sample =
        '1. Đánh giá tổng thể độ hài hòa của ngôi nhà hiện tại: Nhà đón sáng tốt.\n\n'
        '2. Các góc "vàng" trong nhà nên tận dụng năm nay: Góc Nam và Tây Nam.\n\n'
        '3. Các điểm đang chưa thuận và cách sắp xếp lại đồ đạc, ánh sáng: Kê lại giường.\n\n'
        '4. Gợi ý riêng cho chỗ ngủ và góc làm việc của gia chủ: Dùng đèn vàng.';

    test('dạng "1. Tiêu đề: nội dung" thành 4 phần có tiêu đề', () {
      final s = ptParseAdvice(sample);
      expect(s, hasLength(4));
      expect(s.map((e) => e.number), ['1', '2', '3', '4']);
      expect(s[0].title, 'Đánh giá tổng thể độ hài hòa của ngôi nhà hiện tại');
      expect(s[0].body, 'Nhà đón sáng tốt.');
      expect(s[1].title, 'Các góc "vàng" trong nhà nên tận dụng năm nay');
    });

    test('đoạn không đánh số: lấy tiêu đề mặc định theo thứ tự', () {
      final s = ptParseAdvice('Một đoạn tự do.\n\nĐoạn hai.');
      expect(s[0].title, ptAdviceSectionTitles[0]);
      expect(s[0].body, 'Một đoạn tự do.');
      expect(s[1].number, '2');
      expect(s[1].title, ptAdviceSectionTitles[1]);
    });

    test('số 1. nhưng không có tiêu đề rõ: giữ nội dung, bỏ số đầu dòng', () {
      final s = ptParseAdvice('1. Chỉ có nội dung ngắn');
      expect(s.single.body, 'Chỉ có nội dung ngắn');
      expect(s.single.title, ptAdviceSectionTitles[0]);
    });

    test('quá 4 đoạn: "Gợi ý số N"; rỗng: không có phần nào', () {
      final text = List.generate(6, (i) => 'Đoạn ${i + 1}').join('\n\n');
      final s = ptParseAdvice(text);
      expect(s, hasLength(6));
      expect(s[5].title, 'Gợi ý số 6');
      expect(ptParseAdvice('  \n\n  '), isEmpty);
      expect(ptParseAdvice(''), isEmpty);
    });

    test('6 gợi ý hỏi nhanh đủ chữ, câu đầy đủ vừa ô hỏi', () {
      expect(ptQuickPrompts, hasLength(6));
      for (final p in ptQuickPrompts) {
        expect(p.short, isNotEmpty);
        expect(p.full.length, lessThanOrEqualTo(300));
      }
    });
  });
}
