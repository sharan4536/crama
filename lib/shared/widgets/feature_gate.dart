import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/business_repository.dart';
import '../../core/l10n/crama_l10n.dart';
import 'editorial.dart';

/// Prototype modules must not show sample records as a connected studio's data.
class FeatureGate extends StatelessWidget {
  final String feature;
  final Widget child;
  const FeatureGate({super.key, required this.feature, required this.child});
  @override
  Widget build(BuildContext context) {
    if (StudioScope.of(context).isDemo) return child;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Back to workspace'),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/dashboard'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EditorialHeader(
                  eyebrow: context.tr('Your workspace'),
                  title: context.tr(feature),
                  subtitle: context.tr(
                    'This module is not yet available for your connected workspace.',
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr(
                    'Customers and commissions are connected. More business workflows are being implemented next.',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go('/orders'),
                  child: Text(context.tr('Go to orders')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
