import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_history_store.dart';
import 'package:tuvicuatoi/features/ai_chat/data/ai_chat_repository.dart';
import 'package:tuvicuatoi/features/ai_chat/domain/ai_chat_message.dart';
import 'package:tuvicuatoi/features/ai_chat/presentation/ai_chat_page.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/data/chart_repository.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart_detail.dart';
import 'package:tuvicuatoi/features/wallet/data/wallet_repository.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';

import '../daily_fortune/daily_page_harness.dart';

/// Một lần gọi `sendMessage` mà trang đã gửi đi.
class SentRequest {
  SentRequest({
    required this.message,
    required this.focusPalace,
    required this.chartName,
    required this.history,
  });

  final String message;
  final String? focusPalace;
  final String? chartName;
  final List<AiChatTurn> history;
}

/// Kho AI giả: ghi lại yêu cầu, trả lời theo kịch bản, và có thể giữ stream
/// ở giữa chừng ([hold]) để kiểm tra trạng thái đang trả lời.
class FakeChatRepository extends AiChatRepository {
  FakeChatRepository() : super(Dio());

  final requests = <SentRequest>[];
  String reply = '## Cung Quan Lộc\nCon có **Tử Vi** đồng cung.';
  AiChatException? failure;
  AiChatUsageUpdate? usage = const AiChatUsageUpdate(
    coinBalance: 250,
    dailyAiQuestionsLeft: 1,
    dailyQuestionsUsed: 2,
    aiDailyLimit: 3,
    hasUnlimitedAi: false,
  );
  List<AiChatMessage> history = const [];

  /// Khác `null`: trả lời thành 10 đợt token cách nhau từng này thời gian.
  Duration? chunkDelay;

  /// Khác `null`: sau token đầu tiên, stream chờ tới khi hoàn thành.
  Completer<void>? hold;

  @override
  Future<List<AiChatMessage>> getHistory({
    required String chartId,
    String? chartName,
    CancelToken? cancelToken,
  }) async => history;

  @override
  Stream<AiChatStreamEvent> sendMessage({
    required String message,
    required String chartId,
    required Map<String, dynamic> chartData,
    String? focusPalace,
    String? chartName,
    List<AiChatTurn> history = const [],
    CancelToken? cancelToken,
  }) async* {
    requests.add(
      SentRequest(
        message: message,
        focusPalace: focusPalace,
        chartName: chartName,
        history: history,
      ),
    );
    if (failure != null) throw failure!;
    if (chunkDelay != null) {
      final size = (reply.length / 10).ceil();
      for (var i = 0; i < reply.length; i += size) {
        await Future<void>.delayed(chunkDelay!);
        yield AiChatDelta(
          reply.substring(i, i + size > reply.length ? reply.length : i + size),
        );
      }
      yield AiChatDone(reply, usage: usage);
      return;
    }
    yield AiChatDelta(reply.substring(0, reply.length ~/ 2));
    if (hold != null) await hold!.future;
    yield AiChatDelta(reply.substring(reply.length ~/ 2));
    yield AiChatDone(reply, usage: usage);
  }
}

class MemoryHistoryStore implements AiChatHistoryStore {
  @override
  Future<void> delete({
    required String userId,
    required String chartId,
  }) async {}

  @override
  Future<void> deleteUser({required String userId}) async {}

  @override
  Future<List<AiChatMessage>> read({
    required String userId,
    required String chartId,
  }) async => const [];

  @override
  Future<void> write({
    required String userId,
    required String chartId,
    required List<AiChatMessage> messages,
  }) async {}
}

/// Kho lá số giả có cả chi tiết lá số, ghi lại lá số đã được nạp.
class FakeDetailChartRepository extends FakeChartRepository {
  FakeDetailChartRepository(super.charts);

  final loaded = <String>[];

  @override
  Future<SavedChartDetail> getChartDetail(
    SavedChart chart, {
    CancelToken? cancelToken,
  }) async {
    loaded.add(chart.id);
    return SavedChartDetail(
      summary: chart,
      chartData: {
        'palaces': [
          {'id': 'p1', 'name': 'Quan Lộc', 'branch': 'Tỵ', 'canChi': 'Quý Tỵ'},
        ],
      },
    );
  }
}

SavedChart chatChart(
  String id,
  String name, {
  String menh = 'Kiếm Phong Kim',
}) => SavedChart(
  id: id,
  name: name,
  gender: 'Nam',
  solarDate: '15/08/1995',
  lunarDate: '',
  createdAt: '',
  hourBranch: 'Mùi',
  menh: menh,
  cuc: 'Thủy Nhị Cục',
);

AuthSession chatSession({
  int? left = 2,
  int coins = 250,
  bool unlimited = false,
}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@example.com',
    fullName: 'Nguyễn Văn Tùng',
    coinBalance: coins,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
    dailyAiQuestionsLeft: left,
    dailyQuestionsUsed: left == null ? null : 3 - left,
    aiDailyLimit: 3,
    hasUnlimitedAi: unlimited,
  ),
);

class _Wallet extends FakeWalletRepository {
  @override
  Future<FeatureCosts> getFeatureCosts({CancelToken? cancelToken}) async =>
      const FeatureCosts({'ai_chat': 100});
}

List<Override> chatOverrides({
  required FakeChatRepository chat,
  required FakeDetailChartRepository charts,
  AuthSession? session,
}) => [
  authControllerProvider.overrideWith(() => FakeAuth(session)),
  aiChatRepositoryProvider.overrideWithValue(chat),
  aiChatHistoryStoreProvider.overrideWithValue(MemoryHistoryStore()),
  chartRepositoryProvider.overrideWithValue(charts),
  walletRepositoryProvider.overrideWithValue(_Wallet()),
];

Widget chatApp(
  List<Override> overrides, {
  String? prompt,
  bool openHistory = false,
}) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    home: AiChatPage(initialPrompt: prompt, openHistory: openHistory),
  ),
);
