import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/assets/heritage_art.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../core/widgets/heritage/heritage_seal.dart';
import '../home_actions.dart';

enum _Pillar {
  tuvi(
    'Tử Vi Đẩu Số',
    'Thiên Bàn · 35 mục luận',
    HeritageArt.posterTuvi,
    HeritageIcons.pillarTuvi,
    badge: 'CHÍNH',
    tint: Color(0xFF7D1E16),
  ),
  palm(
    'Tuệ Chỉ AI',
    'Quét tay · 16 hồi Audio',
    HeritageArt.posterPalm,
    HeritageIcons.pillarPalm,
    badge: 'AR AI',
    tint: Color(0xFF0F3A30),
  ),
  kinhDich(
    'Kinh Dịch',
    'Lắc 3 đồng xu',
    HeritageArt.posterKinhDich,
    HeritageIcons.pillarKinhDich,
    tint: Color(0xFF0F3A30),
  ),
  phongThuy(
    'Phong Thủy',
    'La Kinh 360°',
    HeritageArt.posterPhongThuy,
    HeritageIcons.pillarPhongThuy,
    tint: Color(0xFF3A2A12),
  ),
  dream(
    'Giấc Mơ',
    'Mic · HVdC',
    HeritageArt.posterDream,
    HeritageIcons.moon,
    tint: Color(0xFF10234A),
  );

  const _Pillar(
    this.title,
    this.subtitle,
    this.poster,
    this.icon, {
    required this.tint,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String poster;
  final String icon;
  final String? badge;

  /// Màu phủ đáy ảnh để chữ luôn đọc được.
  final Color tint;
}

/// Lưới bento 5 trụ cột: 2 thẻ lớn + 3 thẻ nhỏ.
class HomePillars extends ConsumerWidget {
  const HomePillars({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(_Pillar pillar) => switch (pillar) {
      _Pillar.tuvi => context.go(AppRoute.horoscope),
      _Pillar.palm => context.push(AppRoute.palm),
      _Pillar.kinhDich => context.push(AppRoute.kinhDich),
      _Pillar.phongThuy => context.push(AppRoute.phongThuy),
      _ => HomeActions.comingSoon(context, pillar.title),
    };
    Widget card(_Pillar p, {required bool large}) => Expanded(
      child: _PillarCard(pillar: p, large: large, onTap: () => open(p)),
    );
    return RepaintBoundary(
      child: Column(
        children: [
          SizedBox(
            height: 152,
            child: Row(
              children: [
                card(_Pillar.tuvi, large: true),
                const SizedBox(width: 10),
                card(_Pillar.palm, large: true),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: Row(
              children: [
                card(_Pillar.kinhDich, large: false),
                const SizedBox(width: 8),
                card(_Pillar.phongThuy, large: false),
                const SizedBox(width: 8),
                card(_Pillar.dream, large: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.pillar,
    required this.large,
    required this.onTap,
  });

  final _Pillar pillar;
  final bool large;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final medal = large ? 36.0 : 32.0;
    return Semantics(
      button: true,
      label: '${pillar.title}. ${pillar.subtitle}',
      excludeSemantics: true,
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, box) => DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HeritageColors.gold),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33281208),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    pillar.poster,
                    fit: BoxFit.cover,
                    // Poster 420px; giải mã đúng cỡ hiển thị cho đỡ RAM.
                    cacheWidth: (box.maxWidth * dpr).ceil().clamp(1, 420),
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .45, 1],
                        colors: [
                          pillar.tint.withValues(alpha: .28),
                          pillar.tint.withValues(alpha: .35),
                          Color.lerp(
                            pillar.tint,
                            Colors.black,
                            .6,
                          )!.withValues(alpha: .96),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x85F0D388)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(large ? 12 : 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HeritageSeal(icon: pillar.icon, size: medal),
                            const Spacer(),
                            if (pillar.badge != null) _Badge(pillar.badge!),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          pillar.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.serif(
                            size: large ? 15 : 12.5,
                            color: const Color(0xFFFFF9EC),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pillar.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.sans(
                            size: large ? 10.5 : 9.5,
                            weight: 500,
                            color: large
                                ? const Color(0xFFF0D388)
                                : const Color(0xFFE7C87E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: onTap,
                        splashColor: const Color(0x33F0D388),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: const LinearGradient(
        colors: [Color(0xFFF2D58A), Color(0xFFC9A35B)],
      ),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 9,
        weight: 800,
        color: const Color(0xFF5C1E10),
        letterSpacing: .7,
      ),
    ),
  );
}
