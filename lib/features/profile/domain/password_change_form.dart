/// Kiểm tra form đổi mật khẩu. Hàm thuần, không phụ thuộc giao diện để test
/// được riêng. Mỗi hàm trả câu báo lỗi hoặc `null` khi hợp lệ.
abstract final class PasswordChangeForm {
  static const minLength = 8;

  static String? current(String? value) =>
      value == null || value.isEmpty ? 'Vui lòng nhập mật khẩu hiện tại' : null;

  static String? next(String? value, {required String current}) {
    final text = value ?? '';
    if (text.length < minLength) {
      return 'Mật khẩu cần ít nhất $minLength ký tự';
    }
    if (text == current) {
      return 'Mật khẩu mới cần khác mật khẩu hiện tại';
    }
    return null;
  }

  static String? confirm(String? value, {required String next}) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập lại mật khẩu mới';
    return value == next ? null : 'Mật khẩu xác nhận chưa khớp';
  }
}

/// Cách người dùng đăng nhập vào tài khoản, suy ra từ `authProvider` của API.
enum SignInMethod {
  password('Email và mật khẩu'),
  google('Google'),
  apple('Apple');

  const SignInMethod(this.label);
  final String label;

  static SignInMethod from(String authProvider) {
    switch (authProvider.toLowerCase()) {
      case 'google':
        return SignInMethod.google;
      case 'apple':
        return SignInMethod.apple;
      default:
        return SignInMethod.password;
    }
  }
}
