import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../data/customer_support_launcher.dart';
import '../../domain/customer_support_config.dart';

/// "Cần gặp trực tiếp?": hotline / Zalo / email và các trang chính sách.
///
/// Chính sách vẫn nằm ở đây tới khi có màn Pháp lý & Quyền riêng tư riêng.
class SupportContactSection extends ConsumerWidget {
  const SupportContactSection({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    var opened = false;
    try {
      opened = await ref.read(customerSupportLauncherProvider).open(uri);
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;
    showHeritageSnack(
      context,
      'Thiết bị chưa có ứng dụng phù hợp để mở liên kết.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => RepaintBoundary(
    child: HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      fillWidth: true,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Cần gặp trực tiếp?',
            style: HeritageText.serif(
              size: 13,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hotline ${CustomerSupportConfig.hotline} · '
            '${CustomerSupportConfig.email}',
            style: HeritageText.sans(
              size: 11,
              color: HeritageColors.inkMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _contact(
                context,
                ref,
                'Gọi',
                Icons.phone_rounded,
                CustomerSupportConfig.phoneUri,
              ),
              const SizedBox(width: 8),
              _contact(
                context,
                ref,
                'Zalo',
                Icons.chat_rounded,
                CustomerSupportConfig.zaloUri,
              ),
              const SizedBox(width: 8),
              _contact(
                context,
                ref,
                'Email',
                Icons.mail_outline_rounded,
                CustomerSupportConfig.emailUri,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PolicyLink(
            label: 'Điều khoản sử dụng',
            onTap: () => _open(context, ref, CustomerSupportConfig.termsUri),
          ),
          _PolicyLink(
            label: 'Chính sách quyền riêng tư',
            onTap: () => _open(context, ref, CustomerSupportConfig.privacyUri),
          ),
          _PolicyLink(
            label: 'Chính sách giá & hoàn tiền',
            onTap: () => _open(context, ref, CustomerSupportConfig.pricingUri),
          ),
          _PolicyLink(
            label: 'Giải quyết tranh chấp',
            onTap: () => _open(context, ref, CustomerSupportConfig.disputesUri),
          ),
        ],
      ),
    ),
  );

  Widget _contact(
    BuildContext context,
    WidgetRef ref,
    String label,
    IconData icon,
    Uri uri,
  ) => Expanded(
    child: HeritageCapsButton(
      label: label,
      leading: icon,
      expand: true,
      size: HeritageCapsSize.pill,
      tone: HeritageTone.gold,
      fontSize: 11,
      onPressed: () => _open(context, ref, uri),
    ),
  );
}

class _PolicyLink extends StatelessWidget {
  const _PolicyLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: HeritageText.sans(
                size: 12,
                weight: 600,
                color: HeritageColors.inkLabel,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: HeritageColors.bronze,
          ),
        ],
      ),
    ),
  );
}
