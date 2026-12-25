import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/profile/domain/password_change_form.dart';

void main() {
  test('mật khẩu hiện tại bắt buộc', () {
    expect(PasswordChangeForm.current(''), isNotNull);
    expect(PasswordChangeForm.current(null), isNotNull);
    expect(PasswordChangeForm.current('abc'), isNull);
  });

  test('mật khẩu mới: đủ 8 ký tự và khác mật khẩu hiện tại', () {
    expect(PasswordChangeForm.next('1234567', current: 'x'), contains('8'));
    expect(PasswordChangeForm.next('12345678', current: '12345678'), isNotNull);
    expect(PasswordChangeForm.next('12345678', current: 'cu'), isNull);
  });

  test('xác nhận phải khớp mật khẩu mới', () {
    expect(PasswordChangeForm.confirm('', next: 'a'), isNotNull);
    expect(PasswordChangeForm.confirm('b', next: 'a'), isNotNull);
    expect(PasswordChangeForm.confirm('a', next: 'a'), isNull);
  });

  test('cách đăng nhập suy ra từ authProvider', () {
    expect(SignInMethod.from('google'), SignInMethod.google);
    expect(SignInMethod.from('Apple'), SignInMethod.apple);
    expect(SignInMethod.from('credentials'), SignInMethod.password);
    expect(SignInMethod.from('lạ'), SignInMethod.password);
  });
}
