import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

/// Journey / Timeline — narrative section reframing the career arc:
/// IT Support -> Hardware -> Security -> Software.
/// Story beats a skill list every time for a transitioning developer.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  static const _milestones = <_Milestone>[
    _Milestone(
      year: 'NOW',
      role: 'Warranty Technician',
      org: 'Repair-Junction / Mitsumi Distribution',
      lesson:
          'HP & Dell certified. Diagnosing hardware at scale, and building Flutter apps on the side to make the leap to software.',
      icon: Icons.build_rounded,
      color: AppTheme.accentOrange,
      current: true,
    ),
    _Milestone(
      year: '2025',
      role: '15+ Hardware Certifications',
      org: 'HP & Dell Training Academy',
      lesson:
          'HP LaserJet, Dell Client Advanced, DSP Security & Safety. Qualified across the full hardware stack in 3 months.',
      icon: Icons.verified_rounded,
      color: AppTheme.accentCyan,
    ),
    _Milestone(
      year: '2024',
      role: 'IT Support Engineer',
      org: 'Direct Information Technology',
      lesson:
          'Installed and maintained OS, software and systems. Introduced inventory standardisation and preventive maintenance.',
      icon: Icons.support_agent_rounded,
      color: AppTheme.accentBlue,
    ),
    _Milestone(
      year: '2024',
      role: 'CompTIA A+ Certified',
      org: 'CompTIA · valid to Jun 2027',
      lesson:
          'Version 2024, ID COMP001022527757. Foundation cert. Proven, verifiable, and still current.',
      icon: Icons.shield_rounded,
      color: AppTheme.accentCyan,
    ),
    _Milestone(
      year: '2023',
      role: 'Cybersecurity Diploma (NQF 5)',
      org: 'National Institute of Technology, Windhoek',
      lesson:
          'Networking, forensics, incident management and organisational systems security. 75% minimum average.',
      icon: Icons.security_rounded,
      color: AppTheme.accentBlue,
    ),
    _Milestone(
      year: '2022',
      role: 'Google DSC · Java & SQL Bootcamp',
      org: 'GDSC Namibia University of Sci & Tech',
      lesson:
          'First structured programming experience. The moment software went from tool to passion.',
      icon: Icons.code_rounded,
      color: AppTheme.accentCyan,
    ),
    _Milestone(
      year: '2017',
      role: 'Project Manager',
      org: 'Zata Construction & Engineering',
      lesson:
          'Managed multiple large-scale projects simultaneously. Learned that systems fail when communication does.',
      icon: Icons.engineering_rounded,
      color: AppTheme.accentOrange,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlideIn(
            child: SectionHeading(
              eyebrow: 'My Journey',
              title: 'From fixing systems\nto building them.',
              subtitle:
                  'The path from IT support to software engineer wasn\'t a pivot. '
                  'It was the natural next step.',
            ),
          ),
          const SizedBox(height: 40),
          ..._milestones.asMap().entries.map((e) {
            final idx = e.key;
            return FadeSlideIn(
              delay: Duration(milliseconds: 100 + idx * 90),
              child: _TimelineNode(
                milestone: e.value,
                isFirst: idx == 0,
                isLast: idx == _milestones.length - 1,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Milestone {
  final String year;
  final String role;
  final String org;
  final String lesson;
  final IconData icon;
  final Color color;
  final bool current;

  const _Milestone({
    required this.year,
    required this.role,
    required this.org,
    required this.lesson,
    required this.icon,
    required this.color,
    this.current = false,
  });
}

class _TimelineNode extends StatelessWidget {
  final _Milestone milestone;
  final bool isFirst;
  final bool isLast;

  const _TimelineNode({
    required this.milestone,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline rail (icon + connector line)
          SizedBox(
            width: 44,
            child: Column(
              children: [
                _TimelineDot(
                  icon: milestone.icon,
                  color: milestone.color,
                  pulsing: milestone.current,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            milestone.color.withValues(alpha: 0.5),
                            AppTheme.outlineVariant.withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Content card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                borderRadius: 18,
                enableHover: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          milestone.year,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: milestone.color,
                            letterSpacing: 1.2,
                          ),
                        ),
                        if (milestone.current) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: milestone.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color:
                                    milestone.color.withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'NOW',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: milestone.color,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      milestone.role,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      milestone.org,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      milestone.lesson,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineDot extends StatefulWidget {
  final IconData icon;
  final Color color;
  final bool pulsing;

  const _TimelineDot({
    required this.icon,
    required this.color,
    required this.pulsing,
  });

  @override
  State<_TimelineDot> createState() => _TimelineDotState();
}

class _TimelineDotState extends State<_TimelineDot>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;

  @override
  void initState() {
    super.initState();
    if (widget.pulsing) {
      _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.color.withValues(alpha: 0.12),
        border: Border.all(
          color: widget.color.withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: Icon(widget.icon, color: widget.color, size: 18),
    );

    if (_ctrl == null) return dot;

    return AnimatedBuilder(
      animation: _ctrl!,
      builder: (_, __) {
        final t = _ctrl!.value;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.25 + 0.35 * t),
                blurRadius: 10 + 14 * t,
                spreadRadius: 1 + 2 * t,
              ),
            ],
          ),
          child: dot,
        );
      },
    );
  }
}
