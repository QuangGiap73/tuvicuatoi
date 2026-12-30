/// Năm phần của trang Phong Thủy, đúng thứ tự và tên như bản web.
enum PtHubPart {
  lakinh('1. La Kinh', 'Hướng nhà', 'la-kinh'),
  cuuCung('2. Bản Đồ', '9 Góc', 'ban-do'),
  rooms('3. Phòng', 'Đo riêng', 'phong'),
  loanDau('4. Lỗi', 'Nhà Ở', 'loi'),
  advisor('5. Tư Vấn', 'Nhà Ở', 'tu-van');

  const PtHubPart(this.line1, this.line2, this.key);

  /// Hai dòng chữ trên thanh chuyển phần ("1. La Kinh" / "Hướng nhà").
  final String line1;
  final String line2;

  /// Giá trị trong đường dẫn: `/phong-thuy?part=phong`.
  final String key;

  /// Đọc nhãn thành một câu cho trình đọc màn hình.
  String get semanticLabel => '$line1, $line2';

  /// Công tắc Bắc trên / Nam trên chỉ có ở La Kinh và Bản Đồ 9 Góc.
  bool get hasOrientation => this == lakinh || this == cuuCung;

  /// Công tắc Phổ thông / Chuyên sâu có ở ba phần đầu.
  bool get hasViewMode => index <= rooms.index;

  /// Tiêu đề lớn của phần (đổi theo chế độ xem ở hai phần đầu, như web).
  String title(PtViewMode mode) => switch (this) {
    lakinh =>
      mode == PtViewMode.friendly ? 'La Bàn & Hướng Nhà' : 'La Kinh & Cửu Cung',
    cuuCung =>
      mode == PtViewMode.friendly ? 'Bản Đồ 9 Góc Nhà' : 'Bản Đồ 9 Cung & Mệnh',
    rooms => 'Đo Từng Phòng',
    loanDau => '12 Lỗi Không Gian',
    advisor => 'Tư Vấn Đời Thường',
  };

  static PtHubPart fromKey(String? key) {
    for (final p in values) {
      if (p.key == key) return p;
    }
    return lakinh;
  }
}

/// Cách nói của nội dung: đời thường hay thuật ngữ học thuật.
enum PtViewMode {
  friendly('Phổ thông'),
  researcher('Chuyên sâu');

  const PtViewMode(this.label);

  final String label;
}

/// Chiều đặt la bàn và lưới 9 góc: Bắc ở trên (kiến trúc) hoặc Nam ở trên
/// (cổ học, Lạc Thư).
enum PtOrientation {
  northTop('Bắc trên'),
  southTop('Nam trên');

  const PtOrientation(this.label);

  final String label;
}

/// Lựa chọn cách xem dùng chung cho các phần của trang.
class PtViewSettings {
  const PtViewSettings({
    this.mode = PtViewMode.friendly,
    this.orientation = PtOrientation.northTop,
  });

  final PtViewMode mode;
  final PtOrientation orientation;

  PtViewSettings copyWith({PtViewMode? mode, PtOrientation? orientation}) =>
      PtViewSettings(
        mode: mode ?? this.mode,
        orientation: orientation ?? this.orientation,
      );

  @override
  bool operator ==(Object other) =>
      other is PtViewSettings &&
      other.mode == mode &&
      other.orientation == orientation;

  @override
  int get hashCode => Object.hash(mode, orientation);
}
