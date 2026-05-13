import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../models/portfolio_models.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

// ─── Skill data ──────────────────────────────────────────────────────────────
// Honest proficiency levels. Three categories mirror the career arc:
// IT Systems (deep) → Security (certified) → Software Dev (growing).
// Colour ramp: ≥ 88% Cyan, ≥ 75% Blue, else Amber.
//
// Each skill carries `evidence` — concrete proof points (certs, roles,
// shipped projects, courses) that back the proficiency claim. Project
// evidence chips deep-link via go_router into the matching case study.

class _SkillGroup {
  final String label;
  final IconData icon;
  final Color color;
  final List<SkillModel> skills;

  const _SkillGroup({
    required this.label,
    required this.icon,
    required this.color,
    required this.skills,
  });
}

const _itSystems = [
  SkillModel(
    name: 'Hardware Diagnosis & Repair',
    proficiency: 0.95,
    category: 'IT Systems',
    iconPath: '🖥️',
    evidence: [
      SkillEvidence(label: 'Warranty Technician @ current role', kind: EvidenceKind.role),
      SkillEvidence(label: 'IT Support Engineer (2yrs)', kind: EvidenceKind.role),
      SkillEvidence(label: 'HP Certified', kind: EvidenceKind.cert),
      SkillEvidence(label: 'Dell Certified', kind: EvidenceKind.cert),
    ],
  ),
  SkillModel(
    name: 'Printer & LaserJet Service',
    proficiency: 0.92,
    category: 'IT Systems',
    iconPath: '🖨️',
    evidence: [
      SkillEvidence(label: 'Maxes Office Machines', kind: EvidenceKind.role),
      SkillEvidence(label: 'HP LaserJet Service', kind: EvidenceKind.cert),
    ],
  ),
  SkillModel(
    name: 'Warranty Management',
    proficiency: 0.90,
    category: 'IT Systems',
    iconPath: '📋',
    evidence: [
      SkillEvidence(label: 'Current role · daily', kind: EvidenceKind.role),
      SkillEvidence(label: 'HP Warranty Process', kind: EvidenceKind.cert),
    ],
  ),
  SkillModel(
    name: 'Windows Administration',
    proficiency: 0.88,
    category: 'IT Systems',
    iconPath: '🪟',
    evidence: [
      SkillEvidence(label: 'CompTIA A+ (2024)', kind: EvidenceKind.cert),
      SkillEvidence(label: 'IT Support Engineer', kind: EvidenceKind.role),
    ],
  ),
  SkillModel(
    name: 'Network Troubleshooting',
    proficiency: 0.82,
    category: 'IT Systems',
    iconPath: '🌐',
    evidence: [
      SkillEvidence(label: 'CompTIA A+ Networking', kind: EvidenceKind.cert),
      SkillEvidence(label: 'On-site IT support', kind: EvidenceKind.role),
    ],
  ),
];

const _security = [
  SkillModel(
    name: 'CompTIA A+ (2024)',
    proficiency: 0.95,
    category: 'Security',
    iconPath: '🛡️',
    evidence: [
      SkillEvidence(label: 'CompTIA Certified 2024', kind: EvidenceKind.cert),
    ],
  ),
  SkillModel(
    name: 'Cyber Security (NQF 5)',
    proficiency: 0.85,
    category: 'Security',
    iconPath: '🔒',
    evidence: [
      SkillEvidence(label: 'NIT Cybersecurity Diploma', kind: EvidenceKind.cert),
      SkillEvidence(label: 'NQF Level 5', kind: EvidenceKind.course),
    ],
  ),
  SkillModel(
    name: 'DSP Security & Privacy',
    proficiency: 0.80,
    category: 'Security',
    iconPath: '🔍',
    evidence: [
      SkillEvidence(label: 'DSP Coursework', kind: EvidenceKind.course),
    ],
  ),
  SkillModel(
    name: 'Audit & Documentation',
    proficiency: 0.88,
    category: 'Security',
    iconPath: '📑',
    evidence: [
      SkillEvidence(label: 'Warranty audit trails', kind: EvidenceKind.role),
      SkillEvidence(label: 'Ticket reproduction discipline', kind: EvidenceKind.role),
    ],
  ),
];

const _software = [
  SkillModel(
    name: 'Flutter',
    proficiency: 0.76,
    category: 'Software Dev',
    iconPath: '🐦',
    evidence: [
      SkillEvidence(
        label: 'Chridon CV App',
        kind: EvidenceKind.project,
        projectSlug: 'chridon-cv-app',
      ),
      SkillEvidence(label: 'Material 3 + dart:ui', kind: EvidenceKind.project),
    ],
  ),
  SkillModel(
    name: 'Dart',
    proficiency: 0.73,
    category: 'Software Dev',
    iconPath: '🎯',
    evidence: [
      SkillEvidence(
        label: 'Portfolio app (this build)',
        kind: EvidenceKind.project,
        projectSlug: 'chridon-cv-app',
      ),
    ],
  ),
  SkillModel(
    name: 'Git & Version Control',
    proficiency: 0.82,
    category: 'Software Dev',
    iconPath: '🔧',
    evidence: [
      SkillEvidence(label: 'github.com/Chridon01', kind: EvidenceKind.project),
      SkillEvidence(label: 'GDSC Bootcamp', kind: EvidenceKind.course),
    ],
  ),
  SkillModel(
    name: 'REST APIs',
    proficiency: 0.78,
    category: 'Software Dev',
    iconPath: '🔌',
    evidence: [
      SkillEvidence(
        label: 'GitHub API client',
        kind: EvidenceKind.project,
        projectSlug: 'chridon-cv-app',
      ),
      SkillEvidence(
        label: 'Renovtech (Supabase REST)',
        kind: EvidenceKind.project,
        projectSlug: 'renovtech',
      ),
      SkillEvidence(
        label: 'Client-Contact (PHP/MySQL)',
        kind: EvidenceKind.project,
        projectSlug: 'client-contact',
      ),
    ],
  ),
];

