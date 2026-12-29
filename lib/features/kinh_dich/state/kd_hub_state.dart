/// Ba tab của trang Kinh Dịch.
enum KdHubTab {
  cast('Gieo Quẻ', 'gieo'),
  library('64 Quẻ', 'thu-vien'),
  journal('Sổ Quẻ', 'so');

  const KdHubTab(this.label, this.key);

  /// Nhãn trên thanh tab.
  final String label;

  /// Giá trị trong đường dẫn: `/kinh-dich?tab=so`.
  final String key;

  static KdHubTab fromKey(String? key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return cast;
  }
}
