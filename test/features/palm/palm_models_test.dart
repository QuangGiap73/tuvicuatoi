import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_geometry.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_json.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_reading.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_scan.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/fixtures/palm/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('Nam Tả Nữ Hữu', () {
    test('nam: tay trái là Tiên Thiên, tay phải là Hậu Thiên', () {
      expect(handNatureLabel(PalmGender.male, PalmHand.left), 'Tiên Thiên');
      expect(handNatureLabel(PalmGender.male, PalmHand.right), 'Hậu Thiên');
    });

    test('nữ: ngược lại', () {
      expect(handNatureLabel(PalmGender.female, PalmHand.right), 'Tiên Thiên');
      expect(handNatureLabel(PalmGender.female, PalmHand.left), 'Hậu Thiên');
    });

    test('nhận ra các cách máy chủ gọi tay và giới tính', () {
      expect(PalmHand.tryParse('RIGHT_HAND'), PalmHand.right);
      expect(PalmHand.tryParse('left'), PalmHand.left);
      expect(PalmHand.tryParse(null), isNull);
      expect(PalmGender.tryParse('FEMALE'), PalmGender.female);
      expect(PalmGender.tryParse('MALE'), PalmGender.male);
    });
  });

  test('ảnh có chữ ký được ghép với địa chỉ gốc, không phải /api', () {
    expect(
      resolvePalmMediaUrl('/api/v1/palm/media/a/roi.jpg?sig=x'),
      'https://tuvicuatoi.com/api/v1/palm/media/a/roi.jpg?sig=x',
    );
    expect(
      resolvePalmMediaUrl('https://cdn.example/a.jpg'),
      'https://cdn.example/a.jpg',
    );
    expect(resolvePalmMediaUrl(null), isNull);
    expect(resolvePalmMediaUrl('  '), isNull);
  });

  group('PalmAnalysis', () {
    final analysis = PalmAnalysis.fromJson(_fixture('analyze_sample'));

    test('đọc 4 đường với màu, độ tin cậy và toạ độ', () {
      expect(analysis.lines.map((l) => l.code), [
        PalmLineCode.life,
        PalmLineCode.head,
        PalmLineCode.heart,
        PalmLineCode.fate,
      ]);
      final life = analysis.line(PalmLineCode.life)!;
      expect(life.argb, 0xFF00E676);
      expect(life.confidence, closeTo(0.987, 1e-9));
      expect(life.points.first.x, 55.84);
      expect(life.points.last.y, 507.04);
    });

    test('đọc nhãn tay, tiêu đề, tướng quý và ảnh', () {
      expect(analysis.handTypeLabel, startsWith('Tay Tiên Thiên'));
      expect(analysis.summaryTitle, contains('Chữ M'));
      expect(analysis.formations.single.code, 'LETTER_M');
      expect(analysis.confidence, closeTo(0.96, 1e-9));
      expect(analysis.neonImageUrl, startsWith('https://tuvicuatoi.com/api/'));
      expect(analysis.roiImageUrl, contains('roi.jpg'));
    });

    test('Tam Tài nối khóa của máy chủ với đúng đường, theo thứ tự', () {
      final pillars = analysis.tamTai.pillars;
      expect(pillars.map((p) => p.line), [
        PalmLineCode.life,
        PalmLineCode.head,
        PalmLineCode.heart,
        PalmLineCode.fate,
      ]);
      expect(pillars.map((p) => p.score), [100, 100, 100, 61]);
      expect(pillars.last.status, 'Công danh tự lập');
      expect(analysis.tamTai.harmony, 100);
    });

    test('dáng tay: ngũ hành và tỷ lệ', () {
      expect(analysis.handShape.element, 'Hỏa');
      expect(analysis.handShape.palmRatio, 1.24);
      expect(analysis.handShape.fingerRatio, 0.75);
    });

    test('thiếu chi tiết tướng quý thì dùng tên trong special_formations', () {
      final json = _fixture('analyze_sample')..remove('formations_detail');
      final result = PalmAnalysis.fromJson(json);
      expect(result.formations.single.name, contains('Chữ M'));
    });

    test('JSON rỗng không làm hỏng, chỉ cho giá trị mặc định', () {
      final empty = PalmAnalysis.fromJson(const {});
      expect(empty.lines, isEmpty);
      expect(empty.tamTai.pillars, isEmpty);
      expect(empty.neonImageUrl, isNull);
    });

    test('màu sai định dạng dùng màu vàng thay vì lỗi', () {
      expect(parseHexColor('xyz'), 0xFFFFD700);
      expect(parseHexColor('#FF1744'), 0xFFFF1744);
    });
  });

  group('PalmReading (bản chưa mở khóa)', () {
    final reading = PalmReading.fromJson(_fixture('interpret_locked_sample'));

    test('4 chủ đề theo đúng thứ tự cố định', () {
      expect(reading.themes.map((t) => t.code), PalmThemeCode.values);
    });

    test('hồi mở: tách số, tiêu đề và nội dung', () {
      final personality = reading.theme(PalmThemeCode.personality)!;
      expect(personality.chapters.map((c) => c.number), [1, 2]);
      expect(
        personality.chapters.first.title,
        'Khí chất bẩm sinh cùng bản lĩnh tự thân',
      );
      expect(personality.chapters.first.body, startsWith('Đoạn một'));
      expect(personality.chapters.first.body, contains('Đoạn hai'));
    });

    test('hồi khóa chỉ có tiêu đề, đánh số tiếp sau hồi mở', () {
      final personality = reading.theme(PalmThemeCode.personality)!;
      expect(personality.lockedChapters.map((c) => c.number), [3, 4]);
      expect(
        personality.lockedChapters.first.title,
        'Nét tính cách được lòng người nhất',
      );
      final career = reading.theme(PalmThemeCode.career)!;
      expect(career.lockedChapters.map((c) => c.number), [2, 3, 4]);
      expect(career.teaser, contains('khung tay'));
    });

    test('tổng 16 hồi, 11 hồi khóa, 5 hồi mở', () {
      expect(reading.totalChapters, 16);
      expect(reading.lockedChapterCount, 11);
      expect(reading.hasLockedChapters, isTrue);
      final open = reading.themes.fold(0, (s, t) => s + t.chapters.length);
      expect(open, 5);
    });

    test('bỏ qua bản sao full_narrative và các trường rỗng', () {
      final personality = reading.theme(PalmThemeCode.personality)!;
      expect(
        personality.chapters.any((c) => c.body.contains('BẢN SAO')),
        isFalse,
      );
      expect(reading.missingBirthNote, isNull);
      expect(reading.audioUnlockToken, isNull);
      expect(reading.isUnlockedFull, isFalse);
    });

    test('phần miễn phí: Tam Tài, thẻ tinh túy, gò, ba chặng đời', () {
      expect(reading.tamTaiNotes, hasLength(4));
      expect(reading.tamTaiNotes.first.title, 'Địa Tài (Đường Sinh Đạo)');
      expect(reading.essenceCards.map((c) => c.icon), [
        'compass',
        'sparkles',
        'calendar',
      ]);
      expect(reading.mounts.single.name, contains('Hỏa Tinh'));
      expect(reading.phases, hasLength(3));
      expect(reading.advices, hasLength(2));
      expect(reading.canChi, 'Bính Tý');
      expect(reading.lunarBadge, contains('Giản Hạ Thủy'));
      expect(reading.handElementName, contains('Hỏa Chưởng'));
    });
  });

  test('hồi được xếp theo số, không theo chữ (chapter_10 sau chapter_2)', () {
    final theme = PalmTheme.fromJson(PalmThemeCode.career, {
      'chapters': {
        'chapter_10': '10. Mười\n\nx',
        'chapter_2': '2. Hai\n\ny',
        'chapter_1': '1. Một\n\nz',
      },
    });
    expect(theme.chapters.map((c) => c.number), [1, 2, 10]);
  });

  test('hồi không có số đầu dòng thì giữ nguyên nội dung', () {
    final chapter = PalmChapter.parse('Chỉ có nội dung', fallbackNumber: 3);
    expect(chapter.number, 3);
    expect(chapter.title, isEmpty);
    expect(chapter.body, 'Chỉ có nội dung');
  });

  group('PalmScan', () {
    test('chi tiết lần quét mang theo phân tích và luận giải đã lưu', () {
      final detail = PalmScanDetail.fromJson({
        'scan_id': 'abc',
        'title_label': 'Tay trái của tôi',
        'gender': 'MALE',
        'detected_hand': 'LEFT',
        'has_interpretation': true,
        'neon_image_url': '/api/v1/palm/media/abc/neon.jpg?sig=1',
        'analysis_data': _fixture('analyze_sample'),
        'interpret_data': _fixture('interpret_locked_sample'),
      });
      expect(detail.summary.title, 'Tay trái của tôi');
      expect(detail.summary.hand, PalmHand.left);
      expect(detail.analysis!.lines, hasLength(4));
      expect(detail.reading!.totalChapters, 16);
      // Mã quét lấy từ phần đầu, không từ analysis_data.
      expect(detail.analysis!.scanId, isNotEmpty);
    });

    test('lần quét chưa có luận giải thì reading là null', () {
      final detail = PalmScanDetail.fromJson({'scan_id': 'abc'});
      expect(detail.analysis, isNull);
      expect(detail.reading, isNull);
      expect(detail.summary.title, 'Bản Luận Giải Chỉ Tay');
    });

    test('trang lịch sử biết còn trang sau hay không', () {
      final page = PalmHistoryPage.fromJson({
        'total': 25,
        'offset': 0,
        'items': [
          {'scan_id': 'a'},
          {'scan_id': 'b'},
          {'title_label': 'thiếu mã quét'},
        ],
      });
      expect(page.items.map((s) => s.scanId), ['a', 'b']);
      expect(page.hasMore, isTrue);
      expect(
        PalmHistoryPage.fromJson({
          'total': 2,
          'items': [
            {'scan_id': 'a'},
            {'scan_id': 'b'},
          ],
        }).hasMore,
        isFalse,
      );
    });
  });

  group('trimRetrace', () {
    final analysis = PalmAnalysis.fromJson(_fixture('analyze_sample'));

    test('đường Tâm đi tới rồi quay ngược: chỉ giữ nửa đi', () {
      final heart = analysis.line(PalmLineCode.heart)!;
      final trimmed = trimRetrace(heart.points);
      expect(trimmed.length, lessThan(heart.points.length));
      // Điểm quay đầu là điểm cuối sau khi cắt.
      expect(trimmed.last.x, 241.08);
      expect(trimmed.last.y, 133.32);
    });

    test('đường Định Mệnh cũng được cắt phần quay về', () {
      final fate = analysis.line(PalmLineCode.fate)!;
      final trimmed = trimRetrace(fate.points);
      expect(trimmed.last.y, 318.74);
      expect(trimmed.length, 5);
    });

    test('đường cong bình thường (Sinh Đạo) giữ nguyên', () {
      final life = analysis.line(PalmLineCode.life)!;
      expect(trimRetrace(life.points), life.points);
    });

    test('ít hơn 4 điểm thì không đụng tới', () {
      const few = [PalmPoint(0, 0), PalmPoint(10, 10)];
      expect(trimRetrace(few), few);
    });
  });
}
