import '../domain/interpretation_models.dart';

/// Cache ngắn hạn theo lá số. Lớp này chỉ lưu snapshot đã xác nhận và không
/// quyết định quyền đọc; controller vẫn là nơi điều phối đồng bộ với backend.
class InterpretationSessionCache {
  InterpretationSessionCache({this.maxCharts = 5});

  final int maxCharts;
  final Map<String, Map<InterpretationMode, InterpretationData>> _contents = {};
  final Map<String, Map<InterpretationMode, Set<ReadingSectionKey>>>
  _permissions = {};
  final Map<String, Map<String, UnlockStatus>> _unlockStatuses = {};
  final List<String> _recency = [];

  Map<InterpretationMode, InterpretationData> contentFor(String chartId) {
    _touch(chartId);
    return Map.unmodifiable(_contents[chartId] ?? const {});
  }

  Set<ReadingSectionKey> permissionsFor(String chartId) {
    _touch(chartId);
    return Set.unmodifiable(
      (_permissions[chartId]?.values ?? const <Set<ReadingSectionKey>>[])
          .expand((keys) => keys),
    );
  }

  Map<String, UnlockStatus> statusesFor(String chartId) {
    _touch(chartId);
    return Map.unmodifiable(_unlockStatuses[chartId] ?? const {});
  }

  void putContent(
    String chartId,
    InterpretationMode mode,
    InterpretationData content,
  ) {
    _touch(chartId);
    _contents.putIfAbsent(chartId, () => {})[mode] = content;
  }

  void putPermissions(String chartId, Set<ReadingSectionKey> permissions) {
    _touch(chartId);
    _permissions[chartId] = Map.unmodifiable({
      for (final mode in InterpretationMode.values)
        mode: Set.unmodifiable(permissions.where((key) => key.mode == mode)),
    });
  }

  void putStatuses(String chartId, Map<String, UnlockStatus> statuses) {
    _touch(chartId);
    _unlockStatuses[chartId] = {...statuses};
  }

  void setStatus(String chartId, String sectionKey, UnlockStatus status) {
    _touch(chartId);
    _unlockStatuses.putIfAbsent(chartId, () => {})[sectionKey] = status;
  }

  void retainOnlyMode(String chartId, InterpretationMode retainedMode) {
    final cached = _contents[chartId];
    cached?.removeWhere((mode, _) => mode != retainedMode);
  }

  void _touch(String chartId) {
    final normalized = chartId.trim();
    if (normalized.isEmpty) return;
    _recency
      ..remove(normalized)
      ..add(normalized);
    while (_recency.length > maxCharts) {
      final evicted = _recency.removeAt(0);
      _contents.remove(evicted);
      _permissions.remove(evicted);
      _unlockStatuses.remove(evicted);
    }
  }
}
