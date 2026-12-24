/// Bốn ngôn ngữ của hệ sinh thái. Hiện app mới có tiếng Việt; ba ngôn ngữ còn
/// lại hiện trong danh sách nhưng chưa chọn được.
enum AppLanguage {
  vi('Tiếng Việt', 'Bản chuẩn', supported: true),
  en('English', 'International'),
  ja('日本語', '紫微斗数'),
  ko('한국어', '자미두수');

  const AppLanguage(this.label, this.subtitle, {this.supported = false});

  final String label;
  final String subtitle;
  final bool supported;
}
