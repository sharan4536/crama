import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/crama_colors.dart';
import 'ai_action_sheet.dart';

class CramaScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const CramaScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Background Animation (Slow Pan)
          _buildBackground(),

          // Main Content
          SafeArea(
            bottom: !isDesktop, // Only apply safe area on bottom for mobile
            child: Column(
              children: [
                _buildTopAppBar(context, isDesktop),
                Expanded(child: navigationShell),
              ],
            ),
          ),

          // Mobile Bottom Nav
          if (!isDesktop)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: _buildBottomNav(context),
            ),

          // AI Center FAB
          Positioned(
            bottom: isDesktop
                ? 32
                : (100 + MediaQuery.of(context).padding.bottom),
            left: 0,
            right: 0,
            child: Center(child: _buildAIFab(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildAIFab(BuildContext context) {
    return GestureDetector(
      onTap: () => showAIActionSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF010F1F),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: CramaColors.tertiary.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: CramaColors.tertiary.withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: CramaColors.tertiary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'AI',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.tertiary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(1.0, -1.0), // Top Right
          radius: 2.0,
          colors: [
            Color(0xFF0D1C2D), // surface-container-low
            CramaColors.background,
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context, bool isDesktop) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: CramaColors.surface.withValues(alpha: 0.8),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Mobile Menu or Desktop Logo
              if (!isDesktop)
                IconButton(
                  icon: const Icon(
                    Icons.grid_view_rounded,
                    color: CramaColors.primary,
                  ),
                  onPressed: () {},
                )
              else
                Text(
                  'CRAMA',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),

              // Center: Desktop Nav
              if (isDesktop)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDesktopNavItem(context, 'Dashboard', 0),
                    const SizedBox(width: 32),
                    _buildDesktopNavItem(context, 'Orders', 1),
                    const SizedBox(width: 32),
                    _buildDesktopNavItem(context, 'Customers', 2),
                    const SizedBox(width: 32),
                    _buildDesktopNavItem(context, 'Inventory', 3),
                    const SizedBox(width: 32),
                    _buildDesktopNavItem(context, 'More', 4),
                  ],
                ),

              // Right: Actions & Profile
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.notifications_none,
                        size: 20,
                        color: CramaColors.onSurfaceVariant,
                      ),
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CramaColors.surfaceVariant,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: CramaColors.primary,
                    ), // Profile placeholder
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopNavItem(BuildContext context, String label, int index) {
    final isActive = navigationShell.currentIndex == index;
    return GestureDetector(
      onTap: () {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isActive
                  ? CramaColors.tertiary
                  : CramaColors.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isActive) ...[
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: CramaColors.tertiary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: CramaColors.tertiary.withValues(
              alpha: 0.05,
            ), // Subtle premium glow
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: _buildMobileNavItem(
                    context,
                    Icons.dashboard_rounded,
                    'Dashboard',
                    0,
                  ),
                ),
                Flexible(
                  child: _buildMobileNavItem(
                    context,
                    Icons.shopping_bag_rounded,
                    'Orders',
                    1,
                  ),
                ),
                Flexible(
                  child: _buildMobileNavItem(
                    context,
                    Icons.people_rounded,
                    'Customers',
                    2,
                  ),
                ),
                Flexible(
                  child: _buildMobileNavItem(
                    context,
                    Icons.menu_rounded,
                    'More',
                    4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileNavItem(
    BuildContext context,
    IconData icon,
    String label,
    int index,
  ) {
    final isActive = navigationShell.currentIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack, // Spring animation
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 20.0 : 12.0,
          vertical: 12.0,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? CramaColors.tertiary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                icon,
                color: isActive
                    ? CramaColors.tertiary
                    : Colors.white.withValues(alpha: 0.5),
                size: isActive ? 26 : 24,
                shadows: isActive
                    ? [
                        Shadow(
                          color: CramaColors.tertiary.withValues(alpha: 0.5),
                          blurRadius: 12,
                        ),
                      ]
                    : [],
              ),
            ),
            Flexible(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: SizedBox(
                  width: isActive ? null : 0,
                  child: Padding(
                    padding: isActive
                        ? const EdgeInsets.only(left: 8.0)
                        : EdgeInsets.zero,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.tertiary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
