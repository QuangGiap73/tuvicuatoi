import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/support/domain/customer_support_config.dart';
import 'package:tuvicuatoi/features/support/presentation/customer_support_page.dart';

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

  for (final width in [288.0, 390.0]) {
    testWidgets('support page fits ${width.toInt()}dp', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CustomerSupportPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('HỖ TRỢ KHÁCH HÀNG'), findsOneWidget);
      expect(find.text(CustomerSupportConfig.hotline), findsNWidgets(2));
      expect(find.text(CustomerSupportConfig.email), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
