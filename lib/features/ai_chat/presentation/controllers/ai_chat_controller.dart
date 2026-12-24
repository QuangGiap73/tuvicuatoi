import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../horoscope/data/chart_repository.dart';
import '../../../horoscope/domain/chart_result.dart';
import '../../../horoscope/domain/saved_chart.dart';
import '../../../horoscope/domain/saved_chart_detail.dart';
import '../../../wallet/presentation/transaction_history_controller.dart';
import '../../../wallet/presentation/wallet_controller.dart';
import '../../data/ai_chat_history_store.dart';
import '../../data/ai_chat_repository.dart';
import '../../domain/ai_chat_message.dart';
import '../state/ai_chat_state.dart';
import '../state/ai_chat_route_activity.dart';

class AiChatController extends Notifier<AiChatState> {
  CancelToken? _chartCancelToken;
  CancelToken? _historyCancelToken;
  CancelToken? _sendCancelToken;
  Timer? _streamFlushTimer;
  int _chartSession = 0;

  /// Số lượt gần nhất gửi kèm làm `history`, và độ dài tối đa mỗi lượt: đủ để AI
  /// nhớ mạch mà không phình body (câu trả lời cũ có thể rất dài).
  static const historyTurns = 6;
  static const historyTurnChars = 700;

  @override
  AiChatState build() {
    ref.watch(authSessionUserIdProvider);
    _chartCancelToken?.cancel('Phiên đăng nhập đã thay đổi');
    _historyCancelToken?.cancel('Phiên đăng nhập đã thay đổi');
    _sendCancelToken?.cancel('Phiên đăng nhập đã thay đổi');
    _streamFlushTimer?.cancel();
    ref.onDispose(() {
      _chartCancelToken?.cancel();
      _historyCancelToken?.cancel();
      _sendCancelToken?.cancel();
      _streamFlushTimer?.cancel();
    });
    return const AiChatState();
  }

  void useGeneratedChart(ChartResult result) {
    ++_chartSession;
    _chartCancelToken?.cancel('Dùng lá số vừa lập');
    _historyCancelToken?.cancel('Dùng lá số vừa lập');
    _sendCancelToken?.cancel('Dùng lá số vừa lập');
    _streamFlushTimer?.cancel();
    final summary = SavedChart(
      id: result.id,
      name: result.fullName,
      gender: result.gender,
      solarDate: result.solarDate,
      lunarDate: result.lunarDate,
      createdAt: '',
      hourBranch: result.hourBranch,
      menh: result.menh,
      cuc: result.cuc,
    );
    state = AiChatState(
      selectedChart: summary,
      selectedChartDetail: SavedChartDetail(
        summary: summary,
        chartData: result.rawData,
      ),
    );
  }

