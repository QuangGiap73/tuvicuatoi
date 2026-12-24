import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/daily_view.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/fortune_hour.dart';
import 'package:tuvicuatoi/features/daily_fortune/domain/personal_fortune.dart';

PersonalFortune _personal({
  String career = 'a',
  String wealth = '',
  Map<String, MutagenStar> mutagens = const {},
  String rating = 'Bình Hòa An Ổn',
}) => PersonalFortune(
  chartName: 'x',
  birthYearCanChi: '',
  birthBranch: '',
  destinyNayin: 'Tuyền Trung Thủy',
  destinyElement: '',
  palaceName: '',
  palaceBranch: '',
  majorStars: const [],
  dailyStars: const [],
  branchRelationType: 'Tam hợp',
  branchRelationDescription: '',
  elementRelationType: '',
  elementRelationDescription: '',
  mutagenStars: mutagens,
  overallScore: 80,
  overallRating: rating,
  careerAdvice: career,
  wealthAdvice: wealth,
  loveAdvice: '',
  healthAdvice: 'd',
  luckyColor: '',
  luckyColorReason: '',
  luckyDirection: '',
  personalizedHours: const [],
);

void main() {
  test('tuần bắt đầu từ Thứ Hai, kể cả khi chọn Chủ Nhật', () {
    final sunday = DateTime(2026, 12, 27);
    final week = weekOf(sunday);
    expect(week.first, DateTime(2026, 12, 21));
    expect(week.last, sunday);
    expect(weekOf(DateTime(2026, 12, 21)).first, DateTime(2026, 12, 21));
    expect(weekOf(DateTime(2026, 12, 31)).last, DateTime(2027, 1, 3));
  });

  test('tiêu đề ngày có âm lịch và can chi năm', () {
    expect(
      dailySubtitle(DateTime(2026, 12, 21)),
      'Thứ Hai · 21/12/2026 (13/11 Bính Ngọ)',
    );
    expect(weekdayShort(DateTime(2026, 12, 27)), 'CN');
  });

  test('nhãn ô giờ rút gọn theo địa chi', () {
    const hour = FortuneHour(
      branch: 'Tý',
      time: '23:00 - 00:59',
      isAuspicious: true,
      starName: 'Hoàng Đạo',
    );
    expect(hourTileLabel(hour), 'Tý · 23–01');
    expect(
      hourTileLabel(
        const FortuneHour(
          branch: 'Giờ Tỵ',
          time: '',
          isAuspicious: false,
          starName: '',
        ),
      ),
      'Tỵ · 09–11',
    );
  });

  test('bỏ thẻ lời khuyên rỗng, giữ thứ tự', () {
    final aspects = aspectsOf(_personal());
    expect(aspects.map((e) => e.$1), [DailyAspect.career, DailyAspect.health]);
  });

  test('Tứ Hóa theo thứ tự Lộc Quyền Khoa Kỵ', () {
    final list = mutagensOf(
      _personal(
        mutagens: const {
          'ky': MutagenStar(star: 'A', palace: 'p'),
          'loc': MutagenStar(star: 'B', palace: 'q'),
        },
      ),
    );
    expect(list.map((e) => e.$1), ['Hóa Lộc', 'Hóa Kỵ']);
  });

  test('tiêu đề vận khí', () {
    expect(
      fortuneHeadline(
        _personal(
          mutagens: const {
            'loc': MutagenStar(star: 'Thiên Đồng', palace: 'Tài Bạch'),
          },
        ),
      ),
      'Hóa Lộc Thiên Đồng chiếu Tài Bạch',
    );
    expect(fortuneHeadline(_personal()), 'Bình Hòa An Ổn');
    expect(fortuneHeadline(_personal(rating: '')), 'Tam hợp');
  });
}
