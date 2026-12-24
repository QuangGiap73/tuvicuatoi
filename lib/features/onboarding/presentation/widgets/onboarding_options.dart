import 'package:flutter/material.dart';

enum OnboardingLanguage {
  vi('VI · Việt'),
  en('EN'),
  ja('JA'),
  ko('KO');

  const OnboardingLanguage(this.label);
  final String label;
}

/// Năm trụ cột của hệ sinh thái.
enum OnboardingPillar {
  tuVi(
    'Tử Vi Đẩu Số',
    'Thiên Bàn 12 cung, Cân Lượng & 35 mục luận giải',
    Icons.auto_awesome_outlined,
  ),
  tueChi(
    'Tuệ Chỉ — Xem Chỉ Tay AI',
    'Camera AR soi bàn tay & 16 hồi Audio chuyên sâu',
    Icons.back_hand_outlined,
  ),
  kinhDich(
    'Kinh Dịch 64 Quẻ',
    'Lắc 3 đồng xu cổ, Mai Hoa Dịch Số & Lục Hào',
    Icons.contrast_rounded,
  ),
  phongThuy(
    'Phong Thủy La Kinh 360°',
    'Đo hướng nhà 7 phòng, Cửu Cung & Loan Đầu',
    Icons.explore_outlined,
  ),
  giacMo(
    'Giải Mã Giấc Mơ',
    'Thu âm buổi sớm 5 phút vàng, 3 góc nhìn & HVdC',
    Icons.nightlight_outlined,
  );

  const OnboardingPillar(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

enum OnboardingReminder {
  fortune(
    'Vận Khí & Giờ Hoàng Đạo',
    '07:00 mỗi sáng · Điểm vận, hướng xuất hành',
    Icons.wb_sunny_outlined,
    light: true,
  ),
  dream(
    'Nhắc Ghi Giấc Mơ 5 Phút Vàng',
    '06:45 sáng · Chạm micro kể ngay khi vừa tỉnh',
    Icons.mic_none_rounded,
  ),
  checkIn(
    'Nhắc Điểm Danh Giữ Chuỗi Xu',
    '20:00 mỗi tối · Hoàn thành chuỗi 7 ngày nhận thưởng',
    Icons.event_available_outlined,
  );

  const OnboardingReminder(
    this.title,
    this.subtitle,
    this.icon, {
    this.light = false,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final bool light;
}
