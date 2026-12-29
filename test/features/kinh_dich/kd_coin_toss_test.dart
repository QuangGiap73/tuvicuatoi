import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_coin_toss.dart';

void main() {
  group('KdToss', () {
    test('tổng 3 đồng → hào 6/7/8/9, hào động chỉ 6 và 9', () {
      const y = KdCoin.yang, n = KdCoin.yin;
      expect(const KdToss([n, n, n]).value, 6);
      expect(const KdToss([y, n, n]).value, 7);
      expect(const KdToss([y, y, n]).value, 8);
      expect(const KdToss([y, y, y]).value, 9);
      expect(const KdToss([n, n, n]).isMoving, isTrue);
      expect(const KdToss([y, y, y]).isMoving, isTrue);
      expect(const KdToss([y, n, n]).isMoving, isFalse);
      expect(const KdToss([y, y, n]).isMoving, isFalse);
      expect(const KdToss([y, n, n]).isYang, isTrue);
      expect(const KdToss([y, y, n]).isYang, isFalse);
      expect(const KdToss([n, n, n]).isYang, isFalse);
      expect(const KdToss([y, y, y]).isYang, isTrue);
    });

    test('xác suất đúng cổ pháp: 6=1/8, 7=3/8, 8=3/8, 9=1/8', () {
      final random = Random(20261228);
      const n = 80000;
      final counts = <int, int>{6: 0, 7: 0, 8: 0, 9: 0};
      for (var i = 0; i < n; i++) {
        final v = KdToss.roll(random).value;
        counts[v] = counts[v]! + 1;
      }
      double share(int v) => counts[v]! / n;
      expect(share(6), closeTo(1 / 8, .01));
      expect(share(7), closeTo(3 / 8, .01));
      expect(share(8), closeTo(3 / 8, .01));
      expect(share(9), closeTo(1 / 8, .01));
    });

    test('mặt đồng xu có nhãn tiếng Việt và chữ Hán', () {
      expect(KdCoin.yang.label, 'Dương');
      expect(KdCoin.yang.hanzi, '陽');
      expect(KdCoin.yin.label, 'Âm');
      expect(KdCoin.yin.hanzi, '陰');
    });
  });

  test('giờ địa chi: Tý 23–1h, Ngọ 11–13h, Hợi 21–23h', () {
    String at(int h, [int m = 0]) => kdHourBranch(DateTime(2026, 3, 1, h, m));
    expect(at(23), 'Tý');
    expect(at(0, 59), 'Tý');
    expect(at(1), 'Sửu');
    expect(at(8, 59), 'Thìn');
    expect(at(9), 'Tỵ');
    expect(at(11), 'Ngọ');
    expect(at(12, 59), 'Ngọ');
    expect(at(13), 'Mùi');
    expect(at(21), 'Hợi');
    expect(at(22, 59), 'Hợi');
  });
}
