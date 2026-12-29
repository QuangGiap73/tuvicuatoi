import 'saved_chart.dart';

/// Năm trụ cột của "Bản Mệnh". Hiện [tuvi], [palm] và [kinhDich] có dữ liệu trong app; các
/// trụ còn lại sẽ có khi mô-đun tương ứng ra mắt.
enum Pillar {
  tuvi('Tử Vi', 'Lập Lá Số'),
  palm('Tuệ Chỉ', 'Quét Tay'),
  kinhDich('Kinh Dịch', 'Gieo Quẻ'),
  phongThuy('Phong Thủy', 'Đo Nhà'),
  dream('Giấc Mơ', 'Ghi Giấc Mơ');

  const Pillar(this.label, this.invite);

  /// Tên trụ, dùng khi đã có dữ liệu.
  final String label;

  /// Lời mời hành động khi chưa có dữ liệu ("+ Gieo Quẻ").
  final String invite;

  bool get isAvailable => this == tuvi || this == palm || this == kinhDich;
}

/// Chip lọc của Kho Lưu Trữ.
enum ArchiveFilter {
  all('Tất cả', null),
  tuvi('Tử Vi', Pillar.tuvi),
  palm('Chỉ Tay', Pillar.palm),
  kinhDich('Sổ Quẻ', Pillar.kinhDich),
  phongThuy('Phong Thủy', Pillar.phongThuy),
  dream('Giấc Mơ', Pillar.dream);

  const ArchiveFilter(this.label, this.pillar);
  final String label;
  final Pillar? pillar;

  /// Bộ lọc này đã có dữ liệu thật để hiện chưa.
  bool get hasData => pillar == null || pillar!.isAvailable;

  /// Bộ lọc này có hiện lá số Tử Vi / lần quét Tuệ Chỉ không.
  bool get showsCharts => this == all || this == tuvi;
  bool get showsPalm => this == all || this == palm;

  /// Bộ lọc này có hiện các lá quẻ trong Sổ Quẻ không.
  bool get showsKd => this == all || this == kinhDich;
}

/// Số trụ đã có dữ liệu của người dùng (0..5).
int connectedPillars({
  required int savedCharts,
  int palmScans = 0,
  int kdReadings = 0,
}) =>
    (savedCharts > 0 ? 1 : 0) +
    (palmScans > 0 ? 1 : 0) +
    (kdReadings > 0 ? 1 : 0);

/// Lọc lá số theo từ khoá: tên, bản mệnh, cục, ngày sinh. Không phân biệt hoa
/// thường; từ khoá rỗng trả về nguyên danh sách.
List<SavedChart> searchCharts(List<SavedChart> charts, String query) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return charts;
  bool match(String? value) => value?.toLowerCase().contains(text) ?? false;
  return List.unmodifiable(
    charts.where(
      (c) =>
          match(c.displayName) ||
          match(c.menh) ||
          match(c.cuc) ||
          match(c.solarDate) ||
          match(c.lunarDate),
    ),
  );
}
