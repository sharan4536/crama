import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'widgets/transactional_header.dart';
import 'steps/choose_customer_step.dart';
import 'steps/select_garment_step.dart';
import 'steps/capture_measurements_step.dart';

class NewOrderFlow extends StatefulWidget {
  const NewOrderFlow({super.key});

  @override
  State<NewOrderFlow> createState() => _NewOrderFlowState();
}

class _NewOrderFlowState extends State<NewOrderFlow> {
  final PageController _pageController = PageController();
  int _currentStep = 1;
  final int _totalSteps =
      3; // Simplified for this demo (Customer, Garment, Measurements)

  void _nextStep() {
    if (_currentStep < _totalSteps) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Background Gradient (from HTML)
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -1.0),
                radius: 1.5,
                colors: [
                  Color(0xFF0A1F30), // Tinted background for the flow
                  CramaColors.background,
                ],
              ),
            ),
          ),

          // Steps Pager
          PageView(
            controller: _pageController,
            physics:
                const NeverScrollableScrollPhysics(), // Prevent swipe, force button navigation
            onPageChanged: (index) {
              setState(() {
                _currentStep = index + 1;
              });
            },
            children: [
              ChooseCustomerStep(onContinue: _nextStep),
              SelectGarmentStep(onContinue: _nextStep),
              CaptureMeasurementsStep(
                onContinue: () {
                  // Final submission or next step
                },
              ),
            ],
          ),

          // Sticky Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: TransactionalHeader(
              title: 'New Order',
              currentStep: _currentStep,
              totalSteps: 5, // The HTML said Step x of 5
              onBack: _prevStep,
              onClose: () => Navigator.of(context).pop(),
              onSaveDraft: _currentStep == 1 ? () {} : null,
            ),
          ),
        ],
      ),
    );
  }
}
