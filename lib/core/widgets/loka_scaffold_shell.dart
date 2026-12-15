import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';

/// Polished 5-tab navigation shell hosting Home, Friends, Chat, Safety, Profile.
class LokaScaffoldShell extends StatelessWidget {
  const LokaScaffoldShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _items = [
    _NavItem(
      label: 'Map',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    _NavItem(
      label: 'Friends',
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    _NavItem(
      label: 'Chat',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    _NavItem(
      label: 'Safety',
      icon: Icons.shield_outlined,
      activeIcon: Icons.shield_rounded,
      isSafety: true,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: LokaColors.surface,
          border: const Border(
            top: BorderSide(color: LokaColors.border, width: 1),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A20243A),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: LokaSpacing.xs,
              vertical: LokaSpacing.xs,
            ),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isSelected = index == currentIndex;
                final activeColor = item.isSafety
                    ? LokaColors.emergency
                    : LokaColors.primary;
                final activeBg = item.isSafety
                    ? LokaColors.emergencySoft
                    : LokaColors.primarySoft;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: item.label,
                    child: InkWell(
                      onTap: () => _onTap(index),
                      borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          vertical: LokaSpacing.xs,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? activeBg : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            LokaSpacing.radiusMd,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected ? item.activeIcon : item.icon,
                              size: 22,
                              color: isSelected
                                  ? activeColor
                                  : LokaColors.textSecondary,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? activeColor
                                        : LokaColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isSafety = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSafety;
}
