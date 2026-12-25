import 'package:flutter/material.dart';

import 'wallet_models.dart';

/// Nhóm giao dịch Xu theo `transactionType` của máy chủ, dùng để chọn biểu
/// tượng cho từng dòng. Loại lạ rơi vào [other] nên máy chủ thêm loại mới
/// cũng không làm hỏng màn hình.
enum CoinTransactionKind {
  topup(Icons.toll_rounded),
  reading(Icons.auto_awesome_rounded),
  aiChat(Icons.forum_outlined),
  saveChart(Icons.bookmark_added_outlined),
  pdf(Icons.picture_as_pdf_outlined),
  palm(Icons.back_hand_outlined),
  dream(Icons.bedtime_outlined),
  checkIn(Icons.event_available_outlined, gift: true),
  mission(Icons.task_alt_rounded, gift: true),
  referral(Icons.group_add_outlined, gift: true),
  welcome(Icons.card_giftcard_rounded, gift: true),
  adjust(Icons.tune_rounded, gift: true),
  other(Icons.toll_outlined);

  const CoinTransactionKind(this.icon, {this.gift = false});

  final IconData icon;

  /// Quà/thưởng (không phải nạp tiền, không phải chi tiêu): huy hiệu sáng.
  final bool gift;

  static CoinTransactionKind from(String type) => switch (type.toUpperCase()) {
    'TOPUP' => topup,
    'READING' => reading,
    'AI_CHAT' => aiChat,
    'SAVE_CHART' => saveChart,
    'PDF_BACKGROUND' => pdf,
    'PALM_READING' => palm,
    'DREAM_READING' => dream,
    'DAILY_CHECKIN' => checkIn,
    'MISSION_REWARD' => mission,
    'REFERRAL' => referral,
    'WELCOME_BONUS' => welcome,
    'ADMIN_ADJUST' => adjust,
    _ => other,
  };
}

/// Dữ liệu đã chuẩn bị sẵn cho một dòng giao dịch, tính MỘT lần khi dữ liệu về
/// (không tính trong `build`), để cuộn danh sách chỉ việc vẽ.
@immutable
class CoinTransactionRow {
  const CoinTransactionRow({
    required this.id,
    required this.title,
    required this.code,
    required this.time,
    required this.amountLabel,
    required this.kind,
    required this.isIncome,
  });

  factory CoinTransactionRow.of(CoinTransaction tx) => CoinTransactionRow(
    id: tx.id,
    title: coinTransactionTitle(tx),
    code: coinTransactionCode(tx.id),
    time: coinTransactionTime(tx),
    amountLabel: coinTransactionAmount(tx.amount),
    kind: CoinTransactionKind.from(tx.type),
    isIncome: tx.amount >= 0,
  );

  final String id;
  final String title;
  final String code;
  final String time;
  final String amountLabel;
  final CoinTransactionKind kind;
  final bool isIncome;
}

/// Mô tả của máy chủ; thiếu thì dùng tên loại giao dịch.
String coinTransactionTitle(CoinTransaction tx) {
  final description = tx.description.trim();
  if (description.isNotEmpty) return description;
  final type = tx.typeDisplay.trim();
  return type.isNotEmpty ? type : 'Giao dịch Xu';
}

/// Mã ngắn để đối chiếu: `#` + tối đa 6 ký tự cuối của mã giao dịch, in hoa.
String coinTransactionCode(String id) {
  final clean = id.trim();
  if (clean.isEmpty) return '';
  final tail = clean.length > 6 ? clean.substring(clean.length - 6) : clean;
  return '#${tail.toUpperCase()}';
}

/// "15/12/2026 · 18:43"; không có `createdAt` thì ghép nhãn ngày + giờ máy chủ.
String coinTransactionTime(CoinTransaction tx) {
  final at = tx.createdAt?.toLocal();
  if (at == null) {
    return [tx.dateLabel, tx.time].where((e) => e.isNotEmpty).join(' · ');
  }
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(at.day)}/${two(at.month)}/${at.year} · '
      '${two(at.hour)}:${two(at.minute)}';
}

/// "+500 Xu" / "-100 Xu", hàng nghìn ngăn bằng dấu chấm.
String coinTransactionAmount(int amount) {
  final digits = amount.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return '${amount < 0 ? '-' : '+'}$out Xu';
}
