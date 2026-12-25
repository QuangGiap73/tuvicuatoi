import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/wallet/domain/coin_transaction_view.dart';
import 'package:tuvicuatoi/features/wallet/domain/wallet_models.dart';

CoinTransaction _tx({
  String id = 'tx-1',
  int amount = 100,
  String description = '',
  String typeDisplay = '',
  String type = '',
  DateTime? at,
  String dateLabel = '',
  String time = '',
}) => CoinTransaction(
  id: id,
  amount: amount,
  description: description,
  typeDisplay: typeDisplay,
  type: type,
  createdAt: at,
  dateLabel: dateLabel,
  time: time,
);

void main() {
  test(
    'loại giao dịch: quen thuộc, không phân biệt hoa thường, lạ → other',
    () {
      expect(CoinTransactionKind.from('TOPUP'), CoinTransactionKind.topup);
      expect(CoinTransactionKind.from('ai_chat'), CoinTransactionKind.aiChat);
      expect(CoinTransactionKind.from('WELCOME_BONUS').gift, isTrue);
      expect(CoinTransactionKind.from('DAILY_CHECKIN').gift, isTrue);
      expect(CoinTransactionKind.from('READING').gift, isFalse);
      expect(CoinTransactionKind.from('LOẠI_MỚI'), CoinTransactionKind.other);
      expect(CoinTransactionKind.from('').icon, Icons.toll_outlined);
    },
  );

  test('tiêu đề: mô tả trước, rồi tên loại, cuối cùng là câu chung', () {
    expect(
      coinTransactionTitle(_tx(description: '  Mở khóa Cung Tài Bạch ')),
      'Mở khóa Cung Tài Bạch',
    );
    expect(coinTransactionTitle(_tx(typeDisplay: 'Nạp Xu')), 'Nạp Xu');
    expect(coinTransactionTitle(_tx()), 'Giao dịch Xu');
  });

  test('mã ngắn: 6 ký tự cuối in hoa, mã ngắn giữ nguyên, rỗng thì bỏ', () {
    expect(
      coinTransactionCode('5f1c2a9e-77b0-4d11-9c3e-0a1b2c3d4e5f'),
      '#3D4E5F',
    );
    expect(coinTransactionCode('ab12'), '#AB12');
    expect(coinTransactionCode('  '), '');
  });

  test(
    'giờ: định dạng dd/MM/yyyy · HH:mm; thiếu thì dùng nhãn của máy chủ',
    () {
      expect(
        coinTransactionTime(_tx(at: DateTime(2026, 12, 15, 18, 43))),
        '15/12/2026 · 18:43',
      );
      expect(
        coinTransactionTime(_tx(dateLabel: 'HÔM NAY', time: '14:53')),
        'HÔM NAY · 14:53',
      );
      expect(coinTransactionTime(_tx()), '');
    },
  );

  test('số Xu có dấu và dấu chấm hàng nghìn', () {
    expect(coinTransactionAmount(500), '+500 Xu');
    expect(coinTransactionAmount(-100), '-100 Xu');
    expect(coinTransactionAmount(12500), '+12.500 Xu');
    expect(coinTransactionAmount(-1250000), '-1.250.000 Xu');
    expect(coinTransactionAmount(0), '+0 Xu');
  });

  test('CoinTransactionRow.of gom đủ dữ liệu cho một dòng', () {
    final row = CoinTransactionRow.of(
      _tx(
        id: 'abcdef123456',
        amount: -250,
        description: 'Luận giải Quẻ #14',
        type: 'READING',
        at: DateTime(2026, 12, 10, 14, 20),
      ),
    );
    expect(row.title, 'Luận giải Quẻ #14');
    expect(row.code, '#123456');
    expect(row.time, '10/12/2026 · 14:20');
    expect(row.amountLabel, '-250 Xu');
    expect(row.kind, CoinTransactionKind.reading);
    expect(row.isIncome, isFalse);
  });

  test('CoinTransaction.fromJson đọc transactionType', () {
    final tx = CoinTransaction.fromJson({
      'id': 'x',
      'amount': 5,
      'transactionType': 'REFERRAL',
    });
    expect(tx.type, 'REFERRAL');
  });
}
