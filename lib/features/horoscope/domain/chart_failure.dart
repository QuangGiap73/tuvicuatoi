class ChartFailure {
  const ChartFailure({
    required this.message,
    this.code,
    this.statusCode,
    this.requiredCoins,
    this.coinBalance,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final int? requiredCoins;
  final int? coinBalance;

  bool get isInsufficientCoins {
    final normalizedCode = (code ?? '').trim().toUpperCase().replaceAll(
      '-',
      '_',
    );
    if (statusCode == 402 ||
        const {
          'INSUFFICIENT_COINS',
          'INSUFFICIENT_COIN_BALANCE',
          'NOT_ENOUGH_COINS',
          'COIN_BALANCE_INSUFFICIENT',
        }.contains(normalizedCode)) {
      return true;
    }
    final text = message.toLowerCase();
    final mentionsCoins = text.contains('xu') || text.contains('coin');
    final mentionsShortage =
        text.contains('không đủ') ||
        text.contains('hết') ||
        text.contains('insufficient') ||
        text.contains('not enough');
    return mentionsCoins && mentionsShortage;
  }

  factory ChartFailure.fromResponse(Object? data, {int? statusCode}) {
    final root = data is Map ? Map<String, dynamic>.from(data) : const {};
    final rawError = root['error'];
    final error = rawError is Map
        ? Map<String, dynamic>.from(rawError)
        : const <String, dynamic>{};
    Object? first(Iterable<String> keys) {
      for (final key in keys) {
        if (error[key] != null) return error[key];
        if (root[key] != null) return root[key];
      }
      return null;
    }

    int? integer(Iterable<String> keys) {
      final value = first(keys);
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '');
    }

    final rawMessage = first(const ['message', 'detail']);
    final message = rawMessage?.toString().trim();
    return ChartFailure(
      message: message?.isNotEmpty == true
          ? message!
          : rawError is String && rawError.trim().isNotEmpty
          ? rawError.trim()
          : 'Không thể lập lá số. Vui lòng thử lại.',
      code: first(const ['code', 'errorCode', 'error_code'])?.toString(),
      statusCode: statusCode,
      requiredCoins: integer(const [
        'requiredCoins',
        'required_coins',
        'coinCost',
        'coin_cost',
        'cost',
      ]),
      coinBalance: integer(const ['coinBalance', 'coin_balance', 'balance']),
    );
  }
}
