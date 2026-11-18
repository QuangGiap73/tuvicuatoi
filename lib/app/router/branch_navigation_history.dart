import 'package:flutter/material.dart';

final appBranchNavigatorKeys = List<GlobalKey<NavigatorState>>.generate(
  5,
  (index) => GlobalKey<NavigatorState>(debugLabel: 'app-branch-$index'),
);

/// Lưu thứ tự người dùng đi qua các nhánh của thanh điều hướng chính.
///
/// Mỗi `StatefulShellBranch` vẫn tự giữ stack màn hình của nó. Lớp này chỉ
/// bổ sung phần còn thiếu của go_router: quay lại nhánh đã xem trước đó khi
/// người dùng đang đứng ở màn gốc của một tab.
class BranchNavigationHistory {
  BranchNavigationHistory({required int initialIndex})
    : _currentIndex = initialIndex;

  final List<int> _entries = <int>[];
  int _currentIndex;

  int get currentIndex => _currentIndex;
  bool get canGoBack => _entries.isNotEmpty;

  void visit(int index) {
    if (index == _currentIndex) return;
    _entries.add(_currentIndex);
    _currentIndex = index;
  }

  int? goBack() {
    if (_entries.isEmpty) return null;
    final previous = _entries.removeLast();
    _currentIndex = previous;
    return previous;
  }

  void reset(int index) {
    _entries.clear();
    _currentIndex = index;
  }
}
