/// Một gợi ý câu hỏi nhanh. [palace] là cung đi kèm làm `focusPalace` khi gửi.
class AiChatSuggestion {
  const AiChatSuggestion({
    required this.label,
    required this.question,
    this.palace,
  });

  final String label;
  final String question;
  final String? palace;
}

const aiChatSuggestions = <AiChatSuggestion>[
  AiChatSuggestion(
    label: 'Công danh',
    question: 'Công danh, sự nghiệp của tôi năm nay thế nào?',
    palace: 'Quan Lộc',
  ),
  AiChatSuggestion(
    label: 'Tài lộc',
    question: 'Tình hình tài lộc của tôi ra sao, cần lưu ý điều gì?',
    palace: 'Tài Bạch',
  ),
  AiChatSuggestion(
    label: 'Tình duyên',
    question: 'Đường tình duyên, hôn nhân của tôi như thế nào?',
    palace: 'Phu Thê',
  ),
  AiChatSuggestion(
    label: 'Sức khỏe',
    question: 'Về sức khỏe tôi cần lưu ý điều gì?',
    palace: 'Tật Ách',
  ),
  AiChatSuggestion(
    label: 'Gia đạo',
    question: 'Gia đạo, nhà cửa của tôi có điều gì cần chú ý?',
    palace: 'Điền Trạch',
  ),
  AiChatSuggestion(
    label: 'Bản mệnh',
    question: 'Hãy luận giải tổng quan về bản mệnh của tôi.',
    palace: 'Mệnh',
  ),
];
