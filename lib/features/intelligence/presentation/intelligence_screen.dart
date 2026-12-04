import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'widgets/typing_indicator.dart';

class IntelligenceScreen extends StatefulWidget {
  const IntelligenceScreen({super.key});

  @override
  State<IntelligenceScreen> createState() => _IntelligenceScreenState();
}

class _IntelligenceScreenState extends State<IntelligenceScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            if (isDesktop) _buildDesktopHeader(context),

            // Chat History
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 48.0 : 20.0,
                  vertical: 32.0,
                ),
                children: [
                  _buildSystemGreeting(context),
                  const SizedBox(height: 32),
                  _buildQuickActions(context),
                  const SizedBox(height: 32),
                  _buildUserMessage(
                    context,
                    "Can you generate a summary of yesterday's high-value transactions and prepare a draft GST report for review?",
                    "09:41 AM",
                  ),
                  const SizedBox(height: 24),
                  _buildAIMessage(context, isTyping: true),
                  const SizedBox(height: 80), // Padding for input area
                ],
              ),
            ),

            // Input Area
            _buildInputArea(context, isDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Intelligence', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: CramaColors.tertiary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: CramaColors.tertiary.withValues(alpha: 0.8),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SYSTEM ACTIVE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.tertiary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSystemGreeting(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            boxShadow: [
              BoxShadow(
                color: CramaColors.tertiary.withValues(alpha: 0.15),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
            image: const DecorationImage(
              image: NetworkImage(
                'https://lh3.googleusercontent.com/aida/AP1WRLt45VZ8mYocKy2Zhk5mn-qmTabpORvIHNZPysjDTCBqvF8mlN1jxVR2d5OYr9XcCiaPENifoiBKebOyDn9YL4elzXI_j9v_BbEk2SIePRtS7ir-9QME-IgwNm9fUalbvRPnWOnTidaAJVjIaluy43_wOmWPjz3jRIrOfh42slysWe60oIZZgRVwGGj70n2PSNUWVuvqtbYm5FSo-jckPUUg6iqEZTuUtwtgYRnnAvXcuFQdp6zJrGyDbQ',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Good morning, Architect.',
          style: Theme.of(context).textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'I am synced and ready. How can we optimize operations today?',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: CramaColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildQuickAction(
          context,
          Icons.receipt_long_rounded,
          'Create Invoice',
        ),
        _buildQuickAction(context, Icons.description_rounded, 'Generate GST'),
        _buildQuickAction(context, Icons.person_add_rounded, 'New Customer'),
        _buildQuickAction(context, Icons.show_chart_rounded, "Today's Revenue"),
      ],
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0B).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: CramaColors.tertiary, size: 20),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildUserMessage(BuildContext context, String text, String time) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: CramaColors.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
            topRight: Radius.circular(8),
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(text, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              time,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: CramaColors.outline),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIMessage(
    BuildContext context, {
    bool isTyping = false,
    String? text,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://lh3.googleusercontent.com/aida/AP1WRLt45VZ8mYocKy2Zhk5mn-qmTabpORvIHNZPysjDTCBqvF8mlN1jxVR2d5OYr9XcCiaPENifoiBKebOyDn9YL4elzXI_j9v_BbEk2SIePRtS7ir-9QME-IgwNm9fUalbvRPnWOnTidaAJVjIaluy43_wOmWPjz3jRIrOfh42slysWe60oIZZgRVwGGj70n2PSNUWVuvqtbYm5FSo-jckPUUg6iqEZTuUtwtgYRnnAvXcuFQdp6zJrGyDbQ',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(32),
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
                topLeft: Radius.circular(8),
              ),
              border: Border.all(
                color: CramaColors.tertiary.withValues(alpha: 0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: CramaColors.tertiary.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: isTyping
                ? const TypingIndicator()
                : Text(
                    text ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(BuildContext context, bool isDesktop) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 48.0 : 20.0,
        16,
        isDesktop ? 48.0 : 20.0,
        isDesktop ? 32.0 : 100.0, // Account for bottom nav on mobile
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            CramaColors.background,
            CramaColors.background.withValues(alpha: 0.9),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: CramaColors.outline,
                ),
                onPressed: () {},
              ),
              Expanded(
                child: TextField(
                  controller: _textController,
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Command Intelligence...',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              if (isDesktop) ...[
                IconButton(
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    color: CramaColors.outline,
                  ),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(
                    Icons.image_outlined,
                    color: CramaColors.outline,
                  ),
                  onPressed: () {},
                ),
              ],
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      CramaColors.primaryFixed,
                      CramaColors.onPrimaryFixedVariant,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.mic_rounded,
                    color: CramaColors.onPrimary,
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
