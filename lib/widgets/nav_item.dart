import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';

/// Reusable NavItem component for fixed Bottom Navigation Bar
class NavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const NavItem({
    super.key,
    required this.iconPath,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final successForeground =
        colors.successForeground;
    final textSecondary =
        colors.textSecondary;

    final color = isActive ? successForeground : textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 21.0,
              height: 21.0,
              colorFilter: ColorFilter.mode(
                color,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2.0),
            const SizedBox(
              height: 3.0,
              width: 16.0,
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable container for navigation items with an animated indicator line.
class NavRow extends StatelessWidget {
  final int currentIndex;
  final List<NavItem> items;

  const NavRow({
    super.key,
    required this.currentIndex,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final indicatorColor = colors.brandPrimary;
    final itemCount = items.length;

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 250);

    final alignmentX = itemCount > 1
        ? -1.0 + (2.0 * currentIndex / (itemCount - 1))
        : 0.0;

    return Stack(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: 0.0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: items
                        .map((item) => Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    item.iconPath,
                                    width: 21.0,
                                    height: 21.0,
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    item.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2.0),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                SizedBox(
                  height: 3.0,
                  child: AnimatedAlign(
                    alignment: Alignment(alignmentX, 0.0),
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    child: FractionallySizedBox(
                      widthFactor: itemCount > 0 ? 1 / itemCount : 1.0,
                      child: Center(
                        child: Container(
                          height: 3.0,
                          width: 16.0,
                          decoration: BoxDecoration(
                            color: indicatorColor,
                            borderRadius: BorderRadius.circular(2.0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
