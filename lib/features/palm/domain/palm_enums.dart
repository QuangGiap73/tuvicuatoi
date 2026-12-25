/// Bàn tay được quét.
enum PalmHand {
  left('LEFT', 'Tay trái'),
  right('RIGHT', 'Tay phải');

  const PalmHand(this.apiValue, this.label);

  final String apiValue;
  final String label;

  PalmHand get opposite => this == left ? right : left;

  /// Máy chủ trả `RIGHT`, `RIGHT_HAND`, `right`... đều nhận được.
  static PalmHand? tryParse(Object? value) {
    final text = '$value'.toUpperCase();
    if (text.startsWith('LEFT')) return left;
    if (text.startsWith('RIGHT')) return right;
    return null;
  }
}

enum PalmGender {
  male('MALE', 'Nam'),
  female('FEMALE', 'Nữ');

  const PalmGender(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PalmGender? tryParse(Object? value) {
    final text = '$value'.toUpperCase();
    if (text.startsWith('MALE') || text == 'NAM') return male;
    if (text.startsWith('FEMALE') || text == 'NỮ' || text == 'NU') {
      return female;
    }
    return null;
  }
}

/// Nam Tả Nữ Hữu: nam xem tay trái là Tiên Thiên (bẩm sinh), tay phải là Hậu
/// Thiên (tu dưỡng); nữ ngược lại.
bool isInnateHand(PalmGender gender, PalmHand hand) =>
    gender == PalmGender.male ? hand == PalmHand.left : hand == PalmHand.right;

String handNatureLabel(PalmGender gender, PalmHand hand) =>
    isInnateHand(gender, hand) ? 'Tiên Thiên' : 'Hậu Thiên';

/// Bốn chủ đề luận giải, theo thứ tự hiển thị.
enum PalmThemeCode {
  personality('personality', 'Tính Cách'),
  career('career', 'Sự Nghiệp'),
  love('love', 'Tình Duyên'),
  futureHealth('future_health', 'Sức Khỏe');

  const PalmThemeCode(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PalmThemeCode? tryParse(String value) {
    for (final code in values) {
      if (code.apiValue == value) return code;
    }
    return null;
  }
}
