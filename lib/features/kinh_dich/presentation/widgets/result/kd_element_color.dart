import 'package:flutter/material.dart';

/// Màu chữ theo ngũ hành, để lướt bảng Nạp Giáp nhanh hơn. Đều đủ tối để đọc
/// trên nền giấy dó.
Color kdElementColor(String element) => switch (element) {
  'Kim' => const Color(0xFF8A6A1C),
  'Mộc' => const Color(0xFF2F6B4F),
  'Thủy' => const Color(0xFF2F5F8F),
  'Hỏa' => const Color(0xFFB23A1E),
  'Thổ' => const Color(0xFF7A5230),
  _ => const Color(0xFF6B5B53),
};
