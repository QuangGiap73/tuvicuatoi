import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/mystic_assets.dart';
import '../../../core/widgets/mystic_scaffold.dart';
import '../data/customer_support_launcher.dart';
import '../domain/customer_support_config.dart';

class CustomerSupportPage extends ConsumerWidget {
  const CustomerSupportPage({super.key});

  static const _gold = Color(0xFFE2B957);
  static const _muted = Color(0xFFB8B1A1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    return MysticScaffold(
      extendBodyBehindAppBar: true,
      background: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            MysticAssets.profilePageBackground,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: (media.size.width * media.devicePixelRatio)
                .round()
                .clamp(1, 900),
            filterQuality: FilterQuality.medium,
          ),
          const ColoredBox(color: Color(0xB8030C18)),
        ],
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _gold),
        ),
        title: const Text(
          'Trợ giúp & Hỗ trợ',
          style: TextStyle(
            color: Color(0xFFFFD978),
            fontFamily: 'serif',
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
        children: [
          const _SupportIntro(),
          const SizedBox(height: 15),
          _SupportSection(
            title: 'Hỗ trợ khách hàng',
            icon: Icons.support_agent_rounded,
            children: [
              _SupportTile(
                icon: Icons.phone_in_talk_rounded,
                title: 'Gọi hotline',
                subtitle: CustomerSupportConfig.hotline,
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.phoneUri),
              ),
              _SupportTile(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Liên hệ qua Zalo',
                subtitle: CustomerSupportConfig.hotline,
                onTap: () => _open(context, ref, CustomerSupportConfig.zaloUri),
              ),
              _SupportTile(
                icon: Icons.mail_outline_rounded,
                title: 'Gửi email hỗ trợ',
                subtitle: CustomerSupportConfig.email,
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.emailUri),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 15),
          _SupportSection(
            title: 'Chính sách & Điều khoản',
            icon: Icons.policy_outlined,
            children: [
              _SupportTile(
                icon: Icons.description_outlined,
                title: 'Điều khoản sử dụng',
                subtitle: 'Quyền và trách nhiệm khi sử dụng dịch vụ',
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.termsUri),
              ),
              _SupportTile(
                icon: Icons.lock_outline_rounded,
                title: 'Chính sách bảo mật',
                subtitle: 'Cách hệ thống bảo vệ và xử lý dữ liệu',
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.privacyUri),
              ),
              _SupportTile(
                icon: Icons.payments_outlined,
                title: 'Chính sách giá & thanh toán',
                subtitle: 'Xu, hội viên, giá dịch vụ và thanh toán',
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.pricingUri),
              ),
              _SupportTile(
                icon: Icons.balance_outlined,
                title: 'Khiếu nại & tranh chấp',
                subtitle: 'Quy trình tiếp nhận và giải quyết phản ánh',
                onTap: () =>
                    _open(context, ref, CustomerSupportConfig.disputesUri),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _SecurityNotice(),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    var opened = false;
    try {
      opened = await ref.read(customerSupportLauncherProvider).open(uri);
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Thiết bị chưa có ứng dụng phù hợp để mở liên kết.'),
        ),
      );
  }
}

class _SupportIntro extends StatelessWidget {
  const _SupportIntro();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xEE10273A), Color(0xEE071522)],
      ),
      border: Border.all(color: const Color(0xAAE2B957)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Column(
      children: [
        Icon(Icons.headset_mic_rounded, color: Color(0xFFFFD978), size: 38),
        SizedBox(height: 8),
        Text(
          'Chúng tôi luôn sẵn sàng hỗ trợ bạn',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFE8B0),
            fontFamily: 'serif',
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Liên hệ khi cần trợ giúp về tài khoản, lá số, luận giải hoặc giao dịch Xu.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFB8B1A1), fontSize: 11, height: 1.4),
        ),
      ],
    ),
  );
}

class _SupportSection extends StatelessWidget {
  const _SupportSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 3, bottom: 8),
        child: Row(
          children: [
            Icon(icon, color: CustomerSupportPage._gold, size: 18),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFFD978),
                  fontFamily: 'serif',
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .6,
                ),
              ),
            ),
          ],
        ),
      ),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xE5081725),
          border: Border.all(color: const Color(0x887D6330)),
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    ],
  );
}

class _SupportTile extends StatelessWidget {
  const _SupportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF11263A),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF9A762F)),
                  ),
                  child: Icon(icon, color: CustomerSupportPage._gold, size: 20),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFFFFE5A5),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: CustomerSupportPage._muted,
                          fontSize: 10,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFB58B38),
                ),
              ],
            ),
          ),
        ),
      ),
      if (showDivider)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 13),
          child: Divider(height: 1, color: Color(0x445E4C2B)),
        ),
    ],
  );
}

class _SecurityNotice extends StatelessWidget {
  const _SecurityNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0x55205B4C),
      border: Border.all(color: const Color(0xAA249A76)),
      borderRadius: BorderRadius.circular(11),
    ),
    child: const Row(
      children: [
        Icon(Icons.verified_user_outlined, color: Color(0xFF55D4A8), size: 19),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Kết nối được bảo vệ bằng mã hóa SSL.',
            style: TextStyle(color: Color(0xFF8FE2C4), fontSize: 10.5),
          ),
        ),
      ],
    ),
  );
}