  Future<void> selectChart(SavedChart chart) async {
    if (state.selectedChart?.id == chart.id &&
        state.selectedChartDetail != null) {
      return;
    }
    final session = ++_chartSession;
    _chartCancelToken?.cancel('Chart changed');
    _historyCancelToken?.cancel('Chart changed');
    _sendCancelToken?.cancel('Chart changed');
    _streamFlushTimer?.cancel();
    final chartToken = CancelToken();
    final historyToken = CancelToken();
    _chartCancelToken = chartToken;
    _historyCancelToken = historyToken;

    state = AiChatState(selectedChart: chart, phase: AiChatPhase.loadingChart);

    try {
      final detail = await ref
          .read(chartRepositoryProvider)
          .getChartDetail(chart, cancelToken: chartToken);
      if (session != _chartSession || chartToken.isCancelled) return;
      state = state.copyWith(
        selectedChart: detail.summary,
        selectedChartDetail: detail,
        phase: AiChatPhase.loadingHistory,
        clearError: true,
      );

      final user = ref.read(authControllerProvider).asData?.value?.user;
      if (user == null) {
        state = state.copyWith(phase: AiChatPhase.ready);
        return;
      }
      final localUserId = user.id.isNotEmpty ? user.id : user.email;
      final localHistory = await ref
          .read(aiChatHistoryStoreProvider)
          .read(userId: localUserId, chartId: detail.summary.id);
      if (session != _chartSession || historyToken.isCancelled) return;
      if (localHistory.isNotEmpty) {
        state = state.copyWith(
          messages: localHistory,
          phase: AiChatPhase.loadingHistory,
        );
      }

      final canSyncCloudHistory =
          user.hasAiChatHistory || user.isPremium || user.role == 'admin';
      if (!canSyncCloudHistory) {
        state = state.copyWith(phase: AiChatPhase.ready);
        return;
      }
      final history = await ref
          .read(aiChatRepositoryProvider)
          .getHistory(chartId: detail.summary.id, cancelToken: historyToken);
      if (session != _chartSession || historyToken.isCancelled) return;
      state = state.copyWith(
        messages: history.isNotEmpty
            ? List.unmodifiable(history)
            : localHistory.isNotEmpty
            ? localHistory
            : AiChatState.welcomeMessages,
        phase: AiChatPhase.ready,
      );
      if (history.isNotEmpty) {
        await ref
            .read(aiChatHistoryStoreProvider)
            .write(
              userId: localUserId,
              chartId: detail.summary.id,
              messages: history,
            );
      }
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return;
      _setLoadError(error.userMessage, session);
    } on ChartException catch (error) {
      _setLoadError(error.message, session);
    } on AiChatException catch (error) {
      if (session != _chartSession) return;
      // Chi tiết lá số đã tải thành công; lỗi history không được chặn Chat.
      state = state.copyWith(
        phase: AiChatPhase.ready,
        errorMessage: error.message,
      );
    }
  }

  void _setLoadError(String message, int session) {
    if (session != _chartSession) return;
    state = state.copyWith(phase: AiChatPhase.ready, errorMessage: message);
  }

  /// Gửi câu hỏi. [palace] là cung đang tập trung luận giải (`focusPalace`);
  /// `null` là hỏi chung về cả lá số.
  Future<bool> send(String rawMessage, {String? palace}) async {
    final message = rawMessage.trim();
    if (message.isEmpty || state.isBusy) return false;
    final chart = state.selectedChart;
    final detail = state.selectedChartDetail;
    final user = ref.read(authControllerProvider).asData?.value?.user;
    if (chart == null || detail == null) {
      state = state.copyWith(
        errorMessage: 'Vui lòng chọn và tải đầy đủ một lá số trước khi hỏi.',
      );
      return false;
    }
    if (user == null) {
      state = state.copyWith(errorMessage: 'Vui lòng đăng nhập để sử dụng AI.');
      return false;
    }

    final session = _chartSession;
    final now = DateTime.now();
    final time = _time(now);
    final userId = 'user-${now.microsecondsSinceEpoch}';
    final assistantId = 'assistant-${now.microsecondsSinceEpoch}';
    // Lấy lịch sử TRƯỚC khi thêm câu hỏi mới vào danh sách.
    final history = _recentTurns(state.messages);
    final userMessage = AiChatMessage(
      id: userId,
      role: AiChatRole.user,
      content: message,
      time: time,
      createdAt: now,
      status: AiChatMessageStatus.sending,
      palace: palace,
    );
    state = state.copyWith(
      phase: AiChatPhase.sending,
      messages: List.unmodifiable([...state.messages, userMessage]),
      clearError: true,
      clearFailure: true,
    );

    _sendCancelToken?.cancel('A newer message was sent');
    final token = CancelToken();
    _sendCancelToken = token;
    final responseBuffer = StringBuffer();
    var receivedAssistantContent = false;
    var finalizedAssistant = false;
    AiChatUsageUpdate? usage;
    try {
      // Giữ tiền tố để tương thích backend hiện tại, đồng thời gửi focusPalace
      // riêng theo hợp đồng API mới.
      final contextualMessage = palace == null
          ? message
          : '[Cung đang luận giải: $palace]\n\n$message';
      await for (final event
          in ref
              .read(aiChatRepositoryProvider)
              .sendMessage(
                message: contextualMessage,
                chartId: chart.id,
                chartData: detail.chartData,
                focusPalace: palace,
                chartName: chart.displayName,
                history: history,
                cancelToken: token,
              )) {
        if (session != _chartSession || token.isCancelled) return false;
        if (event is AiChatDelta) {
          responseBuffer.write(event.text);
          receivedAssistantContent = true;
          _scheduleStreamingFlush(
            assistantId: assistantId,
            responseBuffer: responseBuffer,
            time: time,
            userId: userId,
            palace: palace,
            session: session,
            token: token,
          );
        } else if (event is AiChatDone) {
          usage = event.usage ?? usage;
          final finalText = event.fullText.trim().isNotEmpty
              ? event.fullText
              : responseBuffer.toString();
          receivedAssistantContent = finalText.trim().isNotEmpty;
          _streamFlushTimer?.cancel();
          _streamFlushTimer = null;
          _finishAssistant(
            assistantId: assistantId,
            content: finalText,
            time: time,
            userId: userId,
            palace: palace,
          );
          finalizedAssistant = true;
        } else if (event is AiChatStreamError) {
          throw AiChatException(event.details);
        }
      }
      if (!receivedAssistantContent ||
          responseBuffer.isEmpty && !finalizedAssistant) {
        throw AiChatException.message('AI chưa trả về nội dung.');
      }
      if (!finalizedAssistant) {
        _streamFlushTimer?.cancel();
        _streamFlushTimer = null;
        _finishAssistant(
          assistantId: assistantId,
          content: responseBuffer.toString(),
          time: time,
          userId: userId,
          palace: palace,
        );
      }
      final localUserId = user.id.isNotEmpty ? user.id : user.email;
      await ref
          .read(aiChatHistoryStoreProvider)
          .write(
            userId: localUserId,
            chartId: chart.id,
            messages: state.messages,
          );
      if (usage case final update?) {
        _applyUsage(update);
      } else {
        // Compatibility for an older SSE final event without usage metadata.
        // Never call record-question: /ai/chat/ already records the usage.
        try {
          await ref.read(authControllerProvider.notifier).refreshProfile();
        } catch (_) {}
      }
      return true;
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return false;
      _markFailed(userId, error.userMessage);
      return false;
    } on AiChatException catch (error) {
      final usage = error.details.usage;
      if (usage != null) _applyUsage(usage);
      _markFailed(userId, error.message, failure: error.details);
      return false;
    } finally {
      _streamFlushTimer?.cancel();
      _streamFlushTimer = null;
      if (identical(_sendCancelToken, token)) _sendCancelToken = null;
    }
  }

