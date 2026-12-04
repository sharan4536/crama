import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';
import 'crama_card.dart';

enum OrderStatus { inProgress, ready, delivered }

class CramaOrderCard extends StatefulWidget {
  final String orderId;
  final String customerName;
  final String itemDescription;
  final String date;
  final double total;
  final double balance;
  final double progressPercent;
  final String progressLabel;
  final OrderStatus status;
  final VoidCallback? onTap;

  const CramaOrderCard({
    super.key,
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
  State<CramaOrderCard> createState() => _CramaOrderCardState();
}

class _CramaOrderCardState extends State<CramaOrderCard> {
  bool _isHovered = false;

  Color get _statusColor {
    switch (widget.status) {
      case OrderStatus.inProgress:
        return CramaColors.tertiary;
      case OrderStatus.ready:
        return CramaColors.primary;
      case OrderStatus.delivered:
        return CramaColors.outline;
    }
  }

  String get _statusText {
    switch (widget.status) {
      case OrderStatus.inProgress:
        return 'IN PROGRESS';
      case OrderStatus.ready:
        return 'READY FOR PICKUP';
      case OrderStatus.delivered:
        return 'DELIVERED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    final isDelivered = widget.status == OrderStatus.delivered;

    Widget cardContent = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Opacity(
        opacity: isDelivered ? 0.7 : 1.0,
        child: CramaCard(
          hasGlow: widget.status == OrderStatus.ready,
          padding: const EdgeInsets.all(32),
          onTap: widget.onTap,
          child: Flex(
            direction: isDesktop ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: isDesktop
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              // Customer & Item Info
              Expanded(
                flex: isDesktop ? 1 : 0,
                child: Row(
                  children: [
                    _buildAvatarStack(isDelivered),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.orderId,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontSize: 20,
                                  color: CramaColors.onBackground,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.customerName} • ${widget.itemDescription}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: CramaColors.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: _statusColor),
                                ),
                                child: Text(
                                  _statusText,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: _statusColor,
                                        letterSpacing: 1.2,
                                      ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 14,
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      widget.date,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: CramaColors.onSurfaceVariant,
                                            fontWeight: FontWeight.normal,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (!isDesktop) const SizedBox(height: 24),

              // Financials & Progress
              SizedBox(
                width: isDesktop ? 240 : double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOTAL',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              '\$${widget.total.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: _statusColor),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'BALANCE',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              '\$${widget.balance.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: _statusColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (widget.status != OrderStatus.delivered) ...[
                      const SizedBox(height: 16),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: CramaColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: widget.progressPercent,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _statusColor,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: _statusColor.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.progressLabel,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: CramaColors.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                          ),
                          Text(
                            '${(widget.progressPercent * 100).toInt()}%',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: CramaColors.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Chevron Action
              if (isDesktop) ...[
                const SizedBox(width: 16),
                AnimatedOpacity(
                  opacity: _isHovered ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: CramaColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (isDelivered && !_isHovered) {
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: cardContent,
      );
    }

    return cardContent;
  }

  Widget _buildAvatarStack(bool isDelivered) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              color: CramaColors.surfaceVariant,
              image: const DecorationImage(
                image: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuC_eGJPAF9_2UnJmZv2ne661qMjNdjIchxLd6Z607KjCoDPzcxFg1nc5vLHVOm516HSQMMJyvpuQ6R-Lnves9lF7KilUdVI3D7tRKdhQPRzlYHDa8vD7Dk7JV6jrIrRL1Z0HNzZI5_AsB-F1MPgQN2wClNFuPX_lPVOsG5bw6OMsF05v2Zo5KTdvUzM96gGIXqBtKsvi5DkS9fHV5EAYDKLBE32If026hJg5CZ5yFgkZ9vNqZFrkquW',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF0D1C2D),
                  width: 2,
                ), // Match surface-container-low roughly
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuB9hVneyrR2J3DdEbFF3XH87watCDCiutUh3nqgKnCKhl_bFfjLmqBtl0mc6kzzBGTB61V2nAM6dWQNLO5gf7SSiTzfp0aOk7eYCPLO9RWwvf3SpxcfxJTWGbStcoEcB11unMuoNQV0baoPZQR19xuK8l95ksPyOvtvugd7faxCuSbfVRgVtqYPAnTUsWeXMaC9UFNhthuzkBuctrnIDUiLvEulqsI5JhmhCg6QBgcWMcZSbi6dNEv-',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
