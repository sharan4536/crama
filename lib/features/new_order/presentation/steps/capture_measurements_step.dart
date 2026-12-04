import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';

class CaptureMeasurementsStep extends StatefulWidget {
  final VoidCallback onContinue;

  const CaptureMeasurementsStep({super.key, required this.onContinue});

  @override
  State<CaptureMeasurementsStep> createState() =>
      _CaptureMeasurementsStepState();
}

class _CaptureMeasurementsStepState extends State<CaptureMeasurementsStep> {
  double _currentMeasurement = 42.5;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: 120, // Header
        bottom: 120, // Spacer
        left: isDesktop ? 48.0 : 20.0,
        right: isDesktop ? 48.0 : 20.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 48),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _buildLeftControls(context)),
                const SizedBox(width: 24),
                Expanded(flex: 7, child: _buildRightDiagram(context)),
              ],
            )
          else
            Column(
              children: [
                _buildRightDiagram(context),
                const SizedBox(height: 24),
                _buildLeftControls(context),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capture Measurements',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Adjust the visual dials to record precise dimensions for the bespoke fitting.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(100),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: CramaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: CramaColors.tertiary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'QUICK LOAD PREVIOUS',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(letterSpacing: 1.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftControls(BuildContext context) {
    return Column(
      children: [
        // Active Measurement Focus Card
        CramaCard(
          hasGlow: true, // Always glowing for active focus
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Chest Circumference',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const Icon(
                    Icons.straighten_rounded,
                    color: CramaColors.tertiary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    _currentMeasurement.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 64,
                      color: CramaColors.tertiary,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'inches',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: CramaColors.tertiary,
                  inactiveTrackColor: CramaColors.surfaceContainerHighest,
                  thumbColor: CramaColors.tertiary,
                  trackHeight: 4.0,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 12.0,
                  ),
                  overlayColor: CramaColors.tertiary.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: _currentMeasurement,
                  min: 30.0,
                  max: 60.0,
                  divisions: 60,
                  onChanged: (value) {
                    setState(() {
                      _currentMeasurement = value;
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '30"',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '60"',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Pending Measurements List
        CramaCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PENDING MEASUREMENTS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              _buildMeasurementListItem(
                'Shoulder Width',
                'Point to point',
                '18.0"',
              ),
              _buildMeasurementListItem(
                'Sleeve Length',
                'Shoulder seam to cuff',
                '--',
              ),
              _buildMeasurementListItem(
                'Waist',
                'Natural waistline',
                '--',
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMeasurementListItem(
    String title,
    String subtitle,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: value == '--'
                      ? CramaColors.onSurfaceVariant
                      : CramaColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.edit_rounded,
                size: 16,
                color: CramaColors.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightDiagram(BuildContext context) {
    return CramaCard(
      padding: EdgeInsets.zero,
      child: Container(
        height: 600,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          // Fallback solid color representing the mannequin area
          color: const Color(0xFF07111D),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Opacity(
              opacity: 0.2,
              child: Icon(
                Icons.accessibility_new_rounded,
                size: 400,
                color: Colors.white,
              ),
            ),
            // Mock Measurement Points
            _buildMeasurementPoint(
              const Alignment(0.0, -0.4),
              isActive: true,
            ), // Chest
            _buildMeasurementPoint(const Alignment(-0.25, -0.6)), // Shoulder L
            _buildMeasurementPoint(const Alignment(0.25, -0.6)), // Shoulder R
            _buildMeasurementPoint(const Alignment(0.0, 0.1)), // Waist
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementPoint(Alignment alignment, {bool isActive = false}) {
    return Align(
      alignment: alignment,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: isActive ? 24 : 16,
        height: isActive ? 24 : 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? CramaColors.tertiary : CramaColors.surface,
          border: Border.all(
            color: isActive ? CramaColors.surface : CramaColors.primary,
            width: 2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: CramaColors.tertiary.withValues(alpha: 0.5),
                    blurRadius: 15,
                    spreadRadius: 5,
                  ),
                ]
              : [],
        ),
      ),
    );
  }
}
