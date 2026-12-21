import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';
import '../../core/data/business_models.dart';
import '../../core/l10n/crama_l10n.dart';
import 'crama_card.dart';
import 'editorial.dart';

enum OrderStatus { inProgress, ready, delivered, cancelled }

class CramaOrderCard extends StatelessWidget {
  final String currency;
  final String orderId, customerName, itemDescription, date, progressLabel;
  final double total, balance, progressPercent;
  final OrderStatus status;
  final VoidCallback? onTap;
  const CramaOrderCard({
    super.key,
    this.currency = 'USD',
    required this.orderId,
    required this.customerName,
    required this.itemDescription,
    required this.date,
    required this.total,
    required this.balance,
    required this.progressPercent,
    required this.progressLabel,
    required this.status,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => CramaCard(
    onTap: onTap,
    padding: const EdgeInsets.all(24),
    child: LayoutBuilder(
      builder: (context, box) {
        final color = status == OrderStatus.inProgress
            ? CramaColors.primary
            : status == OrderStatus.ready
            ? CramaColors.tertiary
            : CramaColors.onSurfaceVariant;
        final info = Row(
          children: [
            InitialsAvatar(
              customerName.split(' ').map((s) => s[0]).take(2).join(),
              size: 48,
              color: color,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderId,
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: .8,
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    customerName,
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 25),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    itemDescription,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                EditorialBadge(
                  context.tr(
                    status == OrderStatus.inProgress
                        ? 'In progress'
                        : status == OrderStatus.ready
                        ? 'Ready for pickup'
                        : status == OrderStatus.cancelled
                        ? 'Cancelled'
                        : 'Delivered',
                  ),
                  color: color,
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progressPercent,
                color: color,
                backgroundColor: CramaColors.surfaceContainer,
                minHeight: 3,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              progressLabel.isEmpty
                  ? context.tr('Order complete')
                  : context.tr(progressLabel),
              style: const TextStyle(
                fontSize: 10,
                color: CramaColors.onSurfaceVariant,
              ),
            ),
          ],
        );
        final amount = Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatMoney((total * 100).round(), currency: currency),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 4),
            Text(
              balance > 0
                  ? context.tr('{amount} balance', {
                      'amount': formatMoney(
                        (balance * 100).round(),
                        currency: currency,
                      ),
                    })
                  : context.tr('Paid in full'),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11,
                color: balance > 0 ? CramaColors.error : CramaColors.tertiary,
              ),
            ),
          ],
        );
        if (box.maxWidth > 700) {
          return Row(
            children: [
              Expanded(flex: 5, child: info),
              const SizedBox(width: 24),
              Expanded(flex: 3, child: details),
              const SizedBox(width: 24),
              amount,
            ],
          );
        }
        return Column(
          children: [
            info,
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: details),
                const SizedBox(width: 16),
                Flexible(flex: 4, child: amount),
              ],
            ),
          ],
        );
      },
    ),
  );
}
