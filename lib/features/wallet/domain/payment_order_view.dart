import 'package:flutter/material.dart';

import 'wallet_models.dart';

/// Trạng thái đơn thanh toán dưới dạng dễ hiển thị.
enum PaymentOrderStage {
  success(
    label: 'Thành công',
    headline: 'THANH TOÁN THÀNH CÔNG',
    color: Color(0xFF15803D),
    icon: Icons.check_rounded,
  ),
  pending(
    label: 'Đang chờ',
    headline: 'ĐANG CHỜ THANH TOÁN',
    color: Color(0xFF9A6A0F),
    icon: Icons.schedule_rounded,
  ),
  expired(
    label: 'Hết hạn',
    headline: 'ĐƠN ĐÃ HẾT HẠN',
    color: Color(0xFF6B5B53),
    icon: Icons.timer_off_outlined,
  ),
  cancelled(
    label: 'Đã hủy',
    headline: 'ĐƠN ĐÃ HỦY',
    color: Color(0xFF6B5B53),
    icon: Icons.block_rounded,
  ),
  failed(
    label: 'Thất bại',
    headline: 'THANH TOÁN KHÔNG THÀNH CÔNG',
    color: Color(0xFF991B1B),
    icon: Icons.close_rounded,
  );

  const PaymentOrderStage({
    required this.label,
    required this.headline,
    required this.color,
    required this.icon,
  });

  final String label;
  final String headline;
  final Color color;
  final IconData icon;

  static PaymentOrderStage of(PaymentOrder order) {
    if (order.isSuccess) return success;
    if (order.isPending) return pending;
    return switch (order.normalizedStatus) {
      'EXPIRED' => expired,
      'CANCELLED' || 'CANCELED' => cancelled,
      _ => failed,
    };
  }

  /// Đơn đã thanh toán xong (không còn gì để chờ) nhưng không thành công:
  /// người dùng có thể cần nhắn CSKH.
  bool get isProblem => this == failed;
}

/// Dữ liệu một dòng trong danh sách đơn, chuẩn bị sẵn một lần.
@immutable
class PaymentOrderRow {
  const PaymentOrderRow({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.stage,
  });

  factory PaymentOrderRow.of(PaymentOrder order) {
    final details = [
      // Chỉ đơn thành công mới thật sự được cộng Xu.
      if (order.isSuccess && order.coinsGranted > 0)
        '+${formatInteger(order.coinsGranted)} Xu',
      formatOrderTime(order.createdAt),
    ].where((e) => e.isNotEmpty).join(' · ');
    return PaymentOrderRow(
      id: order.id,
      title: order.productName.trim().isEmpty
          ? 'Đơn thanh toán'
          : order.productName.trim(),
      subtitle: details,
      amount: formatMoney(order.amount),
      stage: PaymentOrderStage.of(order),
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final String amount;
  final PaymentOrderStage stage;
}

/// 1250000 → "1.250.000".
String formatInteger(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}

/// "99.000đ" (chữ đ có trong cả hai phông của app; ký hiệu ₫ thì Lora thiếu).
String formatMoney(double value) => '${formatInteger(value.round())}đ';

/// "15/12/2026 · 18:43"; không có giờ thì chuỗi rỗng.
String formatOrderTime(DateTime? value) {
  if (value == null) return '';
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} · '
      '${two(local.hour)}:${two(local.minute)}';
}

String productTypeLabel(String value) => switch (value.trim().toUpperCase()) {
  'COIN' => 'Gói Xu',
  'MEMBERSHIP' || 'VIP' || 'PREMIUM' => 'Gói hội viên',
  final other when other.isNotEmpty => value.trim(),
  _ => '—',
};

String paymentMethodLabel(String value) => switch (value.trim().toUpperCase()) {
  'PAYOS' || 'VIETQR' || 'QR' => 'Chuyển khoản VietQR',
  'GOOGLE_PLAY' => 'Google Play',
  'APPLE' || 'APP_STORE' || 'IOS' => 'App Store',
  final other when other.isNotEmpty => value.trim(),
  _ => '—',
};