  Future<bool> clearHistory() async {
    if (state.isBusy) return false;
    final chart = state.selectedChart;
    final user = ref.read(authControllerProvider).asData?.value?.user;
    if (chart == null || user == null) {
      state = state.copyWith(
        errorMessage: 'Vui lòng chọn lá số trước khi xóa lịch sử.',
      );
      return false;
    }

    state = state.copyWith(
      phase: AiChatPhase.clearingHistory,
      clearError: true,
    );
    final localUserId = user.id.isNotEmpty ? user.id : user.email;
    try {
      final hasCloudHistory =
          user.hasAiChatHistory || user.isPremium || user.role == 'admin';
      if (hasCloudHistory) {
        await ref
            .read(aiChatRepositoryProvider)
            .clearHistory(chartId: chart.id);
      }
      await ref
          .read(aiChatHistoryStoreProvider)
          .delete(userId: localUserId, chartId: chart.id);
      state = state.copyWith(
        phase: AiChatPhase.ready,
        messages: AiChatState.welcomeMessages,
      );
      return true;
    } on AiChatException catch (error) {
      state = state.copyWith(
        phase: AiChatPhase.ready,
        errorMessage: error.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        phase: AiChatPhase.ready,
        errorMessage: 'Không thể xóa lịch sử trên thiết bị.',
      );
      return false;
    }
  }

  void _scheduleStreamingFlush({
    required String assistantId,
    required StringBuffer responseBuffer,
    required String time,
    required String userId,
    String? palace,
    required int session,
    required CancelToken token,
  }) {
    if (_streamFlushTimer?.isActive == true) return;
    final isVisible = ref.read(aiChatRouteActivityProvider);
    // Gộp các delta SSE để bubble dài không phải layout lại theo từng token.
    // 100 ms vẫn cho cảm giác trả lời trực tiếp nhưng giảm đáng kể số frame
    // phải đo lại RichText trên thiết bị thật.
    _streamFlushTimer = Timer(
      Duration(milliseconds: isVisible ? 100 : 400),
      () {
        _streamFlushTimer = null;
        if (session != _chartSession || token.isCancelled) return;
        _setStreamingAssistant(
          assistantId: assistantId,
          content: responseBuffer.toString(),
          time: time,
          userId: userId,
          palace: palace,
        );
      },
    );
  }

