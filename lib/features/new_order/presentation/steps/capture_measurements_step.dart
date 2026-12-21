import 'package:flutter/material.dart';
import '../../../../core/data/business_models.dart';
import '../../../../shared/widgets/editorial.dart';
import '../../../../shared/widgets/measurement_studio.dart';

class CaptureMeasurementsStep extends StatelessWidget {
  final Garment garment;
  final Map<String, TextEditingController> controllers;
  final VoidCallback? onLoadPrevious;
  final VoidCallback onChanged;
  final bool centimetres;
  final ValueChanged<bool>? onUnitChanged;
  const CaptureMeasurementsStep({
    super.key,
    required this.garment,
    required this.controllers,
    required this.onChanged,
    this.onLoadPrevious,
    this.centimetres = false,
    this.onUnitChanged,
  });
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialHeader(
          eyebrow: 'Made to measure',
          title: 'A perfect fit starts here.',
          subtitle:
              'A little guidance, every step of the way. Select a point on the body to record the measurement.',
        ),
        const SizedBox(height: 24),
        if (garment.requiredMeasurements.isEmpty)
          const Text('This item does not require body measurements.')
        else ...[
          OutlinedButton.icon(
            onPressed: onLoadPrevious,
            icon: const Icon(Icons.history_rounded),
            label: const Text('Load previous measurements'),
          ),
          const SizedBox(height: 24),
          MeasurementStudio(
            key: ValueKey('measurement-studio-${garment.id}'),
            garment: garment,
            controllers: controllers,
            onChanged: onChanged,
            centimetres: centimetres,
            onUnitChanged: onUnitChanged,
          ),
        ],
      ],
    ),
  );
}
