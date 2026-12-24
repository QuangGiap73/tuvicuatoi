import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/home/domain/home_greeting.dart';
import 'package:tuvicuatoi/features/home/domain/home_hero_content.dart';
import 'package:tuvicuatoi/features/home/domain/home_rhythm.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/hour_branch.dart';
import 'package:tuvicuatoi/features/home/presentation/controllers/home_clock.dart';

void main() {
  group('HourBranch', () {
    test('canh Tý trải qua nửa đêm', () {
      expect(HourBranch.at(DateTime(2026, 1, 1, 23, 0)), HourBranch.ty);
      expect(HourBranch.at(DateTime(2026, 1, 1, 0, 59)), HourBranch.ty);
      expect(HourBranch.at(DateTime(2026, 1, 1, 1, 0)), HourBranch.suu);
    });

    test('các canh ban ngày', () {
      expect(HourBranch.at(DateTime(2026, 1, 1, 9, 30)), HourBranch.ty2);
      expect(HourBranch.at(DateTime(2026, 1, 1, 11, 0)), HourBranch.ngo);
      expect(HourBranch.at(DateTime(2026, 1, 1, 22, 59)), HourBranch.hoi);
    });

    test('khoảng giờ hiển thị', () {
      expect(HourBranch.ty.range, '23:00 – 01:00');
      expect(HourBranch.ty2.range, '09:00 – 11:00');
    });

    test('tryParse chấp nhận tiền tố "Giờ"', () {
      expect(HourBranch.tryParse('Giờ Tỵ'), HourBranch.ty2);
      expect(HourBranch.tryParse('tý'), HourBranch.ty);
      expect(HourBranch.tryParse('?'), isNull);
    });
  });

  group('HomeRhythm', () {
    test('phân nhịp theo mốc 05:00, 10:30, 18:00', () {
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 4, 59)), HomeRhythm.night);
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 5)), HomeRhythm.morning);
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 10, 29)), HomeRhythm.morning);
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 10, 30)), HomeRhythm.noon);
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 18)), HomeRhythm.night);
      expect(HomeRhythm.at(DateTime(2026, 1, 1, 23, 30)), HomeRhythm.night);
    });

    test('nhãn đúng văn bản thiết kế', () {
      expect(HomeRhythm.morning.heading, 'NHỊP SÁNG · 05:00 – 10:30');
      expect(HomeRhythm.noon.heading, 'NHỊP TRƯA · 10:30 – 18:00');
      expect(HomeRhythm.night.heading, 'NHỊP TỐI · 18:00 – 05:00');
    });

    test('mốc đổi nhịp kế tiếp', () {
      expect(
        HomeRhythm.nextBoundary(DateTime(2026, 1, 1, 9)),
        DateTime(2026, 1, 1, 10, 30),
      );
      expect(
        HomeRhythm.nextBoundary(DateTime(2026, 1, 1, 20)),
        DateTime(2026, 1, 2, 5),
      );
      expect(
        HomeRhythm.nextBoundary(DateTime(2026, 1, 1, 3)),
        DateTime(2026, 1, 1, 5),
      );
    });
  });

  group('nextHomeBoundary', () {
    test('chọn mốc gần nhất giữa canh giờ, nhịp và nửa đêm', () {
      // 09:30 → canh Ngọ bắt đầu lúc 11:00 nhưng nhịp trưa lúc 10:30.
      expect(
        nextHomeBoundary(DateTime(2026, 1, 1, 9, 30)),
        DateTime(2026, 1, 1, 10, 30),
      );
      // 10:45 → canh Ngọ lúc 11:00 gần hơn nhịp tối 18:00.
      expect(
        nextHomeBoundary(DateTime(2026, 1, 1, 10, 45)),
        DateTime(2026, 1, 1, 11),
      );
      // 23:30 (canh Tý) → nửa đêm đến trước canh Sửu lúc 01:00.
      expect(
        nextHomeBoundary(DateTime(2026, 1, 1, 23, 30)),
        DateTime(2026, 1, 2),
      );
    });

    test('luôn nằm sau thời điểm hiện tại', () {
      var t = DateTime(2026, 3, 1);
      for (var i = 0; i < 24 * 4; i++) {
        final next = nextHomeBoundary(t);
        expect(next.isAfter(t), isTrue, reason: '$t');
        expect(next.difference(t) <= const Duration(hours: 7), isTrue);
        t = t.add(const Duration(minutes: 15));
      }
    });
  });

  group('HomeHeroContent.subtitle', () {
    test('đang trong giờ Hoàng Đạo', () {
      expect(
        HomeHeroContent.subtitle(
          rhythm: HomeRhythm.morning,
          branch: HourBranch.ty2,
          canChiDay: 'Giáp Tý',
          auspicious: {HourBranch.ty2},
        ),
        'Giờ Tỵ Hoàng Đạo (09:00 – 11:00)',
      );
    });

    test('báo giờ Hoàng Đạo kế tiếp', () {
      expect(
        HomeHeroContent.subtitle(
          rhythm: HomeRhythm.night,
          branch: HourBranch.ty2,
          auspicious: {HourBranch.mui},
        ),
        'Giờ Hoàng Đạo kế tiếp: Mùi (13:00 – 15:00)',
      );
    });

    test('chưa có dữ liệu lịch thì dùng câu mặc định', () {
      expect(
        HomeHeroContent.subtitle(
          rhythm: HomeRhythm.morning,
          branch: HourBranch.ty2,
        ),
        contains('Vận hôm nay'),
      );
    });
  });

  group('HomeGreeting', () {
    test('tên gọi là từ cuối của họ tên', () {
      expect(homeFirstName('Nguyễn Văn Tùng'), 'Tùng');
      expect(homeFirstName('  '), 'bạn');
      expect(homeFirstName(null), 'bạn');
    });

    test('năm sinh từ ISO và d/m/y', () {
      expect(parseBirthYear('1995-08-15'), 1995);
      expect(parseBirthYear('15/08/1995'), 1995);
      expect(parseBirthYear('abc'), isNull);
    });

    test('dòng hai ghép Nạp Âm và canh giờ', () {
      final g = HomeGreeting.from(
        fullName: 'Lê Tùng',
        birthDate: '1995-08-15',
        branch: HourBranch.ty2,
        isGuest: false,
      );
      expect(g.name, 'Tùng');
      expect(g.line2, endsWith('· Giờ Tỵ'));
      expect(g.line2.split(' · ').first, isNotEmpty);
    });

    test('khách chỉ có giờ', () {
      final g = HomeGreeting.from(
        fullName: null,
        birthDate: null,
        branch: HourBranch.ty,
        isGuest: true,
      );
      expect(g.name, 'bạn');
      expect(g.line2, 'Giờ Tý');
    });

    test('định dạng Xu', () {
      expect(formatCoins(0), '0');
      expect(formatCoins(250), '250');
      expect(formatCoins(1250), '1.250');
      expect(formatCoins(1234567), '1.234.567');
    });
  });
}
