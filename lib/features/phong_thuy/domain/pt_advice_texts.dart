/// Gợi ý hỏi nhanh ở phần Tư vấn (chip ngắn → câu đầy đủ điền vào ô hỏi).
const ptQuickPrompts = <({String short, String full})>[
  (
    short: 'Phòng khách sáng thoáng',
    full:
        'Muốn bố trí phòng khách sáng thoáng, dễ đón khí lành và sum họp gia đình.',
  ),
  (
    short: 'Kê giường ngủ sâu giấc',
    full: 'Muốn chỉnh vị trí giường ngủ cho yên tĩnh, ngủ sâu và giảm mệt mỏi.',
  ),
  (
    short: 'Góc làm việc tập trung',
    full:
        'Muốn tối ưu bàn làm việc và góc học tập giúp tập trung, công việc thuận lợi.',
  ),
  (
    short: 'Gian bếp gọn sạch, ấm cúng',
    full:
        'Muốn sắp xếp lại gian bếp gọn gàng, sạch thoáng và hài hòa sinh hoạt.',
  ),
  (
    short: 'Nhà mới dọn vào năm nay',
    full:
        'Nhà mới dọn vào, muốn biết góc nào trong nhà nên tận dụng nhất năm nay.',
  ),
  (
    short: 'Xử lý góc bí gió, thiếu sáng',
    full:
        'Nhà có góc hơi bí gió và thiếu sáng tự nhiên, muốn cải thiện nhẹ mà không cần đập sửa.',
  ),
];

/// Tiêu đề 4 phần của bài tư vấn khi máy chủ không kèm tiêu đề.
const ptAdviceSectionTitles = <String>[
  'Đánh giá tổng thể độ hài hòa của ngôi nhà hiện tại',
  'Các góc "vàng" trong nhà nên tận dụng năm nay',
  'Các điểm đang chưa thuận và cách sắp xếp lại đồ đạc, ánh sáng',
  'Gợi ý riêng cho chỗ ngủ và góc làm việc của gia chủ',
];