const _learningNow = ['Riverpod', 'GoRouter', 'CI / CD', 'Firebase'];

final _skillGroups = [
  _SkillGroup(
    label: 'IT Systems',
    icon: Icons.computer_rounded,
    color: AppTheme.accentCyan,
    skills: _itSystems,
  ),
  _SkillGroup(
    label: 'Security',
    icon: Icons.security_rounded,
    color: AppTheme.accentBlue,
    skills: _security,
  ),
  _SkillGroup(
    label: 'Software Dev',
    icon: Icons.code_rounded,
    color: AppTheme.accentOrange,
    skills: _software,
  ),
];

// Colour ramp following Obsidian Glass spec
Color _barColor(double p) {
  if (p >= 0.88) return AppTheme.accentCyan;
  if (p >= 0.75) return AppTheme.accentBlue;
  return AppTheme.accentOrange;
}

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlideIn(
            child: SectionHeading(
              eyebrow: 'Expertise',
              title: 'Skills &\nExperience',
              subtitle:
                  'Deep IT roots, security mindset, building software on top.',
            ),
          ),
          const SizedBox(height: 48),
          ..._skillGroups.asMap().entries.map((e) => FadeSlideIn(
                delay: Duration(milliseconds: 80 * e.key),
                child: _SkillGroupSection(group: e.value),
              )),
          const SizedBox(height: 32),
          const FadeSlideIn(
            delay: Duration(milliseconds: 320),
            child: _LearningRow(),
          ),
        ],
      ),
    );
  }
}

class _SkillGroupSection extends StatelessWidget {
  final _SkillGroup group;

  const _SkillGroupSection({required this.group});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Icon(group.icon, size: 16, color: group.color),
                const SizedBox(width: 8),
                Text(
                  group.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: group.color,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ),
          ...group.skills.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    delay: Duration(milliseconds: 40 * e.key),
                    child: _SkillBar(skill: e.value),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// Slim horizontal bar — easier to scan than grid cards on mobile.
// Below the bar, a row of evidence chips proves the proficiency claim.
class _SkillBar extends StatelessWidget {
  final SkillModel skill;

  const _SkillBar({required this.skill});

  @override
  Widget build(BuildContext context) {
    final color = _barColor(skill.proficiency);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 14,
      enableHover: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(skill.iconPath, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            skill.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${(skill.proficiency * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _AnimatedBar(proficiency: skill.proficiency, color: color),
                  ],
                ),
              ),
            ],
          ),
          if (skill.evidence.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: skill.evidence
                    .map((e) => _EvidenceChip(evidence: e))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Evidence chip ───────────────────────────────────────────────────────────
// Color/icon by kind. Tappable when it deep-links to a case study or URL.

class _EvidenceChip extends StatelessWidget {
  final SkillEvidence evidence;
  const _EvidenceChip({required this.evidence});

  static const _kindStyle = {
    EvidenceKind.cert: (Icons.verified_rounded, AppTheme.accentCyan),
    EvidenceKind.project: (Icons.code_rounded, AppTheme.accentBlue),
    EvidenceKind.role: (Icons.work_outline_rounded, AppTheme.accentOrange),
    EvidenceKind.course: (Icons.school_rounded, AppTheme.accentBlue),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _kindStyle[evidence.kind]!;
    final tappable =
        evidence.projectSlug != null || evidence.url != null;

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 5),
          Text(
            evidence.label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
          if (tappable) ...[
            const SizedBox(width: 4),
            Icon(Icons.arrow_outward_rounded, size: 10, color: color),
          ],
        ],
      ),
    );

    if (!tappable) return chip;

    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: () async {
        HapticFeedback.selectionClick();
        if (evidence.projectSlug != null) {
          context.push('/projects/${evidence.projectSlug}');
        } else if (evidence.url != null) {
          await launchUrl(Uri.parse(evidence.url!),
              mode: LaunchMode.externalApplication);
        }
      },
      child: chip,
    );
  }
}

class _LearningRow extends StatelessWidget {
  const _LearningRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 24, height: 2, decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
            const SizedBox(width: 10),
            const Text(
              'CURRENTLY LEARNING',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentOrange,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _learningNow
              .map((t) => _LearningChip(label: t))
              .toList(),
        ),
      ],
    );
  }
}

class _LearningChip extends StatefulWidget {
  final String label;
  const _LearningChip({required this.label});

  @override
  State<_LearningChip> createState() => _LearningChipState();
}

class _LearningChipState extends State<_LearningChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.accentOrange.withValues(alpha: 0.06 + 0.04 * _ctrl.value),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: AppTheme.accentOrange.withValues(alpha: 0.25 + 0.15 * _ctrl.value),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentOrange.withValues(alpha: 0.6 + 0.4 * _ctrl.value),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentOrange,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedBar extends StatefulWidget {
  final double proficiency;
  final Color color;

  const _AnimatedBar({required this.proficiency, required this.color});

  @override
  State<_AnimatedBar> createState() => _AnimatedBarState();
}

class _AnimatedBarState extends State<_AnimatedBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _widthAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _widthAnim = Tween<double>(begin: 0, end: widget.proficiency).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutExpo),
    );
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _widthAnim,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 4,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                Container(
                  height: 4,
                  width: constraints.maxWidth * _widthAnim.value,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [widget.color, widget.color.withValues(alpha: 0.5)],
                    ),
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
