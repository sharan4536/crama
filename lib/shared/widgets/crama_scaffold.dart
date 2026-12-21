import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/crama_l10n.dart';
import '../../core/theme/crama_colors.dart';
import '../../core/theme/crama_typography.dart';
import 'ai_action_sheet.dart';
import 'editorial.dart';
import '../../core/data/business_repository.dart';

class CramaScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const CramaScaffold({super.key, required this.navigationShell});
  static const _labels = [
    'Dashboard',
    'Orders',
    'Customers',
    'Inventory',
    'More',
  ];
  static const _icons = [
    Icons.dashboard_rounded,
    Icons.shopping_bag_rounded,
    Icons.people_rounded,
    Icons.inventory_2_outlined,
    Icons.menu_rounded,
  ];
  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final repository = StudioScope.of(context);
    final desktop = MediaQuery.sizeOf(context).width > 1000;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (desktop) _sidebar(context),
            Expanded(
              child: Column(
                children: [
                  if (repository.isDemo)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      color: CramaColors.secondaryContainer,
                      child: Text(
                        context.tr('Demo workspace · Session-only data'),
                        style: const TextStyle(
                          fontSize: 10,
                          color: CramaColors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  if (!repository.isDemo)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      color: CramaColors.tertiaryContainer,
                      child: Text(
                        context.tr(repository.syncStatus ?? 'Connecting…'),
                        style: const TextStyle(
                          fontSize: 10,
                          color: CramaColors.onTertiaryContainer,
                        ),
                      ),
                    ),
                  _topbar(context, desktop),
                  if (repository.subscriptionRequired &&
                      !repository.canWriteBusiness)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      color: CramaColors.secondaryContainer,
                      child: Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            context.tr(
                              'Read-only workspace · subscription required',
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/subscription'),
                            child: Text(context.tr('Manage subscription')),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                        ),
                        child: navigationShell,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              height: 72,
              backgroundColor: CramaColors.surface,
              indicatorColor: CramaColors.primaryContainer,
              selectedIndex: navigationShell.currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: _select,
              destinations: List.generate(
                _labels.length,
                (i) => NavigationDestination(
                  icon: Icon(_icons[i], size: 21),
                  label: context.tr(_labels[i]),
                ),
              ),
            ),
    );
  }

  Widget _sidebar(BuildContext context) => Container(
    width: 220,
    decoration: const BoxDecoration(
      color: CramaColors.surfaceContainerLow,
      border: Border(right: BorderSide(color: CramaColors.outlineVariant)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'crama',
                style: TextStyle(
                  fontFamily: CramaTypography.editorial,
                  fontSize: 44,
                  letterSpacing: -2,
                  height: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('THE BOUTIQUE WORKSPACE'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: context.isIndicLocale ? 0 : 1.8,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 4, 28, 14),
          child: Text(
            context.tr('YOUR STUDIO'),
            style: TextStyle(
              fontSize: 9,
              letterSpacing: context.isIndicLocale ? 0 : 1.6,
              color: CramaColors.outline,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(
              _labels.length,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Material(
                  color: i == navigationShell.currentIndex
                      ? CramaColors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => _select(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _icons[i],
                            size: 18,
                            color: i == navigationShell.currentIndex
                                ? CramaColors.primary
                                : CramaColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Text(
                              context.tr(_labels[i]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: i == navigationShell.currentIndex
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: i == navigationShell.currentIndex
                                    ? CramaColors.primary
                                    : CramaColors.onSurfaceVariant,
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
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: CramaColors.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  color: CramaColors.primary,
                  size: 22,
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('A little more clarity.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: CramaTypography.editorial,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () => showAIActionSheet(context),
                  child: Text(context.tr('AI')),
                ),
              ],
            ),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              const InitialsAvatar('C', size: 34),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      StudioScope.of(context).studioName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      context.tr('Workspace'),
                      style: const TextStyle(
                        fontSize: 10,
                        color: CramaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  VoidCallback? repositorySignOut(BuildContext context) =>
      StudioScope.of(context).onSignOut;

  Widget _topbar(BuildContext context, bool desktop) {
    final compactConstraints = desktop
        ? null
        : const BoxConstraints(minWidth: 36, minHeight: 36);
    final compactPadding = desktop ? null : EdgeInsets.zero;
    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: desktop ? 36 : 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CramaColors.outlineVariant)),
      ),
      child: Row(
        children: [
          if (!desktop) ...[
            const Text(
              'crama',
              style: TextStyle(
                fontFamily: CramaTypography.editorial,
                fontSize: 28,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              desktop
                  ? '${context.tr('Workspace')}  /  ${context.tr(_labels[navigationShell.currentIndex])}'
                  : context.tr(_labels[navigationShell.currentIndex]),
              style: const TextStyle(
                fontSize: 12,
                color: CramaColors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: context.tr('Choose language'),
            padding: compactPadding,
            constraints: compactConstraints,
            onPressed: () => showLanguageSelector(context),
            icon: const Icon(Icons.language_rounded, size: 20),
          ),
          IconButton(
            tooltip: context.tr('Search the studio'),
            padding: compactPadding,
            constraints: compactConstraints,
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search_rounded, size: 20),
          ),
          IconButton(
            tooltip: context.tr('Intelligence center'),
            padding: compactPadding,
            constraints: compactConstraints,
            onPressed: () => context.push('/intelligence'),
            icon: const Icon(Icons.notifications_none_rounded, size: 20),
          ),
          if (!desktop)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(36, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => showAIActionSheet(context),
              child: Text(context.tr('AI')),
            ),
          if (repositorySignOut(context) != null)
            IconButton(
              tooltip: context.tr('Sign out'),
              padding: compactPadding,
              constraints: compactConstraints,
              onPressed: repositorySignOut(context),
              icon: const Icon(Icons.logout_rounded, size: 18),
            ),
          if (desktop) ...[
            const SizedBox(width: 18),
            Text(
              StudioScope.of(context).studioName,
              style: const TextStyle(fontSize: 10, letterSpacing: 1.2),
            ),
            const SizedBox(width: 12),
            const InitialsAvatar('C', size: 30),
          ],
        ],
      ),
    );
  }
}
