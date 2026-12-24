import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/wallet_repository.dart';
import '../../domain/earn_check_in_view.dart';
import '../../domain/earn_models.dart';
import '../../domain/wallet_models.dart';
import '../wallet_controller.dart';

/// Các provider của màn Kiếm Xu Miễn Phí. Mỗi khối chỉ `select` đúng phần dữ
/// liệu của nó trong [walletControllerProvider], nên điểm danh một ngày không
/// dựng lại khối nhiệm vụ hay khối mời bạn và ngược lại.

enum EarnStage { guest, loading, failed, ready }

typedef EarnStatus = ({EarnStage stage, String? error});

final earnStatusProvider = Provider.autoDispose<EarnStatus>((ref) {
  final signedIn = ref.watch(authSessionUserIdProvider) != null;
  if (!signedIn) return (stage: EarnStage.guest, error: null);
  return ref.watch(
    walletControllerProvider.select((s) {
      if (s.info != null) return (stage: EarnStage.ready, error: null);
      if (s.error != null && !s.isLoading) {
        return (stage: EarnStage.failed, error: s.error);
      }
      return (stage: EarnStage.loading, error: null);
    }),
  );
});

final earnBalanceProvider = Provider.autoDispose<int?>(
  (ref) => ref.watch(walletControllerProvider.select((s) => s.info?.balance)),
);

final earnCheckInProvider = Provider.autoDispose<EarnCheckInView?>((ref) {
  final info = ref.watch(walletControllerProvider.select((s) => s.info));
  return info == null ? null : EarnCheckInView.of(info);
});

final earnCheckInBusyProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(
    walletControllerProvider.select((s) => s.activeActions.contains('checkin')),
  ),
);

/// Danh sách nhiệm vụ bọc để so sánh theo giá trị: máy chủ trả danh sách mới
/// sau mỗi lần tải lại, nhưng nội dung không đổi thì khối nhiệm vụ không dựng lại.
class EarnMissionList {
  const EarnMissionList(this.items);
  final List<CoinMission> items;

  @override
  bool operator ==(Object other) =>
      other is EarnMissionList && listEquals(other.items, items);

  @override
  int get hashCode => Object.hashAll(items);
}

final earnMissionsProvider = Provider.autoDispose<EarnMissionList>(
  (ref) => ref.watch(
    walletControllerProvider.select(
      (s) => EarnMissionList(s.info?.missions ?? const []),
    ),
  ),
);

/// Mã mời: ưu tiên mã máy chủ trả trong `earn-coins/info`, thiếu thì dùng mã
/// trong hồ sơ người dùng.
final earnReferralProvider = Provider.autoDispose<ReferralInfo>((ref) {
  final info = ref.watch(
    walletControllerProvider.select((s) => s.info?.referral),
  );
  final profileCode = ref.watch(
    authControllerProvider.select(
      (s) => s.asData?.value?.user.referralCode?.trim() ?? '',
    ),
  );
  final base = info ?? const ReferralInfo();
  if (base.hasCode || profileCode.isEmpty) return base;
  return ReferralInfo(
    code: profileCode,
    rewardPerInvite: base.rewardPerInvite,
    totalInvited: base.totalInvited,
    totalCoinsEarned: base.totalCoinsEarned,
    isActive: base.isActive,
  );
});

/// Hạn mức xem video hôm nay. Lỗi mạng chỉ làm thẻ video hiện chung chung,
/// không chặn cả màn.
final rewardedAdConfigProvider = FutureProvider.autoDispose<RewardedAdConfig?>((
  ref,
) async {
  if (ref.watch(authSessionUserIdProvider) == null) return null;
  try {
    return await ref.watch(walletRepositoryProvider).getAdConfig();
  } on WalletException {
    return null;
  }
});
