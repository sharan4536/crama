import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';

class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: CramaColors.onSurfaceVariant,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 48.0 : 20.0,
          vertical: 32.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                const SizedBox(height: 32),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 8,
                        child: Column(
                          children: [
                            _buildAttendance(context),
                            const SizedBox(height: 24),
                            _buildDirectory(context),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            _buildEfficiencyGauge(context),
                            const SizedBox(height: 24),
                            _buildDailyTimeline(context),
                            const SizedBox(height: 24),
                            _buildPayrollSummary(context),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildAttendance(context),
                      const SizedBox(height: 24),
                      _buildDirectory(context),
                      const SizedBox(height: 24),
                      _buildEfficiencyGauge(context),
                      const SizedBox(height: 24),
                      _buildDailyTimeline(context),
                      const SizedBox(height: 24),
                      _buildPayrollSummary(context),
                    ],
                  ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'STAFF CORE',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(letterSpacing: 2),
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: const DecorationImage(
              image: NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBoL55Y0f_nOHTdPxbXyCpOBlAVVTM0kN3Tt8sStaazO4jdcnn0_HDw8PVg534XpgPXtkLhmpm05m0BzGEo0_kuOjhR7coAObz9VvUxgV-jOlOfYr6BK72ziK054rbfme7CMlXNvXn8tuh5DSNnmjNyUL5f0aPq7H44npX16LyofvqpmYUseoyuZjO6VSg_gJPD4komds9gkcFwOe5iZwBT8MOKlwm5Tm-Mnqfhczop7hkC1G0AE4kC',
              ),
              fit: BoxFit.cover,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
        ),
      ],
    );
  }

  Widget _buildAttendance(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      hasGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Attendance',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
              Row(
                children: [
                  _buildStatusIndicator(
                    context,
                    '14 Present',
                    CramaColors.tertiary,
                    true,
                  ),
                  const SizedBox(width: 16),
                  _buildStatusIndicator(
                    context,
                    '2 Away',
                    CramaColors.outlineVariant,
                    false,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: Stack(
              children: [
                _buildAvatarStack(
                  0,
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuC2cY0Otv3KpF3N4FSlM1cgXFsvfN4vQWYLEcJ0nHe9UOAYdbxfjah2AuFU8YNZSHXTT7QzVXp5PWdqSPL0hs3jViYWiGqhD-DPO1o3Weyie3Aoad6qeb0T-npcGoInSgVz_MgiW94wX2ZuiYKQ3oQCOBte1oafnBCXZmI15MwZG2fcTery4mma8RRMhu8Q3KmVHYIVQxClLPIX4wCrBNZHOgXNlGr-QWCgHL69kQjckbXPGMlZsj9U',
                ),
                _buildAvatarStack(
                  1,
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAkc-w47by5waTHTpB0W4hjV5oxi6hcQjAMB2MW9QqPwvIhaCw1DvzT_nxUoGgXnW_LHlAGylr-8GJTW9ZJtvIBV2_18jMdBCO2yZhcja8QFgV-JXNLoyJMVfouFaN9JP-w1GRRorPrHK7zf7Y51YWgFLu-JRbYOQ5IHT3aOkSVfYLxeBHXE8J2kQel2egfq28ZdQ3lk9iQnRumVXh7VXhEHjCncY5zBG6heqejlKFI_OxafyEPBOl2',
                ),
                _buildAvatarStack(
                  2,
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuBmDUoopWJ5hTU8ed5btjyA48cT7T8S-CMmvqA1DSsxVtX24iNFd7wvmlLUkR7W4VT9grEj0zK-ueWoaG72ablFk59rsKRrn6gm5bqdXo_f3Q7dFRES-2YDsqYmmWyW1WSjXH_tLfg1KpLZoiLUnC0mxj2UlMWGGA33WEQ897_OoZRGPZDesHAOTQLA449_Kas34ZwsHcpAokLKWT0g2R3LaGpA-oJt_82dc74_jvdzWO-B4AkiT21j',
                ),
                _buildAvatarStack(
                  3,
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuD650PP5TGTPYK2eW4hYsP162S-7-m_8nabi5qLa5DXkloOcLBZw6wSySkYDGIivdUox4-4mM2u--3UIVXHa-a4lWWcFLuw0OGGDIbFP0ghuPg-oJhhtcK_PQ8ym8qlrzZspWZOrPuSI9D6ZPTJBwRM9KjySs-VFfEPQyJuY69yOXtzHc-t8iL0k9nQfGjxGB2L3z_x3CyRBbauTi4rWZxtI_Sr-SCwoehRhkTP3FMOtPIX-Ymygxvh',
                ),
                Positioned(
                  left: 4 * 32.0,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CramaColors.surfaceContainerHigh,
                      border: Border.all(
                        color: CramaColors.surfaceContainerLow,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '+10',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(
    BuildContext context,
    String label,
    Color color,
    bool isPulsing,
  ) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: isPulsing
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }

  Widget _buildAvatarStack(int index, String url) {
    return Positioned(
      left: index * 32.0,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: CramaColors.surfaceContainerLow, width: 2),
          image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildDirectory(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Personnel',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 24),
        _buildProfileCard(
          context,
          'Alexander Sterling',
          'Atelier Master',
          '98%',
          '4',
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDSUP8X9vfaMrQuZx2vZH_7ckf-0PZzFZrzVah3V33ukMYOrV_BLobfrNMKyoskf_hw2Z7YEci-nnCZurh8TxDAJBV92gJDU2xiwEjwTytaosaZyf3s5OG4MKtTEQ1fibdN_2pZxGQMmwu20ouSrH6lueZs9w8NjwqjxtVQv9DsnIP9bkbw7B9ImHX43oznZwN0PaomXp88Ru9oVbQrwWkJnDyhhriNMidxw4YK4zGysFCh5hO9xV-1',
        ),
        const SizedBox(height: 24),
        _buildProfileCard(
          context,
          'Elena Rossi',
          'Lead Seamstress',
          '94%',
          '6',
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAXC7KiPCGmqPl7kvLMiLHdvwU8OzL8DMc0ptqo-mECSAYxOnXAOiHL8Z8YFJRsqjRTN0jEjq7Zgh20aEjVFNWl-8ouseJJxxUn7EBd5EBe41v7jLR0DP-6H9RBJArYRbMCarMmfJIFKO7Ktp7AnV5dCMU9DoQmg-55MOBowrwAF5cUqbJgqwGDayx188pHZTzWIfVKfJySn-ZUfLz_jkCCiDeawCN2zwhCvTzlvfmYBh0I0vVaKVRT',
        ),
      ],
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    String name,
    String role,
    String eff,
    String orders,
    String avatarUrl,
  ) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Flex(
        direction: isDesktop ? Axis.horizontal : Axis.vertical,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: isDesktop
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(avatarUrl),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 20),
                  ),
                  Text(
                    role,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 0 : 24),
          Row(
            children: [
              _buildStatMetric(
                context,
                eff,
                'Efficiency',
                CramaColors.tertiary,
              ),
              const SizedBox(width: 16),
              _buildStatMetric(context, orders, 'Orders', CramaColors.primary),
            ],
          ),
          SizedBox(height: isDesktop ? 0 : 24),
          Row(
            children: [
              _buildActionButton(context, Icons.chat_rounded, 'Message', false),
              const SizedBox(width: 8),
              _buildActionButton(
                context,
                Icons.payments_rounded,
                'Payroll',
                true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatMetric(
    BuildContext context,
    String value,
    String label,
    Color valueColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 20, color: valueColor),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    bool isPrimary,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.1)),
        gradient: isPrimary
            ? const LinearGradient(
                colors: [
                  CramaColors.secondaryContainer,
                  CramaColors.surfaceContainerHighest,
                ],
              )
            : null,
        color: isPrimary ? null : CramaColors.surfaceContainerHighest,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: CramaColors.onSurface),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  Widget _buildEfficiencyGauge(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Staff Efficiency',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 32),
          Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 12,
                      color: CramaColors.surfaceContainerHigh,
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: 0.92,
                      strokeWidth: 12,
                      color: CramaColors.tertiary,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '92',
                            style: Theme.of(
                              context,
                            ).textTheme.displayLarge?.copyWith(fontSize: 48),
                          ),
                          Text(
                            '%',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontSize: 24,
                                  color: CramaColors.tertiary,
                                ),
                          ),
                        ],
                      ),
                      Text(
                        'Atelier Avg',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTimeline(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Timeline',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          _buildTimelineItem(
            context,
            '09:00',
            'Morning Briefing (All Staff)',
            null,
            CramaColors.outlineVariant,
            false,
          ),
          _buildTimelineItem(
            context,
            '11:30 - Active',
            'Final Fitting: Vance Gown',
            'Elena Rossi',
            CramaColors.tertiary,
            true,
          ),
          _buildTimelineItem(
            context,
            '14:00',
            'Material Inspection',
            'Alexander Sterling',
            CramaColors.surfaceContainerHighest,
            false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    String time,
    String title,
    String? person,
    Color dotColor,
    bool isPulsing, {
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                  border: Border.all(
                    color: CramaColors.surfaceContainerLow,
                    width: 4,
                  ),
                  boxShadow: isPulsing
                      ? [
                          BoxShadow(
                            color: dotColor.withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    time,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: dotColor),
                  ),
                  const SizedBox(height: 4),
                  Text(title, style: Theme.of(context).textTheme.bodyMedium),
                  if (person != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 14,
                          color: CramaColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          person,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: CramaColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollSummary(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payroll Summary',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Total Payout',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              Text(
                '\$142,500',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.white10),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Pending Incentives',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              Text(
                '\$8,450',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 24,
                  color: CramaColors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  CramaColors.surfaceContainerHighest,
                  CramaColors.surfaceBright,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Generate All Slips',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
