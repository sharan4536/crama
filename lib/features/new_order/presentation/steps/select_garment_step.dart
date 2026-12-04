import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'package:crama/shared/widgets/crama_selectable_card.dart';
import 'package:crama/shared/widgets/crama_button.dart';

class SelectGarmentStep extends StatefulWidget {
  final VoidCallback onContinue;

  const SelectGarmentStep({super.key, required this.onContinue});

  @override
  State<SelectGarmentStep> createState() => _SelectGarmentStepState();
}

class _SelectGarmentStepState extends State<SelectGarmentStep> {
  int _selectedCategoryIndex = 0;
  int? _selectedGarmentIndex;

  final List<String> _categories = [
    'Bespoke Gown',
    'Tailored Suit',
    'Leather Goods',
    'Outerwear',
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(
            top: 120, // Account for Header
            bottom: 160, // Account for Footer
            left: isDesktop ? 48.0 : 20.0,
            right: isDesktop ? 48.0 : 20.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 48),
              _buildCategoryScroll(context),
              const SizedBox(height: 48),
              _buildGarmentGrid(context, isDesktop),
            ],
          ),
        ),

        // Bottom Action Bar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomBar(context, isDesktop),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Garment',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 16),
        Text(
          'Choose the foundation for your client\'s bespoke piece. All base patterns are pre-calibrated for high-fidelity adjustments.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildCategoryScroll(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_categories.length, (index) {
          final isActive = _selectedCategoryIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: () => setState(() => _selectedCategoryIndex = index),
              borderRadius: BorderRadius.circular(100),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? CramaColors.tertiary.withValues(alpha: 0.1)
                      : Colors.transparent,
                  border: Border.all(
                    color: isActive
                        ? CramaColors.tertiary
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  _categories[index],
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isActive
                        ? CramaColors.onSurface
                        : CramaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGarmentGrid(BuildContext context, bool isDesktop) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 3 : 1,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      childAspectRatio: 0.8,
      children: [
        _buildGarmentCard(
          index: 0,
          title: 'A-Line Silhouette',
          description:
              'Classic structured bodice with a flowing skirt. Optimal for heavy silks and structured taffeta.',
        ),
        _buildGarmentCard(
          index: 1,
          title: 'Mermaid Silhouette',
          description:
              'Form-fitting through the torso and hips, flaring below the knee. High precision measurements required.',
        ),
        _buildGarmentCard(
          index: 2,
          title: 'Architectural Ballgown',
          description:
              'Dramatic volume with structured, geometric pleating. Ideal for grand events.',
        ),
      ],
    );
  }

  Widget _buildGarmentCard({
    required int index,
    required String title,
    required String description,
  }) {
    final isSelected = _selectedGarmentIndex == index;

    return CramaSelectableCard(
      isSelected: isSelected,
      onTap: () => setState(() => _selectedGarmentIndex = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: CramaColors.surfaceContainerLowest,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                image: const DecorationImage(
                  // Placeholder for the 3D rendered gowns
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida/AP1WRLujwy4sUHL3Jy4FX93DyrgGqAs5djKlTc2rHTPlLC8-U4Nvf-jl0FSvF9k5SMvO51tznnpd1tqWapFbIMYYA21LJlodobuZEoKwgrgFLdZGT9IZJYuFXEatmBPrF1qn66zhirmgYcJZSqbRu6hONnvtb35631GnpwnJqiJ6A6V3M10hZaZ8EmZewWaKzVAiG2E4PrgvaLmxfs8u43GFRXvWu676V_ZAalX-FZ39Ez_brr7rPAzs1hlelwY',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xFF0A0A0B).withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isSelected
                        ? CramaColors.tertiary
                        : CramaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 24.0,
      ),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainerLow.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 300,
            child: CramaButton(
              label: 'Continue to Measurements',
              icon: Icons.arrow_forward_rounded,
              onPressed: _selectedGarmentIndex != null
                  ? widget.onContinue
                  : () {},
              type: _selectedGarmentIndex != null
                  ? CramaButtonType.primary
                  : CramaButtonType.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
