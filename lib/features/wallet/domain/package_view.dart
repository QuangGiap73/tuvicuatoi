import '../../../core/assets/heritage_art.dart';
import 'google_play_products.dart';
import 'payment_order_view.dart';
import 'wallet_models.dart';

/// Thẻ gói Xu đã tính sẵn nhãn để widget chỉ việc hiển thị.
class CoinPackageView {
  const CoinPackageView({
    required this.id,
    required this.name,
    required this.coinsLabel,
    required this.priceLabel,
    required this.tag,
    required this.bonusLabel,
    required this.art,
    required this.productId,
  });

  final String id;
  final String name;

  /// "2.500 Xu".
  final String coinsLabel;

  /// Giá do máy chủ cung cấp ("29.000đ"); trên điện thoại dùng giá cửa hàng.
  final String priceLabel;

  /// Nhãn nhỏ cạnh giá ("Phổ biến"); rỗng nếu máy chủ không gửi.
  final String tag;

  /// "+150 Xu"; `null` nếu gói không tặng thêm.
  final String? bonusLabel;

  /// Tranh minh hoạ theo thứ hạng gói.
  final String art;

  /// Mã sản phẩm trên cửa hàng ứng dụng; `null` nếu chưa có.
  final String? productId;

  /// Xếp gói từ nhỏ đến lớn, rồi gán tranh theo thứ hạng (gói thứ năm trở đi
  /// dùng tranh lớn nhất).
  static List<CoinPackageView> of(List<CoinPackage> packages) {
    final sorted = [...packages]
      ..sort((a, b) {
        final byCoins = a.totalCoins.compareTo(b.totalCoins);
        return byCoins != 0 ? byCoins : a.price.compareTo(b.price);
      });
    const arts = HeritageArt.coinPacks;
    return [
      for (var i = 0; i < sorted.length; i++)
        CoinPackageView(
          id: sorted[i].id,
          name: sorted[i].name,
          coinsLabel: '${formatInteger(sorted[i].totalCoins)} Xu',
          priceLabel: formatMoney(sorted[i].price),
          tag: sorted[i].badgeLabel.trim(),
          bonusLabel: sorted[i].bonusCoins > 0
              ? '+${formatInteger(sorted[i].bonusCoins)} Xu'
              : null,
          art: arts[i < arts.length ? i : arts.length - 1],
          productId: GooglePlayProducts.coinIdForAmount(sorted[i].totalCoins),
        ),
    ];
  }
}

/// Gói hội viên có phí, đã tính sẵn mô tả quyền lợi.
class MembershipView {
  const MembershipView({
    required this.code,
    required this.name,
    required this.tagline,
    required this.priceLabel,
    required this.periodLabel,
    required this.badge,
    required this.benefits,
    required this.productId,
  });

  final String code;
  final String name;
  final String tagline;

  /// "599.000đ" (giá máy chủ).
  final String priceLabel;

  /// "năm", "tháng"...; rỗng nếu máy chủ không gửi.
  final String periodLabel;

  /// Nhãn nổi bật phía trên ("PHỔ BIẾN NHẤT · TIẾT KIỆM 50%"); rỗng nếu không có.
  final String badge;
  final List<String> benefits;
  final String? productId;

  /// Quyền lợi theo đúng dữ liệu máy chủ; không thêm điều máy chủ không nói.
  static List<String> benefitsOf(MembershipPackage package) => [
    if (package.maxSavedCharts > 0)
      'Lưu tối đa ${package.maxSavedCharts} lá số',
    if (package.aiDailyLimit > 0) '${package.aiDailyLimit} câu hỏi AI mỗi ngày',
    if (package.coinsGranted > 0)
      'Tặng ${formatInteger(package.coinsGranted)} Xu',
    if (package.hasAiChatHistory) 'Lưu lịch sử AI Chat',
    if (package.hasPriorityServer) 'Ưu tiên máy chủ cao cấp',
    if (package.hasPdfExport) 'Xuất bản in và PDF tiêu chuẩn',
  ];

  /// Phần trăm tiết kiệm so với giá gốc; 0 nếu không có giá gốc cao hơn.
  static int savingPercent(MembershipPackage package) {
    if (package.originalPrice <= package.price || package.originalPrice <= 0) {
      return 0;
    }
    return ((1 - package.price / package.originalPrice) * 100).round();
  }

  static bool isFeatured(MembershipPackage package) {
    final identity = '${package.code} ${package.name}'.toLowerCase();
    return package.isRecommended || identity.contains('premium');
  }

  static MembershipView from(MembershipPackage package) {
    final saving = savingPercent(package);
    final badge = package.badgeLabel.trim().isNotEmpty
        ? package.badgeLabel.trim()
        : isFeatured(package)
        ? 'PHỔ BIẾN NHẤT'
        : '';
    return MembershipView(
      code: package.code,
      name: package.name,
      tagline: package.tagline.trim(),
      priceLabel: formatMoney(package.price),
      periodLabel: package.periodLabel.trim(),
      badge: saving > 0 && !badge.toLowerCase().contains('tiết kiệm')
          ? (badge.isEmpty
                ? 'TIẾT KIỆM $saving%'
                : '$badge · TIẾT KIỆM $saving%')
          : badge,
      benefits: benefitsOf(package),
      productId: GooglePlayProducts.membershipIdForCode(package.code),
    );
  }
}

/// Danh sách hội viên hiển thị: gói miễn phí bị ẩn (không có gì để mua);
/// gói nổi bật nằm đầu và là thẻ lớn, các gói còn lại là thẻ nhỏ theo giá
/// giảm dần.
class MembershipCatalog {
  const MembershipCatalog({this.featured, this.others = const []});

  final MembershipView? featured;
  final List<MembershipView> others;

  bool get isEmpty => featured == null;

  factory MembershipCatalog.of(List<MembershipPackage> packages) {
    final paid = packages.where((p) => !p.isFree).toList()
      ..sort((a, b) => b.price.compareTo(a.price));
    if (paid.isEmpty) return const MembershipCatalog();
    final featured = paid.firstWhere(
      MembershipView.isFeatured,
      orElse: () => paid.first,
    );
    return MembershipCatalog(
      featured: MembershipView.from(featured),
      others: [
        for (final package in paid)
          if (!identical(package, featured)) MembershipView.from(package),
      ],
    );
  }
}

/// Trạng thái nút mua của một sản phẩm cửa hàng.
class PackagePurchase {
  const PackagePurchase({
    this.storePrice,
    this.busy = false,
    this.available = false,
  });

  /// Giá cửa hàng (đúng tiền tệ/thuế từng nước); `null` nếu chưa có.
  final String? storePrice;
  final bool busy;
  final bool available;

  @override
  bool operator ==(Object other) =>
      other is PackagePurchase &&
      other.storePrice == storePrice &&
      other.busy == busy &&
      other.available == available;

  @override
  int get hashCode => Object.hash(storePrice, busy, available);

  /// Nhãn nút: "" khi mua được (dùng nhãn riêng của thẻ).
  String? get blockedLabel {
    if (busy) return 'Đang xử lý…';
    if (!available) return 'Chưa khả dụng';
    return null;
  }
}
