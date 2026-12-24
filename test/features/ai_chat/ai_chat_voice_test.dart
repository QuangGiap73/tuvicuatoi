import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/speech/speech_engine.dart';
import 'package:tuvicuatoi/core/speech/speech_input_controller.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/controllers/ai_chat_controller.dart';

import 'chat_page_harness.dart';

class FakeSpeechEngine implements SpeechEngine {
  SpeechIssue? startIssue;
  int starts = 0;
  int stops = 0;
  int cancels = 0;
  void Function(String)? onText;
  void Function()? onEnd;
  void Function(SpeechIssue)? onIssue;

  @override
  Future<SpeechIssue?> start({
    required void Function(String text) onText,
    required void Function() onEnd,
    required void Function(SpeechIssue issue) onIssue,
  }) async {
    starts++;
    this.onText = onText;
    this.onEnd = onEnd;
    this.onIssue = onIssue;
    return startIssue;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> cancel() async => cancels++;
}

late FakeChatRepository _chat;

Future<FakeSpeechEngine> _pump(
  WidgetTester tester, {
  SpeechIssue? startIssue,
  bool selectChart = true,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  final engine = FakeSpeechEngine()..startIssue = startIssue;
  _chat = FakeChatRepository();
  final charts = FakeDetailChartRepository([chatChart('c1', 'Lá số Tùng')]);
  await tester.pumpWidget(
    chatApp([
      ...chatOverrides(chat: _chat, charts: charts, session: chatSession()),
      speechEngineProvider.overrideWithValue(engine),
    ]),
  );
  if (selectChart) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await container
        .read(aiChatControllerProvider.notifier)
        .selectChart(chatChart('c1', 'Lá số Tùng'));
  }
  await tester.pump(const Duration(milliseconds: 100));
  return engine;
}

Future<void> _tapMic(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(RegExp('giọng nói')));
  await tester.pump();
}

String _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets(
    'bấm Mic: bắt đầu nghe, chữ nhận được điền vào ô và không tự gửi',
    (tester) async {
      final engine = await _pump(tester);
      await _tapMic(tester);

      expect(engine.starts, 1);
      expect(find.bySemanticsLabel('Dừng nhập bằng giọng nói'), findsOneWidget);

      engine.onText!('năm nay công danh');
      await tester.pump();
      expect(_field(tester), 'năm nay công danh');
      engine.onText!('năm nay công danh của tôi thế nào');
      await tester.pump();
      expect(_field(tester), 'năm nay công danh của tôi thế nào');
      expect(_chat.requests, isEmpty, reason: 'chỉ điền chữ, không tự gửi');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('chữ đã gõ trước đó được giữ, lời nói nối vào sau', (
    tester,
  ) async {
    final engine = await _pump(tester);
    await tester.enterText(find.byType(TextField), 'Xin hỏi');
    await _tapMic(tester);
    engine.onText!('về tình duyên');
    await tester.pump();

    expect(_field(tester), 'Xin hỏi về tình duyên');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bấm Mic lần nữa thì dừng nghe và giữ chữ đã nhận', (
    tester,
  ) async {
    final engine = await _pump(tester);
    await _tapMic(tester);
    engine.onText!('tài lộc');
    await tester.pump();
    await _tapMic(tester);

    expect(engine.stops, 1);
    expect(find.bySemanticsLabel('Nhập bằng giọng nói'), findsOneWidget);
    expect(_field(tester), 'tài lộc');
    // Kết quả chốt đến sau khi dừng vẫn được nhận, nhưng Mic không bật lại.
    engine.onText!('tài lộc năm sau');
    await tester.pump();
    expect(_field(tester), 'tài lộc năm sau');
    expect(find.bySemanticsLabel('Nhập bằng giọng nói'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hệ điều hành tự ngắt vì im lặng: nút Mic trở lại bình thường', (
    tester,
  ) async {
    final engine = await _pump(tester);
    await _tapMic(tester);
    engine.onText!('sức khỏe');
    await tester.pump();
    engine.onEnd!();
    await tester.pump();

    expect(find.bySemanticsLabel('Nhập bằng giọng nói'), findsOneWidget);
    expect(_field(tester), 'sức khỏe');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chưa cấp quyền micro: báo cách bật, không điền gì', (
    tester,
  ) async {
    await _pump(tester, startIssue: SpeechIssue.permissionDenied);
    await _tapMic(tester);
    await tester.pump();

    expect(find.textContaining('cho phép dùng micro'), findsOneWidget);
    expect(find.bySemanticsLabel('Nhập bằng giọng nói'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('máy chưa có tiếng Việt: báo đúng nguyên nhân', (tester) async {
    await _pump(tester, startIssue: SpeechIssue.noVietnamese);
    await _tapMic(tester);
    await tester.pump();

    expect(find.textContaining('nhận dạng tiếng Việt'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'không nghe rõ khi chưa có chữ: báo thử lại; đã có chữ thì im lặng',
    (tester) async {
      final engine = await _pump(tester);
      await _tapMic(tester);
      engine.onIssue!(SpeechIssue.noMatch);
      await tester.pump();
      expect(find.textContaining('chưa nghe rõ'), findsOneWidget);

      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold).first),
      ).clearSnackBars();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('chưa nghe rõ'), findsNothing);
      await _tapMic(tester);
      engine.onText!('hôn nhân');
      await tester.pump();
      engine.onIssue!(SpeechIssue.noMatch);
      await tester.pump();
      expect(find.textContaining('chưa nghe rõ'), findsNothing);
      expect(_field(tester), 'hôn nhân');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('bấm Gửi lúc đang nghe: dừng micro rồi gửi câu hỏi', (
    tester,
  ) async {
    final engine = await _pump(tester);
    await _tapMic(tester);
    engine.onText!('công danh');
    await tester.pump();
    await tester.tap(find.text('Gửi'));
    await tester.pump();

    expect(engine.cancels, 1);
    expect(_chat.requests, hasLength(1));
    expect(_field(tester), isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('thoát trang giữa chừng thì tắt micro', (tester) async {
    final engine = await _pump(tester);
    await _tapMic(tester);
    await tester.pumpWidget(const SizedBox());

    expect(engine.cancels, greaterThanOrEqualTo(1));
  });

  testWidgets('chưa chọn lá số thì Mic tắt', (tester) async {
    final engine = await _pump(tester, selectChart: false);
    await tester.tap(
      find.bySemanticsLabel('Nhập bằng giọng nói'),
      warnIfMissed: false,
    );
    await tester.pump();

    expect(engine.starts, 0);
    await tester.pumpWidget(const SizedBox());
  });

  test('chọn giọng tiếng Việt: ưu tiên vi_VN, chấp nhận vi khác', () {
    expect(
      DeviceSpeechEngine.pickVietnameseLocale(['en_US', 'vi-VN', 'vi_US']),
      'vi-VN',
    );
    expect(
      DeviceSpeechEngine.pickVietnameseLocale(['en_US', 'vi_US']),
      'vi_US',
    );
    expect(DeviceSpeechEngine.pickVietnameseLocale(['en_US', 'fr_FR']), isNull);
  });

  test('gom mã lỗi của hệ điều hành', () {
    expect(DeviceSpeechEngine.mapError('error_no_match'), SpeechIssue.noMatch);
    expect(
      DeviceSpeechEngine.mapError('error_permission'),
      SpeechIssue.permissionDenied,
    );
    expect(DeviceSpeechEngine.mapError('error_network'), SpeechIssue.network);
    expect(DeviceSpeechEngine.mapError('lạ'), SpeechIssue.other);
  });
}
