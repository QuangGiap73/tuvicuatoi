/// Đưa chữ về dạng chữ thường không dấu để tìm kiếm không phân biệt dấu:
/// "tu vi", "Tử Vi" và "TỬ VI" đều thành "tu vi"; "đ" thành "d".
String foldVietnamese(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    buffer.writeCharCode(_fold[rune] ?? rune);
  }
  return buffer.toString();
}

const _groups = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final Map<int, int> _fold = {
  for (final entry in _groups.entries)
    for (final rune in entry.value.runes) rune: entry.key.codeUnitAt(0),
};
