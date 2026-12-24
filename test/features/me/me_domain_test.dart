import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/me/domain/me_menu.dart';
import 'package:tuvicuatoi/features/me/domain/me_profile.dart';

AuthUser _user({
  String fullName = 'Nguyễn Hoàng Tùng',
  String? displayName,
  String email = 'tung@tuvicuatoi.com',
  bool premium = false,
  String? packageName,
}) => AuthUser(
  id: 'u1',
  email: email,
  fullName: fullName,
  displayName: displayName,
  coinBalance: 250,
  isPremium: premium,
  packageName: packageName,
  role: 'member',
  authProvider: 'credentials',
);

void main() {
  group('meDisplayName', () {
    test('ưu tiên họ tên, rồi tên hiển thị, rồi phần trước @ của email', () {
      expect(meDisplayName(_user()), 'Nguyễn Hoàng Tùng');
      expect(meDisplayName(_user(fullName: '  ', displayName: 'Tùng')), 'Tùng');
      expect(meDisplayName(_user(fullName: '', displayName: null)), 'tung');
      expect(meDisplayName(_user(fullName: '', email: '')), 'Thành viên');
    });
  });

  group('meBadgeLabel', () {
    test('tài khoản thường là Thành Viên', () {
      expect(meBadgeLabel(_user()), 'Thành Viên');
    });

    test('hội viên: dùng tên gói nếu ngắn, không thì nhãn mặc định', () {
      expect(meBadgeLabel(_user(premium: true)), 'Hội Viên Cao Cấp');
      expect(
        meBadgeLabel(_user(premium: true, packageName: 'Gói Vàng')),
        'Gói Vàng',
      );
      expect(
        meBadgeLabel(
          _user(premium: true, packageName: 'Gói hội viên trọn đời đặc biệt'),
        ),
        'Hội Viên Cao Cấp',
      );
    });
  });

  test('meProfileOf so sánh theo giá trị (provider không dựng lại vô ích)', () {
    expect(meProfileOf(_user()), meProfileOf(_user()));
    expect(meProfileOf(_user()) == meProfileOf(_user(premium: true)), isFalse);
  });

  test('meInitial lấy chữ cái đầu viết hoa', () {
    expect(meInitial('tùng'), 'T');
    expect(meInitial('  '), isNull);
  });

  test('menu: ba nhóm sáng/tối/sáng, mỗi đích chỉ xuất hiện một lần', () {
    expect(meMenuGroups.map((g) => g.dark), [false, true, false]);
    final all = [
      for (final g in meMenuGroups)
        for (final i in g.items) i.destination,
    ];
    expect(all.toSet().length, all.length);
    expect(all.toSet(), MeDestination.values.toSet());
  });
}
