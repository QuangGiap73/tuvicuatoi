/// Kết quả máy chủ trả khi kiểm tra một mã ưu đãi.
class VoucherQuote {
  const VoucherQuote({
    required this.code,
    required this.discountCoins,
    required this.finalCost,
    this.message = '',
  });

  final String code;
  final int discountCoins;
  final int finalCost;
  final String message;

  factory VoucherQuote.fromJson(Map<String, dynamic> json) => VoucherQuote(
    code: _text(json['code']),
    discountCoins: _int(json['discountCoins']),
    finalCost: _int(json['finalCost']),
    message: _text(json['message']),
  );

  @override
  bool operator ==(Object other) =>
      other is VoucherQuote &&
      other.code == code &&
      other.discountCoins == discountCoins &&
      other.finalCost == finalCost &&
      other.message == message;

  @override
  int get hashCode => Object.hash(code, discountCoins, finalCost, message);
}

String _text(Object? value) => value?.toString().trim() ?? '';

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
