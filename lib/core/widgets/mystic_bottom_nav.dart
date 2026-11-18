import 'package:flutter/material.dart';

class MysticNavItem {
  const MysticNavItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class MysticBottomNav extends StatelessWidget {
  const MysticBottomNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
    this.showBackgroundThrough = false,
  });

  final int currentIndex;
  final List<MysticNavItem> items;
  final ValueChanged<int> onTap;
  final bool showBackgroundThrough;

  static const Color _background = Color(0xFF080F1D);
  static const Color _active = Color(0xFFFFD46F);
  static const Color _inactive = Color(0xFFAAA89E);
  static const Color _border = Color(0xFF8D6B2B);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(7, 4, 7, bottomInset + 6),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: showBackgroundThrough
                  ? const [
                      Color(0xD9101925),
                      Color(0xDF080F1D),
                      Color(0xE6050A12),
                    ]
                  : const [Color(0xFF101925), _background, Color(0xFF050A12)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _border, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
              BoxShadow(color: Color(0x228D6B2B), blurRadius: 8),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 3,
                left: 18,
                right: 18,
                child: Container(
                  height: .6,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFFB58B39),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final selected = currentIndex == index;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 3,
                      ),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: item.label,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 190),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            gradient: selected
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF26303A),
                                      Color(0xFF171A1D),
                                      Color(0xFF0A0D12),
                                    ],
                                  )
                                : null,
                            border: selected
                                ? Border.all(color: const Color(0x337E6228))
                                : null,
                            boxShadow: selected
                                ? const [
                                    BoxShadow(
                                      color: Color(0x66D29A2E),
                                      blurRadius: 8,
                                      spreadRadius: -2,
                                      offset: Offset(0, -2),
                                    ),
                                    BoxShadow(
                                      color: Color(0x70000000),
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => onTap(index),
                              borderRadius: BorderRadius.circular(26),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(2, 4, 2, 3),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 34,
                                      height: 29,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: selected
                                              ? const RadialGradient(
                                                  colors: [
                                                    Color(0xAA8E6816),
                                                    Color(0x008E6816),
                                                  ],
                                                )
                                              : null,
                                        ),
                                        child: Icon(
                                          selected
                                              ? item.activeIcon
                                              : item.icon,
                                          size: 22,
                                          color: selected ? _active : _inactive,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Flexible(
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: selected ? 11.2 : 10.5,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: selected ? _active : _inactive,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
