import 'package:flutter/material.dart';

/// Các đích mà menu "Ví & Tôi" có thể mở. Tách khỏi icon/nhãn để phần điều
/// hướng (presentation) quyết định mở màn nào hay báo "sắp ra mắt".
enum MeDestination {
  personalProfile,
  avatarFrame,
  transactions,
  paymentOrders,
  vouchers,
  security,
  appSettings,
  notifications,
  library,
  homeWidget,
  support,
  legal,
}

class MeMenuItem {
  const MeMenuItem(this.destination, this.icon, this.label, {this.tag});

  final MeDestination destination;
  final IconData icon;
  final String label;

  /// Nhãn nhỏ bên phải (vd. "Trực tuyến"); null = chỉ có mũi tên.
  final String? tag;
}

class MeMenuGroup {
  const MeMenuGroup(this.title, this.items, {this.dark = false});

  final String title;
  final List<MeMenuItem> items;

  /// Nhóm đặt trên thẻ gỗ gụ thay vì thẻ giấy sáng.
  final bool dark;
}

/// Ba nhóm menu theo TAB-04: sáng / tối / sáng.
const meMenuGroups = <MeMenuGroup>[
  MeMenuGroup('Tài Sản & Hồ Sơ Bản Mệnh', [
    MeMenuItem(
      MeDestination.personalProfile,
      Icons.person_outline_rounded,
      'Hồ Sơ Bản Mệnh',
    ),
    MeMenuItem(
      MeDestination.avatarFrame,
      Icons.workspace_premium_outlined,
      'Avatar & Khung Hoàng Gia',
    ),
    MeMenuItem(
      MeDestination.transactions,
      Icons.receipt_long_outlined,
      'Lịch Sử Giao Dịch Xu',
    ),
    MeMenuItem(
      MeDestination.paymentOrders,
      Icons.payments_outlined,
      'Đơn Thanh Toán',
    ),
    MeMenuItem(
      MeDestination.vouchers,
      Icons.confirmation_number_outlined,
      'Túi Gấm Ưu Đãi',
    ),
  ]),
  MeMenuGroup('Hệ Thống, Cổ Thư & Bảo Mật', dark: true, [
    MeMenuItem(
      MeDestination.security,
      Icons.shield_outlined,
      'Mật Khẩu & Bảo Mật',
    ),
    MeMenuItem(
      MeDestination.appSettings,
      Icons.language_rounded,
      'Cài Đặt Ứng Dụng',
    ),
    MeMenuItem(
      MeDestination.notifications,
      Icons.notifications_none_rounded,
      'Trung Tâm Thông Báo',
    ),
    MeMenuItem(
      MeDestination.library,
      Icons.menu_book_outlined,
      'Thư Viện Cổ Thư & Cẩm Nang',
    ),
    MeMenuItem(
      MeDestination.homeWidget,
      Icons.widgets_outlined,
      'Tiện Ích Màn Hình Chính',
    ),
  ]),
  MeMenuGroup('Hỗ Trợ & Pháp Lý', [
    MeMenuItem(
      MeDestination.support,
      Icons.chat_bubble_outline_rounded,
      'Hỗ Trợ CSKH & FAQ',
      tag: 'Trực tuyến',
    ),
    MeMenuItem(
      MeDestination.legal,
      Icons.gavel_rounded,
      'Pháp Lý & Quyền Riêng Tư',
    ),
  ]),
];
