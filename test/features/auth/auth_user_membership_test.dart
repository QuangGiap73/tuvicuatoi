import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';

void main() {
  test('membership receipt updates the visible current package', () {
    const user = AuthUser(
      id: 'user-1',
      email: 'member@example.com',
      fullName: 'Thành viên',
      coinBalance: 100,
      isPremium: false,
      role: 'member',
      authProvider: 'credentials',
    );

    final updated = user.withMembership(
      packageCode: 'PREMIUM_MONTHLY',
      expiryDate: DateTime(2026, 12, 16),
    );

    expect(updated.isPremium, isTrue);
    expect(updated.packageCode, 'PREMIUM_MONTHLY');
    expect(updated.packageName, 'Gói Premium VIP');
    expect(updated.premiumExpiryDate, isNotNull);
  });

  test('profile parser accepts snake case package fields', () {
    final user = AuthUser.fromJson({
      'id': 'user-1',
      'email': 'member@example.com',
      'package_name': 'Gói Basic',
      'package_code': 'BASIC',
      'package_badge': 'BASIC',
    });

    expect(user.packageName, 'Gói Basic');
    expect(user.packageCode, 'BASIC');
    expect(user.packageBadge, 'BASIC');
  });
}
