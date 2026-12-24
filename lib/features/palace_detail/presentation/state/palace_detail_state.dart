import '../../domain/palace_detail_models.dart';

/// Trạng thái bảng "Soi cung": cung đang xem và các luật luận giải tải từ
/// máy chủ cho chính tinh của cung đó.
class PalaceDetailState {
  const PalaceDetailState({
    this.context,
    this.rules = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final PalaceDetailContext? context;
  final List<PalaceRule> rules;
  final bool isLoading;
  final String? errorMessage;
}
