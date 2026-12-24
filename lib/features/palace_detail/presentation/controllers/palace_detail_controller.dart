import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/palace_detail_repository.dart';
import '../../domain/palace_detail_models.dart';
import '../state/palace_detail_state.dart';

/// Nạp luận giải chính tinh cho bảng "Soi cung". Chỉ một yêu cầu mạng cho mỗi
/// cung (có nhớ tạm), và huỷ yêu cầu cũ khi người dùng đổi sang cung khác.
class PalaceDetailController extends Notifier<PalaceDetailState> {
  CancelToken? _loadToken;
  int _session = 0;
  final _cache = <String, List<PalaceRule>>{};

  @override
  PalaceDetailState build() {
    ref.onDispose(() => _loadToken?.cancel());
    return const PalaceDetailState();
  }

  void open(PalaceDetailContext context) {
    _loadToken?.cancel('Đổi cung đang xem');
    final cached = _cache[_key(context)];
    state = PalaceDetailState(
      context: context,
      rules: cached ?? const [],
      isLoading: cached == null,
    );
    if (cached == null) _load(context, ++_session);
  }

  Future<void> retry() async {
    final context = state.context;
    if (context == null) return;
    state = PalaceDetailState(context: context, isLoading: true);
    await _load(context, ++_session);
  }

  Future<void> _load(PalaceDetailContext context, int session) async {
    final token = CancelToken();
    _loadToken = token;
    try {
      final rules = await ref
          .read(palaceDetailRepositoryProvider)
          .getPalaceRules(
            palaceName: context.palace.name,
            stars: [
              for (final star in context.palace.mainStars)
                if (star.name.trim().isNotEmpty) star.name,
            ],
            cancelToken: token,
          );
      if (token.isCancelled || session != _session) return;
      _cache[_key(context)] = rules;
      if (_cache.length > 12) _cache.remove(_cache.keys.first);
      state = PalaceDetailState(context: context, rules: rules);
    } on DioException catch (error) {
      if (CancelToken.isCancel(error) || session != _session) return;
      _fail(context, error.message ?? 'Không thể tải luận giải cung.');
    } on PalaceDetailException catch (error) {
      if (session != _session) return;
      _fail(context, error.message);
    } catch (_) {
      if (session != _session) return;
      _fail(context, 'Không thể đọc dữ liệu luận giải cung từ máy chủ.');
    } finally {
      if (identical(_loadToken, token)) _loadToken = null;
    }
  }

  void _fail(PalaceDetailContext context, String message) {
    state = PalaceDetailState(context: context, errorMessage: message);
  }

  static String _key(PalaceDetailContext context) =>
      '${context.chart.id}:${context.palace.id}';
}

final palaceDetailControllerProvider =
    NotifierProvider<PalaceDetailController, PalaceDetailState>(
      PalaceDetailController.new,
    );
