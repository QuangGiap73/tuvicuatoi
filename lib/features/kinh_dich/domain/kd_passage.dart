import 'package:flutter/foundation.dart';

import 'kd_cast.dart';

/// Một đoạn kinh văn Chu Hy chỉ định đọc (quái từ hoặc hào từ của một quẻ).
@immutable
class KdPassage {
  const KdPassage({
    required this.title,
    required this.text,
    this.translation = '',
    this.xiaoxiang = '',
    this.meaning = '',
    this.isPrimary = false,
  });

  /// "Hào từ · Hào 3 · Hỏa Thiên Đại Hữu".
  final String title;

  /// Nguyên văn (Hán Việt).
  final String text;
  final String translation;

  /// Tượng truyện của hào (nếu là hào từ).
  final String xiaoxiang;

  /// Ý nghĩa ứng dụng.
  final String meaning;

  /// Phần đọc chính (còn lại là tham khảo thêm).
  final bool isPrimary;
}

/// Các đoạn kinh văn mà phép Chu Hy chỉ định cho lá quẻ, phần chính trước.
/// Chỉ dựa vào nội dung đã có trong lá quẻ; đoạn nào thiếu thì bỏ qua.
List<KdPassage> kdChuHyPassages(KdCast cast) => [
  for (final (target, primary) in [
    (cast.chuHy.primary, true),
    (cast.chuHy.secondary, false),
  ])
    if (target != null)
      ?_passageFor(cast, target.scope, target.hexagramId, target.line, primary),
];

KdPassage? _passageFor(
  KdCast cast,
  String scope,
  int hexagramId,
  int? line,
  bool primary,
) {
  final side = scope.split('_').first;
  final detail = switch (side) {
    'ben' => cast.content.ben,
    'bian' => cast.content.bian,
    'ho' => cast.content.ho,
    _ => null,
  };
  if (detail == null) return null;
  final name = detail.hexagram.hanVietName;
  final kind = scope.split('_').last;
  if (kind == 'guaci' && detail.guaci.isNotEmpty) {
    return KdPassage(
      title: 'Quái từ · $name',
      text: detail.guaci,
      translation: detail.guaciTranslation,
      isPrimary: primary,
    );
  }
  if (kind == 'yong') {
    final yong = detail.yong;
    if (yong == null) return null;
    return KdPassage(
      title: '${yong.label} · $name',
      text: yong.yaoci,
      translation: yong.translation,
      xiaoxiang: yong.xiaoxiang,
      meaning: yong.meaning,
      isPrimary: primary,
    );
  }
  if (kind == 'line' && line != null) {
    final yao = detail.line(line);
    if (yao == null) return null;
    return KdPassage(
      title: 'Hào từ · ${yao.label} · $name',
      text: yao.yaoci,
      translation: yao.translation,
      xiaoxiang: yao.xiaoxiang,
      meaning: yao.meaning,
      isPrimary: primary,
    );
  }
  return null;
}

/// Nhãn quan hệ hào động – hào biến của máy chủ (`HOA_TIEN_THAN`…).
String kdBianRelationLabel(String? code) => switch (code) {
  null || '' => '',
  'HOA_TIEN_THAN' => 'Hóa Tiến Thần',
  'HOA_THOAI_THAN' => 'Hóa Thoái Thần',
  'HOI_DAU_SINH' => 'Hồi đầu sinh',
  'HOI_DAU_KHAC' => 'Hồi đầu khắc',
  'HOA_MO' => 'Hóa Mộ',
  'HOA_TUYET' => 'Hóa Tuyệt',
  'PHUC_NGAM' => 'Phục Ngâm',
  'PHAN_NGAM' => 'Phản Ngâm',
  _ => _humanize(code),
};

/// "ABC_DEF" → "Abc Def" cho mã chưa biết, để người dùng vẫn đọc được.
String _humanize(String code) => code
    .split('_')
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
    .join(' ');
