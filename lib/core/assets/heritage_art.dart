import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Đường dẫn và bộ nhớ đệm ảnh đã giải mã cho design system v15.
///
/// Khung 9 mảnh, nút 3 phần và cánh hoa được vẽ bằng `Canvas`, nên cần
/// `ui.Image` đã giải mã sẵn. [preload] chạy một lần trước `runApp`; khi ảnh
/// chưa có (ví dụ trong test) các widget tự vẽ phương án dự phòng thay vì lỗi.
abstract final class HeritageArt {
  static const _root = 'assets/images/heritage';

  // Khung 9 mảnh.
  static const cardLight = '$_root/frames/v15_card_light.png';
  static const subLight = '$_root/frames/v15_sub_light.png';
  static const cardCrimson = '$_root/frames/v15_card_crimson.png';
  static const cardDark = '$_root/frames/v15_card_dark.png';

  // Nút CTA (42dp) và pill (30dp), mỗi bộ gồm đầu trái, thân, đầu phải.
  static const buttonCrimson = CapsArt._('$_root/buttons/v14_btn_crimson');
  static const buttonGold = CapsArt._('$_root/buttons/v14_btn_gold');
  static const buttonObsidian = CapsArt._('$_root/buttons/v14_btn_obsidian');
  static const pillCrimson = CapsArt._('$_root/pills/v15_pill_crimson');
  static const pillGold = CapsArt._('$_root/pills/v15_pill_gold');
  static const pillObsidian = CapsArt._('$_root/pills/v15_pill_obsidian');

  // Nền và trang trí.
  static const parchmentTexture = '$_root/backgrounds/bg_parchment.png';
  static const lotusDivider = '$_root/illustrations/lotus_divider.png';

  // Ảnh lớn, hiển thị bằng `Image.asset` (không nạp sẵn).
  static const astrologyTexture = '$_root/backgrounds/bg_astrology.png';
  static const readingScene = '$_root/illustrations/frame_reading_scene.png';
  static const avatarLotus = '$_root/avatars/avatar_lotus.png';
  static const avatarClouds = '$_root/avatars/avatar_clouds.png';
  static const avatarNghe = '$_root/avatars/avatar_nghe.png';
  static const avatarPearl = '$_root/avatars/avatar_pearl.png';
  static const posterTuvi = '$_root/posters/poster_tuvi.png';
  static const posterPalm = '$_root/posters/poster_palm.png';
  static const posterKinhDich = '$_root/posters/poster_kinhdich.png';
  static const posterPhongThuy = '$_root/posters/poster_phongthuy.png';
  static const posterDream = '$_root/posters/poster_dream.png';

  /// Tranh minh hoạ 4 cấp gói Xu (túi, hộp, rương, rương rồng), từ nhỏ đến lớn.
  static const coinPacks = [
    '$_root/coins/coin_pack_1.webp',
    '$_root/coins/coin_pack_2.webp',
    '$_root/coins/coin_pack_3.webp',
    '$_root/coins/coin_pack_4.webp',
  ];

  /// Nền hoa văn vàng trên gỗ gụ của màn Splash (460×818).
  static const talisman = '$_root/illustrations/gen_talisman_9x16.png';

  static const petals = [
    '$_root/petals/petal_1.png',
    '$_root/petals/petal_2.png',
    '$_root/petals/petal_3.png',
    '$_root/petals/petal_6.png',
    '$_root/petals/petal_7.png',
    '$_root/petals/petal_11.png',
  ];

  static const _all = [
    cardLight,
    subLight,
    cardCrimson,
    cardDark,
    lotusDivider,
    talisman,
    ...petals,
  ];
  static const _caps = [
    buttonCrimson,
    buttonGold,
    buttonObsidian,
    pillCrimson,
    pillGold,
    pillObsidian,
  ];

  static final _images = <String, ui.Image>{};
  static Future<void>? _loading;

  /// Ảnh đã giải mã, hoặc `null` nếu chưa nạp.
  static ui.Image? image(String path) => _images[path];

  /// Giải mã toàn bộ ảnh nhỏ dùng cho khung, nút và hoa rơi. Texture nền giấy
  /// (lớn hơn) không nằm ở đây vì được vẽ bằng `Image.asset`.
  static Future<void> preload([AssetBundle? bundle]) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<void> _load(AssetBundle bundle) async {
    final paths = [
      ..._all,
      for (final caps in _caps) ...[caps.left, caps.middle, caps.right],
    ];
    await Future.wait([for (final path in paths) _decode(bundle, path)]);
  }

  static Future<void> _decode(AssetBundle bundle, String path) async {
    final data = await bundle.load(path);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    try {
      _images[path] = (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }
}

/// Bộ ảnh 3 phần của nút/pill: đầu trái, thân kéo giãn, đầu phải.
final class CapsArt {
  const CapsArt._(this._prefix);
  final String _prefix;

  String get left => '${_prefix}_l.png';
  String get middle => '${_prefix}_m.png';
  String get right => '${_prefix}_r.png';
}
