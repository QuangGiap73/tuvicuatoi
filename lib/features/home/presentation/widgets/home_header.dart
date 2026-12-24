import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_avatar.dart';
import '../../../profile/presentation/providers/avatar_frame_providers.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../domain/home_greeting.dart';
import '../controllers/home_providers.dart';
import '../controllers/home_today_controller.dart';
import '../home_actions.dart';

const _pillGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFFDF7), Color(0xFFF4E4BE)],
);
const _pillBorder = Color(0xFFC89B49);

/// Hàng đầu Trang chủ: avatar + lời chào (bấm mở menu bên), chip Xu, chuông.
/// Mỗi phần tự theo dõi đúng một nguồn dữ liệu nên đổi số Xu hay thông báo
/// không kéo cả header dựng lại.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Expanded(
        child: Semantics(
          button: true,
          label: 'Mở menu tài khoản',
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => HomeActions.openMenu(context, ref),
            child: const Row(
              children: [
                HomeAvatar(),
                SizedBox(width: 10),
                Expanded(child: HomeGreetingText()),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      const HomeCoinChip(),
      const SizedBox(width: 6),
      const HomeBellButton(),
    ],
  );
}

/// Avatar của người dùng ở Trang chủ (chữ cái đầu khi chưa có ảnh).
class HomeAvatar extends ConsumerWidget {
  const HomeAvatar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(homeAvatarUrlProvider);
    final greeting = ref.watch(homeGreetingProvider);
    return HeritageAvatar(
      frame: ref.watch(currentAvatarFrameProvider),
      url: url,
      initial: greeting.isGuest || greeting.name.isEmpty
          ? null
          : greeting.name.characters.first.toUpperCase(),
    );
  }
}

class HomeGreetingText extends ConsumerWidget {
  const HomeGreetingText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greeting = ref.watch(homeGreetingProvider);
    final lunar = ref.watch(homeLunarLabelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: 'Chào ${greeting.name}',
            style: HeritageText.serif(size: 13.5, height: 1.2),
            children: [
              if (lunar != null)
                TextSpan(
                  text: ' · $lunar',
                  style: HeritageText.sans(
                    size: 10.5,
                    weight: 600,
                    color: HeritageColors.bronze,
                  ),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          greeting.line2,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HeritageText.sans(
            size: 10.5,
            weight: 600,
            color: HeritageColors.crimson,
          ),
        ),
      ],
    );
  }
}

/// Chip số Xu (bấm vào ví) hoặc nút Đăng nhập khi là khách.
class HomeCoinChip extends ConsumerWidget {
  const HomeCoinChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(homeCoinBalanceProvider);
    final label = coins == null ? 'Đăng nhập' : formatCoins(coins);
    return Semantics(
      button: true,
      label: coins == null ? 'Đăng nhập' : 'Ví Xu: $label',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => coins == null
              ? HomeActions.login(context)
              : HomeActions.openWallet(context, ref),
          child: Ink(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              gradient: _pillGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _pillBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F7A5B1E),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (coins != null) ...[
                  const HeritageIcon(
                    HeritageIcons.coin,
                    color: HeritageColors.bronze,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
                if (coins != null) ...[
                  const SizedBox(width: 5),
                  Text(
                    '+',
                    style: HeritageText.sans(
                      size: 13,
                      weight: 700,
                      color: HeritageColors.bronze,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeBellButton extends ConsumerWidget {
  const HomeBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(homeHasUnreadProvider);
    return Semantics(
      button: true,
      label: hasUnread ? 'Thông báo, có tin chưa đọc' : 'Thông báo',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => HomeActions.comingSoon(context, 'Trung tâm thông báo'),
          child: Ink(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: _pillGradient,
              shape: BoxShape.circle,
              border: Border.all(color: _pillBorder),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const HeritageIcon(
                  HeritageIcons.bell,
                  color: HeritageColors.crimson,
                  size: 14,
                ),
                if (hasUnread)
                  Positioned(
                    top: 7,
                    right: 8,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB91C1C),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: .8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
