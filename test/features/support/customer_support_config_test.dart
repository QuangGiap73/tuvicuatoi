import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/support/domain/customer_support_config.dart';

void main() {
  test('support configuration uses the published contact and legal links', () {
    expect(CustomerSupportConfig.hotline, '0896431745');
    expect(CustomerSupportConfig.email, 'mekongholdinght@gmail.com');
    expect(CustomerSupportConfig.termsUri.path, '/phap-ly/dieu-khoan');
    expect(CustomerSupportConfig.privacyUri.path, '/phap-ly/quyen-rieng-tu');
    expect(CustomerSupportConfig.pricingUri.path, '/phap-ly/chinh-sach-gia');
    expect(
      CustomerSupportConfig.disputesUri.path,
      '/phap-ly/giai-quyet-tranh-chap',
    );
  });
}
