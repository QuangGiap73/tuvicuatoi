/// Điểm độ mạnh mật khẩu 0–4: đủ 8 ký tự, chữ hoa, chữ số, ký tự đặc biệt.
int passwordStrengthScore(String value) {
  var score = 0;
  if (value.length >= 8) score++;
  if (RegExp('[A-Z]').hasMatch(value)) score++;
  if (RegExp('[0-9]').hasMatch(value)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
  return score;
}
