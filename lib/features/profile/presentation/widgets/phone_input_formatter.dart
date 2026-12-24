import 'package:flutter/services.dart';

import '../../domain/birth_profile_form.dart';

/// Chỉ nhận chữ số (tối đa 11) và nhóm lại "0912 345 678" khi gõ. Con trỏ giữ
/// đúng vị trí theo số chữ số đứng trước nó.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static const maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    var digits = BirthProfileForm.digitsOnly(raw);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);

    final cursor = newValue.selection.baseOffset.clamp(0, raw.length);
    var digitsBeforeCursor = BirthProfileForm.digitsOnly(
      raw.substring(0, cursor),
    ).length;
    if (digitsBeforeCursor > digits.length) digitsBeforeCursor = digits.length;

    final text = groupPhone(digits);
    var offset = 0;
    var seen = 0;
    while (offset < text.length && seen < digitsBeforeCursor) {
      if (text[offset] != ' ') seen++;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