  void _setStreamingAssistant({
    required String assistantId,
    required String content,
    required String time,
    required String userId,
    String? palace,
  }) {
    var messages = state.messages;
    if (state.streamingMessage == null) {
      messages = _markUserSent(messages, userId);
    }
    state = state.copyWith(
      phase: AiChatPhase.streaming,
      messages: messages,
      streamingMessage: AiChatMessage(
        id: assistantId,
        role: AiChatRole.assistant,
        content: content,
        time: time,
        status: AiChatMessageStatus.streaming,
        palace: palace,
      ),
    );
  }

  void _finishAssistant({
    required String assistantId,
    required String content,
    required String time,
    required String userId,
    String? palace,
  }) {
    final messages = [..._markUserSent(state.messages, userId)];
    messages.add(
      AiChatMessage(
        id: assistantId,
        role: AiChatRole.assistant,
        content: content,
        time: time,
        status: AiChatMessageStatus.sent,
        palace: palace,
      ),
    );
    state = state.copyWith(
      phase: AiChatPhase.ready,
      messages: List.unmodifiable(messages),
      clearStreamingMessage: true,
    );
  }

  /// Các lượt gần nhất đã gửi thành công (bỏ lời chào, tin lỗi/đang gửi).
  List<AiChatTurn> _recentTurns(List<AiChatMessage> source) {
    final sent = source.where(
      (item) =>
          item.id != 'welcome' &&
          item.status == AiChatMessageStatus.sent &&
          item.content.trim().isNotEmpty,
    );
    return sent
        .toList(growable: false)
        .reversed
        .take(historyTurns)
        .toList(growable: false)
        .reversed
        .map(
          (item) => AiChatTurn(
            isUser: item.role == AiChatRole.user,
            text: item.content.length > historyTurnChars
                ? item.content.substring(0, historyTurnChars)
                : item.content,
          ),
        )
        .toList(growable: false);
  }

  List<AiChatMessage> _markUserSent(List<AiChatMessage> source, String userId) {
    final index = source.indexWhere((item) => item.id == userId);
    if (index < 0 || source[index].status == AiChatMessageStatus.sent) {
      return source;
    }
    final messages = [...source];
    messages[index] = messages[index].copyWith(
      status: AiChatMessageStatus.sent,
    );
    return List.unmodifiable(messages);
  }

  void _applyUsage(AiChatUsageUpdate usage) {
    ref
        .read(authControllerProvider.notifier)
        .applyAiUsage(
          coinBalance: usage.coinBalance,
          dailyAiQuestionsLeft: usage.dailyAiQuestionsLeft,
          dailyQuestionsUsed: usage.dailyQuestionsUsed,
          aiDailyLimit: usage.aiDailyLimit,
          hasUnlimitedAi: usage.hasUnlimitedAi,
        );
    final balance = usage.coinBalance;
    if (balance != null && ref.exists(walletControllerProvider)) {
      ref.read(walletControllerProvider.notifier).applyBalance(balance);
    }
    if ((usage.coinsSpent ?? 0) > 0) {
      ref.invalidate(transactionHistoryControllerProvider);
    }
  }

  void _markFailed(
    String userId,
    String message, {
    AiChatFailureDetails? failure,
  }) {
    final messages = state.messages
        .map(
          (item) => item.id == userId
              ? item.copyWith(status: AiChatMessageStatus.failed)
              : item,
        )
        .toList(growable: false);
    state = state.copyWith(
      phase: AiChatPhase.ready,
      messages: List.unmodifiable(messages),
      errorMessage: message,
      failure: failure,
      clearStreamingMessage: true,
    );
  }

  static String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}

final aiChatControllerProvider =
    NotifierProvider<AiChatController, AiChatState>(AiChatController.new);
