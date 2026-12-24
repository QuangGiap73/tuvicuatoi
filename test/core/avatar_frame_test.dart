import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/avatar/avatar_frame.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';

void main() {
  group('AvatarFrame.fromId', () {
    test('"default", rỗng, null và mã lạ đều là khung mặc định', () {
      expect(AvatarFrame.fromId('default'), AvatarFrame.lotus);
      expect(AvatarFrame.fromId(''), AvatarFrame.lotus);
      expect(AvatarFrame.fromId(null), AvatarFrame.lotus);
      expect(AvatarFrame.fromId('khong-ton-tai'), AvatarFrame.lotus);
      expect(AvatarFrame.fromId('avatar_lotus'), AvatarFrame.lotus);
    });

    test('đọc đúng mã của ba khung còn lại, không phân biệt hoa thường', () {
      expect(AvatarFrame.fromId('avatar_clouds'), AvatarFrame.clouds);
      expect(AvatarFrame.fromId('AVATAR_NGHE'), AvatarFrame.nghe);
      expect(AvatarFrame.fromId(' avatar_pearl '), AvatarFrame.pearl);
    });

    test('mã gửi lên máy chủ khớp mã nhận về', () {
      for (final frame in AvatarFrame.values) {
        expect(AvatarFrame.fromId(frame.id), frame);
      }
    });
  });

  test('khung mặc định luôn mở; ba khung còn lại phụ thuộc cờ máy chủ', () {
    expect(AvatarFrame.lotus.isUnlocked(unlockedAll: false), isTrue);
    for (final frame in [
      AvatarFrame.clouds,
      AvatarFrame.nghe,
      AvatarFrame.pearl,
    ]) {
      expect(frame.isUnlocked(unlockedAll: false), isFalse);
      expect(frame.isUnlocked(unlockedAll: true), isTrue);
    }
  });

  group('AuthUser và khung avatar', () {
    test('đọc avatarFrameId / hasUnlockedAvatarFrames từ /auth/me/', () {
      final user = AuthUser.fromJson({
        'id': 'u1',
        'email': 'a@b.vn',
        'avatarFrameId': 'avatar_nghe',
        'hasUnlockedAvatarFrames': true,
      });
      expect(user.avatarFrameId, 'avatar_nghe');
      expect(user.hasUnlockedAvatarFrames, isTrue);
    });

    test('đọc dạng snake_case của API v1', () {
      final user = AuthUser.fromJson({
        'id': 'u1',
        'email': 'a@b.vn',
        'avatar_frame_id': 'avatar_pearl',
        'has_unlocked_avatar_frames': true,
      });
      expect(user.avatarFrameId, 'avatar_pearl');
      expect(user.hasUnlockedAvatarFrames, isTrue);
    });

    test('thiếu trường thì là khung mặc định, chưa mở khoá', () {
      final user = AuthUser.fromJson({'id': 'u1', 'email': 'a@b.vn'});
      expect(AvatarFrame.fromId(user.avatarFrameId), AvatarFrame.lotus);
      expect(user.hasUnlockedAvatarFrames, isFalse);
    });

    test('lưu/đọc lại bản sao hồ sơ giữ nguyên khung', () {
      final user = AuthUser.fromJson({
        'id': 'u1',
        'email': 'a@b.vn',
        'avatarFrameId': 'avatar_clouds',
        'hasUnlockedAvatarFrames': true,
      });
      final again = AuthUser.fromJson(user.toJson());
      expect(again.avatarFrameId, 'avatar_clouds');
      expect(again.hasUnlockedAvatarFrames, isTrue);
    });

    test('các thao tác cập nhật khác không làm mất khung đang đeo', () {
      final user = AuthUser.fromJson({
        'id': 'u1',
        'email': 'a@b.vn',
        'coinBalance': 10,
        'avatarFrameId': 'avatar_clouds',
        'hasUnlockedAvatarFrames': true,
      });
      for (final next in [
        user.withAvatarUrl('https://x/y.jpg'),
        user.withAiUsage(coinBalance: 5),
        user.withChartSave(coinBalance: 4),
        user.withMembership(packageCode: 'PREMIUM_1M'),
      ]) {
        expect(next.avatarFrameId, 'avatar_clouds');
        expect(next.hasUnlockedAvatarFrames, isTrue);
      }
    });

    test('withAvatarFrame đổi mã khung; bỏ trống cờ thì giữ cờ cũ', () {
      final user = AuthUser.fromJson({
        'id': 'u1',
        'email': 'a@b.vn',
        'hasUnlockedAvatarFrames': true,
      });
      final next = user.withAvatarFrame(frameId: 'avatar_nghe');
      expect(next.avatarFrameId, 'avatar_nghe');
      expect(next.hasUnlockedAvatarFrames, isTrue);
    });
  });
}
