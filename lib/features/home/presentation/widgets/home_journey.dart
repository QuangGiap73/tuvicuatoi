import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../controllers/home_providers.dart';

/// Tiêu đề phụ của mục: tên bên trái, liên kết bên phải.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Row(
      children: [
        Expanded(child: Text(title, style: HeritageText.serif(size: 13))),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              '$actionLabel ›',
              style: HeritageText.sans(
                size: 11,
                weight: 700,
                color: HeritageColors.crimson,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// "Tiếp tục hành trình": chỉ hiện những mô-đun đã có dữ liệu thật.
/// Hiện tại là Tử Vi; Kinh Dịch/Tuệ Chỉ sẽ thêm khi mô-đun ra mắt.
class HomeJourney extends ConsumerWidget {
  const HomeJourney({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(homeSavedChartsProvider);
    final hasCharts = (saved ?? 0) > 0;
    return RepaintBoundary(
      child: Column(
        children: [
          HomeSectionHeader(
            title: 'Tiếp tục hành trình',
            actionLabel: 'Sổ Mệnh',
            onAction: () => context.go(AppRoute.horoscope),
          ),
          const SizedBox(height: 8),
          _JourneyCard(
            label: 'TỬ VI ĐẨU SỐ',
            title: hasCharts ? 'Lá số của bạn' : 'Lập lá số Tử Vi',
            subtitle: hasCharts
                ? 'Đã lưu $saved lá số · Mở để xem tiếp'
                : 'Nhập ngày giờ sinh để an sao, luận giải',
            onTap: () => context.go(AppRoute.horoscope),
          ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String label;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.cardCompact,
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
    child: Row(
      children: [
        const HeritageSeal(icon: HeritageIcons.pillarTuvi),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: HeritageText.sans(
                  size: 9.5,
                  weight: 700,
                  color: HeritageColors.bronze,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(height: 2),
              Text(title, style: HeritageText.serif(size: 12)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HeritageText.sans(
                  size: 10,
                  weight: 400,
                  color: HeritageColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const HeritageIcon(
          HeritageIcons.chevronRight,
          size: 14,
          color: HeritageColors.bronze,
        ),
      ],
    ),
  );
}
