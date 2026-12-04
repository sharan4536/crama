import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/crama_scaffold.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/copilot/presentation/copilot_screen.dart';
import '../../features/insights/presentation/ai_insights_screen.dart';
import '../../features/subscription/presentation/pricing_screen.dart';
import '../../features/search/presentation/universal_search_screen.dart';
import '../../features/crm/presentation/customers_list_screen.dart';
import '../../features/crm/presentation/customer_profile_screen.dart';
import '../../features/billing/presentation/finalize_billing_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/staff/presentation/staff_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/intelligence/presentation/intelligence_center_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dashboard',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return CramaScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Branch 0: Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        // Branch 1: Orders
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (context, state) => const OrdersScreen(),
            ),
          ],
        ),
        // Branch 2: Customers
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/customers',
              builder: (context, state) => const CustomersListScreen(),
            ),
          ],
        ),
        // Branch 3: Inventory
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/inventory',
              builder: (context, state) => const InventoryScreen(),
            ),
          ],
        ),
        // Branch 4: More
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (context, state) => const MoreScreen(),
            ),
          ],
        ),
      ],
    ),
    
    // Top level full screen routes
    GoRoute(
      path: '/search',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const UniversalSearchScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/ai',
      builder: (context, state) => const CopilotScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/billing',
      builder: (context, state) => const FinalizeBillingScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/customers/profile',
      builder: (context, state) => const CustomerProfileScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings',
      builder: (context, state) => const PricingScreen(), // Temporary mapping for Settings
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/workers',
      builder: (context, state) => const StaffScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/subscription',
      builder: (context, state) => const PricingScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/intelligence',
      builder: (context, state) => const IntelligenceCenterScreen(),
    ),
  ],
);
