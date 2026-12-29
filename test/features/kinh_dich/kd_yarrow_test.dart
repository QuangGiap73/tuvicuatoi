import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_yarrow.dart';

/// Mọi cách chia bó có thể có của cách bốc trong `KdYarrowDraw.draw`.
Iterable<int> _splits(int stalks) =>
    List.generate(((stalks - 1) ~/ 4) * 4, (i) => i + 1);

void main() {
  group('một lần biến', () {
    test('49 cọng: lần đầu luôn lấy ra 5 hoặc 9', () {
      for (final left in _splits(49)) {
        final c = KdYarrowChange.split(49, left);
        expect({5, 9}, contains(c.removed), reason: 'trái $left');
        expect(c.after, 49 - c.removed);
      }
    });

    test('hai lần sau (bội số của 4): luôn lấy ra 4 hoặc 8', () {
      for (final n in [44, 40, 36]) {
        for (final left in _splits(n)) {
          final c = KdYarrowChange.split(n, left);
          expect({4, 8}, contains(c.removed), reason: '$n trái $left');
        }
      }
    });

    test('số dư dư 0 tính là 4; treo 1 cọng từ đống phải', () {
      // 49 = trái 4 + phải 45; phải treo 1 còn 44 → dư 0 → 4.
      final c = KdYarrowChange.split(49, 4);
      expect(c.leftRemainder, 4);
      expect(c.rightRemainder, 4);
      expect(c.removed, 9);
      expect(c.after, 40);
    });
  });

  group('một hào (ba lần biến)', () {
    test('ví dụ dựng tay: 5 + 4 + 4 còn 36 cọng → 9 (lão dương)', () {
      // Lần 1: trái 1 (dư 1), phải 48 treo 1 còn 47 → dư 3: bỏ 5, còn 44.
      final a = KdYarrowChange.split(49, 1);
      expect(a.after, 44);
      // Lần 2: trái 1 (dư 1), phải 43 treo 1 còn 42 → dư 2: bỏ 4, còn 40.
      final b = KdYarrowChange.split(44, 1);
      expect(b.after, 40);
      // Lần 3: trái 1, phải 39 treo 1 còn 38 → dư 2: bỏ 4, còn 36.
      final c = KdYarrowChange.split(40, 1);
      expect(c.after, 36);
      expect(KdYarrowDraw([a, b, c]).value, 9);
      expect(KdYarrowDraw([a, b, c]).isMoving, isTrue);
      expect(KdYarrowDraw([a, b, c]).isYang, isTrue);
    });

    test(
      'xác suất đúng cổ pháp (liệt kê hết mọi cách chia, không lấy mẫu)',
      () {
        final counts = <int, double>{6: 0, 7: 0, 8: 0, 9: 0};
        var stalks = 49;
        // Phân bố số cọng còn lại sau mỗi lần biến.
        var dist = <int, double>{stalks: 1};
        for (var i = 0; i < 3; i++) {
          final next = <int, double>{};
          dist.forEach((n, p) {
            final splits = _splits(n).toList();
            for (final left in splits) {
              final after = KdYarrowChange.split(n, left).after;
              next.update(
                after,
                (v) => v + p / splits.length,
                ifAbsent: () => p / splits.length,
              );
            }
          });
          dist = next;
          stalks = 0;
        }
        dist.forEach((remaining, p) => counts[remaining ~/ 4] = p);
        expect(counts[6], closeTo(1 / 16, 1e-12));
        expect(counts[7], closeTo(5 / 16, 1e-12));
        expect(counts[8], closeTo(7 / 16, 1e-12));
        expect(counts[9], closeTo(3 / 16, 1e-12));
      },
    );

    test('rút ngẫu nhiên 40.000 lần: tần suất sát xác suất, hào luôn 6..9', () {
      final random = Random(2026);
      final seen = <int, int>{6: 0, 7: 0, 8: 0, 9: 0};
      const trials = 40000;
      for (var i = 0; i < trials; i++) {
        final d = KdYarrowDraw.draw(random);
        expect(d.changes, hasLength(3));
        expect(d.value, inInclusiveRange(6, 9));
        seen.update(d.value, (v) => v + 1);
      }
      double share(int v) => seen[v]! / trials;
      expect(share(6), closeTo(1 / 16, .01));
      expect(share(7), closeTo(5 / 16, .012));
      expect(share(8), closeTo(7 / 16, .012));
      expect(share(9), closeTo(3 / 16, .01));
    });
  });
}
