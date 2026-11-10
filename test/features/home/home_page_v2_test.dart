import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/home/presentation/home_page_v2.dart';
import 'package:tuvicuatoi/features/home/presentation/providers/home_providers.dart';

void main() {
  for (final size in [const Size(320, 568), const Size(430, 932)]) {
    testWidgets('home v2 fits ${size.width}x${size.height} without overflow', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [homeCoinBalanceProvider.overrideWithValue(410)],
          child: const MaterialApp(home: HomePageV2()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CUNG TỬ VI'), findsOneWidget);
      expect(find.text('Tính năng nổi bật'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
