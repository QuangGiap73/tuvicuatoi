import '../../daily_fortune/domain/hour_branch.dart';
import 'home_rhythm.dart';

/// Hành động của hai nút trong thẻ Hero.
enum HomeHeroAction {
  recordDream('Thu âm giấc mơ'),
  castCoins('Lắc 3 đồng xu'),
  askAi('Hỏi AI nhanh'),
  dailyFortune('Vận hôm nay');

  const HomeHeroAction(this.label);
  final String label;
}

/// Nội dung thẻ Hero theo nhịp ngày (đúng văn bản của thiết kế TAB-01).
class HomeHeroContent {
  const HomeHeroContent({
    required this.title,
    required this.primary,
    required this.secondary,
  });

  final String title;
  final HomeHeroAction primary;
  final HomeHeroAction secondary;

  static HomeHeroContent of(HomeRhythm rhythm) => switch (rhythm) {
    HomeRhythm.morning => const HomeHeroContent(
      title: 'Vừa thức giấc? Ghi nhanh giấc mơ trước khi mờ dần',
      primary: HomeHeroAction.recordDream,
      secondary: HomeHeroAction.dailyFortune,
    ),
    HomeRhythm.noon => const HomeHeroContent(
      title: 'Đang cân nhắc một quyết định quan trọng?',
      primary: HomeHeroAction.castCoins,
      secondary: HomeHeroAction.askAi,
    ),
    HomeRhythm.night => const HomeHeroContent(
      title: 'Thư giãn, nhìn lại một ngày trước giờ nghỉ',
      primary: HomeHeroAction.askAi,
      secondary: HomeHeroAction.dailyFortune,
    ),
  };

  /// Dòng phụ dựa trên dữ liệu lịch thật; rỗng dữ liệu thì rơi về câu mặc định.
  static String subtitle({
    required HomeRhythm rhythm,
    required HourBranch branch,
    String? canChiDay,
    Set<HourBranch> auspicious = const {},
  }) {
    if (rhythm == HomeRhythm.noon) {
      return 'Gieo 3 đồng xu Kinh Dịch hoặc đối chiếu nhanh cùng Cố vấn AI';
    }
    if (auspicious.isEmpty) {
      return canChiDay == null || canChiDay.isEmpty
          ? 'Mở Vận hôm nay để xem giờ tốt và hướng xuất hành'
          : 'Hôm nay $canChiDay · Giờ ${branch.label} (${branch.range})';
    }
    if (auspicious.contains(branch)) {
      return 'Giờ ${branch.label} Hoàng Đạo (${branch.range})';
    }
    var next = branch.next;
    for (var i = 0; i < HourBranch.values.length; i++) {
      if (auspicious.contains(next)) {
        return 'Giờ Hoàng Đạo kế tiếp: ${next.label} (${next.range})';
      }
      next = next.next;
    }
    return 'Hôm nay $canChiDay · Giờ ${branch.label}';
  }
}
