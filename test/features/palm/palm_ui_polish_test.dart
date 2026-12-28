import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/audio/palm_audio_controls.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/palm_start_tips.dart';
import 'package:tuvicuatoi/features/palm/presentation/widgets/ritual/palm_tip_strip.dart';
import 'package:tuvicuatoi/features/palm/state/palm_audio_state.dart';

/// Dựng [child] trong khung rộng [width] dp, nền tối như màn thật.
Future<void> _pump(WidgetTester tester, double width, Widget child) async {
  tester.view.physicalSize = Size(width * 2, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFF1A0E0B),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('thanh điều khiển giọng đọc', () {
    for (final width in [288.0, 320.0, 360.0, 412.0]) {
      testWidgets('đủ 5 nút, không tràn ở ${width.toInt()}dp', (tester) async {
        var forward = 0;
        await _pump(
          tester,
          width,
          PalmAudioControls(
            state: const PalmAudioState(),
            onToggle: () {},
            onPrevious: () {},
            onNext: () {},
            onBack15: () {},
            onForward15: () => forward++,
          ),
        );
        expect(tester.takeException(), isNull);
        // Nút ngoài cùng bên phải phải nằm trọn trong màn hình (trước đây bị
        // cắt ở màn 320dp).
        final forwardIcon = find.byIcon(Icons.refresh_rounded);
        expect(forwardIcon, findsOneWidget);
        expect(tester.getTopRight(forwardIcon).dx, lessThanOrEqualTo(width));
        expect(forward, 0);
      });
    }
  });

  group('vạch mẹo chụp', () {
    testWidgets('chữ dài xuống hai dòng thay vì bị cắt ở màn hẹp', (
      tester,
    ) async {
      await _pump(
        tester,
        280,
        const PalmTipStrip(['Đủ ánh sáng', 'Không chói', 'Mã hóa NĐ13']),
      );
      expect(tester.takeException(), isNull);
      for (final tip in ['Đủ ánh sáng', 'Không chói', 'Mã hóa NĐ13']) {
        final text = tester.widget<Text>(find.text(tip));
        expect(text.maxLines, 2);
        expect(text.overflow, TextOverflow.ellipsis);
      }
    });
  });

  group('phần mẹo ở màn khởi động', () {
    for (final width in [288.0, 360.0]) {
      testWidgets('hiện đủ lợi ích và mẹo, không tràn ở ${width.toInt()}dp', (
        tester,
      ) async {
        await _pump(tester, width, const PalmStartTips());
        expect(tester.takeException(), isNull);
        expect(find.text('Bạn Sẽ Nhận Được'), findsOneWidget);
        expect(find.text('16 hồi luận giải'), findsOneWidget);
        expect(find.text('Nghe giọng đọc AI'), findsOneWidget);
        expect(find.textContaining('Mở rộng các ngón'), findsOneWidget);
      });
    }
  });
}
