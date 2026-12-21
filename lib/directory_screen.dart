import 'core/theme/crama_colors.dart';
import 'package:flutter/material.dart';

import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/crm/presentation/customers_list_screen.dart';
import 'features/crm/presentation/customer_profile_screen.dart';
import 'features/billing/presentation/finalize_billing_screen.dart';
import 'features/billing/presentation/premium_invoice_screen.dart';
import 'features/inventory/presentation/inventory_screen.dart';
import 'features/analytics/presentation/analytics_screen.dart';
import 'features/staff/presentation/staff_screen.dart';
import 'features/intelligence/presentation/intelligence_center_screen.dart';
import 'features/search/presentation/universal_search_screen.dart';
import 'features/insights/presentation/ai_insights_screen.dart';
import 'features/subscription/presentation/pricing_screen.dart';
import 'features/copilot/presentation/copilot_screen.dart';

class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRAMA - Screen Directory'),
        backgroundColor: CramaColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildBtn(context, '1. Dashboard', const DashboardScreen()),
          _buildBtn(
            context,
            '2. CRM - Customer List',
            const CustomersListScreen(),
          ),
          _buildBtn(
            context,
            '3. CRM - Customer Profile',
            const CustomerProfileScreen(),
          ),
          _buildBtn(
            context,
            '4. Billing - Finalize Checkout',
            const FinalizeBillingScreen(),
          ),
          _buildBtn(
            context,
            '5. Billing - Premium Invoice',
            const PremiumInvoiceScreen(),
          ),
          _buildBtn(
            context,
            '6. Inventory - Collection Archival',
            const InventoryScreen(),
          ),
          _buildBtn(
            context,
            '7. Analytics - Intelligence',
            const AnalyticsScreen(),
          ),
          _buildBtn(context, '8. Staff Core (HR)', const StaffScreen()),
          _buildBtn(
            context,
            '9. Intelligence Center (Notifications)',
            const IntelligenceCenterScreen(),
          ),
          _buildBtn(
            context,
            '10. Universal Search (Overlay)',
            const UniversalSearchScreen(),
          ),
          _buildBtn(
            context,
            '11. AI Insights (Briefing)',
            const AiInsightsScreen(),
          ),
          _buildBtn(context, '12. Pricing / Plans', const PricingScreen()),
          _buildBtn(context, '13. AI Copilot (Chat)', const CopilotScreen()),
        ],
      ),
    );
  }

  Widget _buildBtn(BuildContext context, String title, Widget screen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(16),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        child: Text(title, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
