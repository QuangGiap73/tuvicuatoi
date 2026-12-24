import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_frame.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_repository.dart';
import 'package:tuvicuatoi/features/ai_chat/domain/ai_chat_message.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/controllers/ai_chat_controller.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/widgets/chat_answer_body.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/widgets/chat_conversation.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/state/ai_chat_launcher_suppression.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_page_harness.dart';

late FakeChatRepository _chat;
late FakeDetailChartRepository _charts;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  FakeChatRepository? chat,
  AuthSession? session,
  bool signedIn = true,
  String? prompt,
  bool openHistory = false,
  bool selectChart = true,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  final effective = session ?? (signedIn ? chatSession() : null);
  _chat = chat ?? FakeChatRepository();
  _charts = FakeDetailChartRepository([
    chatChart('c1', 'Lá số Tùng'),
    chatChart('c2', 'Lá số Lan', menh: 'Sơn Đầu Hỏa'),
  ]);
  await tester.pumpWidget(
    chatApp(
      chatOverrides(chat: _chat, charts: _charts, session: effective),
      prompt: prompt,
      openHistory: openHistory,
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  if (selectChart && effective != null) {
    await container
        .read(aiChatControllerProvider.notifier)
        .selectChart(chatChart('c1', 'Lá số Tùng'));
  }
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester) async {
  await tester.tap(find.text('Gửi'));
  await tester.pump();
}

void main() {
  testWidgets('mở trang: thẻ Quốc Sư, lời chào, hạn mức và gợi ý câu hỏi', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Hỏi Đáp Tử Vi AI'), findsOneWidget);
    expect(find.text('Quốc Sư Tuệ Chỉ AI'), findsOneWidget);
    expect(find.textContaining('Tùng', findRichText: true), findsWidgets);
    expect(find.textContaining('Kiếm Phong Kim'), findsOneWidget);
    expect(find.text('LỜI CHÀO TỪ QUỐC SƯ'), findsOneWidget);
    expect(find.text('Còn 2/3 lượt hỏi miễn phí hôm nay'), findsOneWidget);
    expect(find.text('Công danh'), findsOneWidget);
    expect(find.text('Đổi lá số'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chưa đăng nhập: báo cần đăng nhập, không có ô nhập', (
    tester,
  ) async {
    await _pump(tester, signedIn: false);

    expect(find.text('Đăng nhập để trò chuyện'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chưa chọn lá số: mời chọn lá số, ô nhập bị khóa', (
    tester,
  ) async {
    await _pump(tester, selectChart: false);

    expect(find.text('Chọn lá số để bắt đầu'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'gõ câu hỏi rồi Gửi: hiện câu hỏi và câu trả lời, gửi đúng body',
    (tester) async {
      await _pump(tester);
      await _type(tester, 'Năm nay tôi nên làm gì?');
      await _tapSend(tester);
      await _settle(tester);

      expect(find.text('Năm nay tôi nên làm gì?'), findsOneWidget);
      expect(find.text('Cung Quan Lộc'), findsOneWidget);
      expect(find.textContaining('Tử Vi'), findsWidgets);
      expect(_chat.requests, hasLength(1));
      final request = _chat.requests.single;
      expect(request.message, 'Năm nay tôi nên làm gì?');
      expect(request.focusPalace, isNull);
      expect(request.chartName, 'Tùng');
      expect(request.history, isEmpty);
      // Ô nhập được làm rỗng sau khi gửi.
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'chip gợi ý gửi ngay kèm focusPalace; câu sau mang theo history',
    (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Công danh'));
      await tester.pump();
      await _settle(tester);

      expect(_chat.requests, hasLength(1));
      expect(_chat.requests.first.focusPalace, 'Quan Lộc');
      expect(
        _chat.requests.first.message,
        '[Cung đang luận giải: Quan Lộc]\n\n'
        'Công danh, sự nghiệp của tôi năm nay thế nào?',
      );
      // Câu trả lời gắn với cung Quan Lộc nên có liên kết "Soi cung".
      expect(find.text('Soi cung Quan Lộc'), findsOneWidget);

      await _type(tester, 'Còn tài lộc?');
      await _tapSend(tester);
      await _settle(tester);

      final second = _chat.requests.last;
      expect(second.history.map((turn) => turn.isUser), [true, false]);
      expect(second.history.first.text, contains('Công danh'));
      expect(second.history.last.text, contains('Tử Vi'));
      expect(second.history.map((turn) => turn.toJson()['sender']), [
        'user',
        'ai',
      ]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('"Soi cung X" mở bảng Soi cung của cung đó', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Công danh'));
    await tester.pump();
    await _settle(tester);

    await tester.tap(find.text('Soi cung Quan Lộc'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Soi cung QUAN LỘC'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'đang trả lời: chỉ thẻ đang stream dựng lại, phần khác đứng yên',
    (tester) async {
      final chat = FakeChatRepository()
        ..reply = List.filled(20, 'Nội dung luận giải dài.').join(' ')
        ..chunkDelay = const Duration(milliseconds: 150);
      await _pump(tester, chat: chat);
      await _type(tester, 'Hỏi dài');
      await _tapSend(tester);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Hỏi dài'), findsOneWidget);
      final rebuilt = <String>{};
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        rebuilt.add(
          '${element.widget.runtimeType}${builtOnce ? '' : '(first)'}',
        );
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 160));
      }
      debugOnRebuildDirtyWidget = previous;

      expect(rebuilt, isNot(contains('ChatChartHeader')));
      expect(rebuilt, isNot(contains('ChatComposer')));
      expect(rebuilt, isNot(contains('ChatSuggestionStrip')));
      expect(rebuilt, isNot(contains('ChatGreetingCard')));
      await _settle(tester);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('hết lượt miễn phí: hỏi xác nhận dùng Xu; Để sau thì không gửi', (
    tester,
  ) async {
    await _pump(tester, session: chatSession(left: 0));
    expect(find.text('Hết lượt miễn phí · 100 Xu mỗi câu hỏi'), findsOneWidget);

    await _type(tester, 'Câu hỏi trả phí');
    await _tapSend(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Hỏi Tử Vi AI'), findsOneWidget);
    expect(find.textContaining('100 Xu'), findsWidgets);
    expect(_chat.requests, isEmpty);
    // Nút AI nổi được nhường chỗ khi bảng mở.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(container.read(aiChatLauncherSuppressionProvider), 1);

    await tester.tap(find.text('Để sau'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_chat.requests, isEmpty);
    expect(container.read(aiChatLauncherSuppressionProvider), 0);
    // Câu hỏi vẫn còn trong ô nhập để người dùng sửa/gửi lại.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Câu hỏi trả phí',
    );

    await _tapSend(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Gửi câu hỏi'));
    await tester.pump();
    await _settle(tester);
    expect(_chat.requests, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('máy chủ báo thiếu Xu: mở bảng Không đủ Xu với nút nạp', (
    tester,
  ) async {
    final chat = FakeChatRepository()
      ..failure = const AiChatException(
        AiChatFailureDetails(
          message: 'Bạn không đủ Xu.',
          code: 'INSUFFICIENT_COINS',
          requiredCoins: 100,
        ),
      );
    await _pump(tester, chat: chat);
    await _type(tester, 'Hỏi tiếp');
    await _tapSend(tester);
    await _settle(tester);

    expect(find.text('Không đủ Xu'), findsOneWidget);
    expect(find.text('Bạn không đủ Xu.'), findsOneWidget);
    expect(find.text('Nạp Xu'), findsOneWidget);
    expect(find.text('Xem gói hội viên'), findsOneWidget);
    // Câu hỏi bị đánh dấu chưa gửi được.
    expect(find.text('Chưa gửi được câu hỏi này'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Đổi lá số: bảng BS-07, chọn lá khác nạp lá đó vào chat', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Đổi lá số'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Đổi Nhanh Lá Số'), findsOneWidget);
    expect(find.text('Đang xem'), findsOneWidget);
    expect(find.textContaining('15/08/1995 · Giờ Mùi'), findsWidgets);
    expect(find.text('Lập lá số mới'), findsOneWidget);

    await tester.tap(find.text('Lan'));
    await tester.pump();
    await _settle(tester);

    expect(_charts.loaded, contains('c2'));
    expect(find.text('Đổi Nhanh Lá Số'), findsNothing);
    expect(find.textContaining('Sơn Đầu Hỏa'), findsOneWidget);

    // Mở lại: nhãn "Đang xem" đã chuyển sang lá vừa chọn, lá cũ không còn.
    await tester.tap(find.text('Đổi lá số'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    Finder rowOf(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(HeritageFrame),
    );
    expect(
      find.descendant(of: rowOf('Lan').first, matching: find.text('Đang xem')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rowOf('Tùng').first, matching: find.text('Đang xem')),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mở với history=true: hiện bảng Lịch sử trò chuyện', (
    tester,
  ) async {
    final chat = FakeChatRepository();
    await _pump(tester, chat: chat, openHistory: true);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Lịch sử trò chuyện'), findsOneWidget);
    expect(find.text('Chưa có lịch sử trò chuyện'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đang chờ AI: vẫn gõ được câu sau nhưng chưa gửi được', (
    tester,
  ) async {
    final chat = FakeChatRepository()..hold = Completer<void>();
    await _pump(tester, chat: chat);
    await _type(tester, 'Hỏi');
    await _tapSend(tester);
    await tester.pump(const Duration(milliseconds: 250));

    // Ô nhập không bị khóa (bàn phím không đóng), nhưng Gửi bị vô hiệu.
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    await _type(tester, 'Câu tiếp theo');
    await _tapSend(tester);
    expect(_chat.requests, hasLength(1));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Câu tiếp theo',
    );

    chat.hold!.complete();
    await _settle(tester);
    await _tapSend(tester);
    await _settle(tester);
    expect(_chat.requests, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'lịch sử dài: chỉ dựng 40 tin mới nhất và mở ra là ở tin mới nhất',
    (tester) async {
      final chat = FakeChatRepository()
        ..history = [
          for (var i = 0; i < 60; i++) ...[
            AiChatMessage(
              id: 'u$i',
              role: AiChatRole.user,
              content: 'Câu hỏi số $i',
              createdAt: DateTime(2026, 1, 1, 10, i),
            ),
            AiChatMessage(
              id: 'a$i',
              role: AiChatRole.assistant,
              content: 'Trả lời số $i',
              createdAt: DateTime(2026, 1, 1, 10, i, 30),
            ),
          ],
        ];
      const premium = AuthSession(
        token: 't',
        user: AuthUser(
          id: 'u1',
          email: 'a@example.com',
          fullName: 'T',
          coinBalance: 250,
          isPremium: true,
          role: 'member',
          authProvider: 'credentials',
          hasAiChatHistory: true,
          dailyAiQuestionsLeft: 2,
          aiDailyLimit: 3,
        ),
      );
      await _pump(tester, chat: chat, session: premium);
      await _settle(tester);

      // Đã xuống cuối: thấy câu mới nhất, chưa thấy câu cũ.
      expect(find.text('Trả lời số 59'), findsOneWidget);
      expect(find.text('Câu hỏi số 0'), findsNothing);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.pixels, position.maxScrollExtent);
      // Thẻ lá số đã trượt đi cùng nội dung, nhường chỗ cho phần đọc.
      expect(find.text('Quốc Sư Tuệ Chỉ AI'), findsNothing);

      // Kéo lên tận đầu: có dòng báo tin cũ hơn, dẫn tới bảng Lịch sử.
      for (var i = 0; i < 30; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
        await tester.pump();
      }
      expect(
        find.text(
          '${120 - chatVisibleMessages} tin cũ hơn · Xem trong Lịch sử',
        ),
        findsOneWidget,
      );
      // Lên tới đầu thì thẻ lá số hiện lại.
      expect(find.text('Quốc Sư Tuệ Chỉ AI'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('AI trả lời xong: thẻ được cập nhật tại chỗ, không dựng lại', (
    tester,
  ) async {
    final chat = FakeChatRepository()
      ..reply = List.filled(30, 'Nội dung luận giải.').join(' ')
      ..hold = Completer<void>();
    await _pump(tester, chat: chat);
    await _type(tester, 'Hỏi');
    await _tapSend(tester);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.pump(const Duration(milliseconds: 400));
    final during = tester.state(find.byType(ChatAnswerBody));
    chat.hold!.complete();
    await _settle(tester);

    expect(find.byType(ChatAnswerBody), findsOneWidget);
    expect(
      identical(tester.state(find.byType(ChatAnswerBody)), during),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('lịch sử gửi kèm bỏ tin lỗi, giới hạn số lượt và độ dài', () async {
    final chat = FakeChatRepository();
    final container = ProviderContainer(
      overrides: chatOverrides(
        chat: chat,
        charts: FakeDetailChartRepository([chatChart('c1', 'Lá số Tùng')]),
        session: chatSession(),
      ),
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);
    final controller = container.read(aiChatControllerProvider.notifier);
    await controller.selectChart(chatChart('c1', 'Lá số Tùng'));

    chat.reply = 'x' * 1500;
    for (var i = 0; i < 5; i++) {
      await controller.send('Câu $i');
    }
    chat.failure = const AiChatException(
      AiChatFailureDetails(message: 'Lỗi mạng'),
    );
    await controller.send('Câu lỗi');
    chat.failure = null;
    await controller.send('Câu cuối');

    final turns = chat.requests.last.history;
    expect(turns, hasLength(AiChatController.historyTurns));
    expect(turns.every((turn) => turn.text.length <= 700), isTrue);
    expect(turns.any((turn) => turn.text == 'Câu lỗi'), isFalse);
    expect(turns.last.isUser, isFalse);
  });
}
