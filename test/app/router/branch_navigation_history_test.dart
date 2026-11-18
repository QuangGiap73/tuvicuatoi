import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/app/router/branch_navigation_history.dart';

void main() {
  test('returns through main tabs in reverse visit order', () {
    final history = BranchNavigationHistory(initialIndex: 0);

    history.visit(3);
    history.visit(4);

    expect(history.goBack(), 3);
    expect(history.goBack(), 0);
    expect(history.goBack(), isNull);
  });

  test('does not add a duplicate when visiting the current tab', () {
    final history = BranchNavigationHistory(initialIndex: 1);

    history.visit(1);

    expect(history.canGoBack, isFalse);
  });

  test('a new visit after back creates a new chronological entry', () {
    final history = BranchNavigationHistory(initialIndex: 0);

    history.visit(1);
    history.visit(2);
    expect(history.goBack(), 1);

    history.visit(4);

    expect(history.goBack(), 1);
    expect(history.goBack(), 0);
  });
}
