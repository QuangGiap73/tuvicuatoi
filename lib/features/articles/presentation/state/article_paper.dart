/// Nền giấy của màn đọc bài (nút "Aa" ở SH-11).
enum ArticlePaper {
  giayDo('Giấy dó'),
  giayNga('Giấy ngà');

  const ArticlePaper(this.label);

  final String label;

  ArticlePaper get other =>
      this == ArticlePaper.giayDo ? ArticlePaper.giayNga : ArticlePaper.giayDo;
}
