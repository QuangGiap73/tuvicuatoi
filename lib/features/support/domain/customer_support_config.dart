abstract final class CustomerSupportConfig {
  static const hotline = '0896431745';
  static const email = 'mekongholdinght@gmail.com';

  static final phoneUri = Uri(scheme: 'tel', path: hotline);
  static final zaloUri = Uri.parse('https://zalo.me/$hotline');
  static final emailUri = Uri(
    scheme: 'mailto',
    path: email,
    queryParameters: const {'subject': 'Yêu cầu hỗ trợ ứng dụng Tử Vi'},
  );

  static final termsUri = Uri.parse(
    'https://tuvicuatoi.com/phap-ly/dieu-khoan',
  );
  static final privacyUri = Uri.parse(
    'https://tuvicuatoi.com/phap-ly/quyen-rieng-tu',
  );
  static final pricingUri = Uri.parse(
    'https://tuvicuatoi.com/phap-ly/chinh-sach-gia',
  );
  static final disputesUri = Uri.parse(
    'https://tuvicuatoi.com/phap-ly/giai-quyet-tranh-chap',
  );
}
