import '../assets/heritage_art.dart';

/// Bộ Khung Avatar Hoàng Gia (SH-06).
///
/// Máy chủ chỉ lưu mã khung đang đeo (`avatarFrameId`, mặc định `"default"`) và
/// một cờ duy nhất `hasUnlockedAvatarFrames` cho cả bộ: khung mặc định luôn
/// dùng được, ba khung còn lại chỉ dùng khi cờ này bật.
enum AvatarFrame {
  lotus(
    id: 'default',
    title: 'Liên Hoa Hoàng Kim',
    subtitle: 'Khung Mặc Định',
    asset: HeritageArt.avatarLotus,
    alwaysUnlocked: true,
  ),
  clouds(
    id: 'avatar_clouds',
    title: 'Mây Đỏ Cung Đình',
    subtitle: 'Ấn Ký Chu Sa',
    asset: HeritageArt.avatarClouds,
  ),
  nghe(
    id: 'avatar_nghe',
    title: 'Linh Nghê Hộ Mệnh',
    subtitle: 'Thần Thú Việt Cổ',
    asset: HeritageArt.avatarNghe,
  ),
  pearl(
    id: 'avatar_pearl',
    title: 'Ngọc Trai Dải Lụa',
    subtitle: 'Trân Châu Đế Đô',
    asset: HeritageArt.avatarPearl,
  );

  const AvatarFrame({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.asset,
    this.alwaysUnlocked = false,
  });

  /// Mã gửi/nhận với máy chủ (`avatar_frame_id`).
  final String id;
  final String title;
  final String subtitle;
  final String asset;
  final bool alwaysUnlocked;

  /// Khung dùng được khi: là khung mặc định, hoặc máy chủ đã mở cả bộ.
  bool isUnlocked({required bool unlockedAll}) => alwaysUnlocked || unlockedAll;

  /// Đọc mã từ máy chủ. Rỗng, `"default"` hay mã lạ đều quay về khung mặc định.
  static AvatarFrame fromId(String? raw) {
    final id = raw?.trim().toLowerCase() ?? '';
    if (id == 'avatar_lotus') return lotus;
    for (final frame in values) {
      if (frame.id == id) return frame;
    }
    return lotus;
  }
}
