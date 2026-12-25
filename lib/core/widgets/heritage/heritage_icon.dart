import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Đường dẫn các icon nét mảnh của design system v15.
abstract final class HeritageIcons {
  static const _root = 'assets/images/heritage/icons';
  static const coin = '$_root/coin.svg';
  static const apple = '$_root/apple.svg';
  static const bell = '$_root/bell.svg';
  static const sunrise = '$_root/sunrise.svg';
  static const sun = '$_root/sun.svg';
  static const moon = '$_root/moon.svg';
  static const mic = '$_root/mic.svg';
  static const lotusSmall = '$_root/lotus_small.svg';
  static const book = '$_root/book.svg';
  static const chevronRight = '$_root/chevron_right.svg';
  static const pillarTuvi = '$_root/pillar_tuvi.svg';
  static const pillarPalm = '$_root/pillar_palm.svg';
  static const pillarKinhDich = '$_root/pillar_kinhdich.svg';
  static const pillarPhongThuy = '$_root/pillar_phongthuy.svg';
}

/// Icon SVG một màu: ép toàn bộ nét về [color] nên cùng một file dùng được ở
/// nhiều trạng thái (đang chọn, vô hiệu...).
class HeritageIcon extends StatelessWidget {
  const HeritageIcon(
    this.asset, {
    required this.color,
    this.size = 16,
    super.key,
  });

  final String asset;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}
