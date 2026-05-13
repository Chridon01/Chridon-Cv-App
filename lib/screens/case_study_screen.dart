import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/case_studies.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

/// Long-form project deep-dive. Pushed via go_router at `/projects/:slug`.
/// Hero-animates the title block from the project card on the Projects tab.
class CaseStudyScreen extends StatelessWidget {
  final String slug;

  const CaseStudyScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    final cs = caseStudyFor(slug);
    if (cs == null) {
      return _NotFound(slug: slug);
    }
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AnimatedBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              pinned: false,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: _BackButton(onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                }),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad + 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate.fixed([
                  Hero(
                    tag: 'project-${cs.slug}',
                    flightShuttleBuilder: _shuttle,
                    child: Material(
                      color: Colors.transparent,
                      child: _CaseHeader(cs: cs),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionBlock(
                    label: 'PROBLEM',
                    body: cs.problem,
                    accent: AppTheme.accentOrange,
                  ),
                  _SectionBlock(
                    label: 'APPROACH',
                    body: cs.approach,
                    accent: AppTheme.accentBlue,
                  ),
                  if (cs.architectureBullets.isNotEmpty)
                    _ArchitectureBlock(bullets: cs.architectureBullets),
                  _SectionBlock(
                    label: 'RESULT',
                    body: cs.result,
                    accent: AppTheme.accentCyan,
                  ),
                  _SectionBlock(
                    label: 'LESSONS',
                    body: cs.lessons,
                    accent: AppTheme.accentBlue,
                  ),
                  const SizedBox(height: 16),
                  _ActionRow(cs: cs),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final Hero toHero = toHeroContext.widget as Hero;
    return Material(color: Colors.transparent, child: toHero.child);
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _CaseHeader extends StatelessWidget {
  final CaseStudy cs;
  const _CaseHeader({required this.cs});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(24),
      enableHover: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Pill(
                label: cs.category,
                color: AppTheme.accentCyan,
              ),
              if (cs.isPrivate) ...[
                const SizedBox(width: 8),
                const _Pill(
                  label: 'Private',
                  color: AppTheme.accentOrange,
                  icon: Icons.lock_rounded,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  cs.accent.withValues(alpha: 0.9),
                  cs.accent.withValues(alpha: 0.4),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: cs.accent.withValues(alpha: 0.35),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Icon(cs.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            cs.displayTitle,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 8),
          Text(
            cs.tagline,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                cs.highlightedTech.map((t) => TechTag(label: t, small: true)).toList(),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Pill({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Body sections ───────────────────────────────────────────────────────────

class _SectionBlock extends StatelessWidget {
  final String label;
  final String body;
  final Color accent;
  const _SectionBlock(
      {required this.label, required this.body, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (body.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 14, color: accent),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accent,
                  letterSpacing: 1.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ArchitectureBlock extends StatelessWidget {
  final List<String> bullets;
  const _ArchitectureBlock({required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 14, color: AppTheme.accentBlue),
              const SizedBox(width: 10),
              const Text(
                'ARCHITECTURE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentBlue,
                  letterSpacing: 1.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8, right: 12),
                    child: Icon(Icons.circle,
                        size: 6, color: AppTheme.accentCyan),
                  ),
                  Expanded(
                    child: Text(b,
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final CaseStudy cs;
  const _ActionRow({required this.cs});

  @override
  Widget build(BuildContext context) {
    final repoUrl = cs.repoUrlOverride ??
        (cs.isPrivate ? null : 'https://github.com/Chridon01/${cs.slug}');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          if (repoUrl != null)
            PrimaryButton(
              label: 'View on GitHub',
              icon: Icons.code_rounded,
              onTap: () => _open(repoUrl),
            ),
          if (cs.liveUrl != null)
            SecondaryButton(
              label: 'Live demo',
              icon: Icons.open_in_new_rounded,
              onTap: () => _open(cs.liveUrl!),
            ),
          SecondaryButton(
            label: 'Back to Projects',
            icon: Icons.arrow_back_rounded,
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _open(String url) async {
    HapticFeedback.selectionClick();
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

// ─── Back button ─────────────────────────────────────────────────────────────

class _BackButton extends StatefulWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1, end: 0.88).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.glassFill,
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: AppTheme.textPrimary, size: 20),
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  final String slug;
  const _NotFound({required this.slug});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BackButton(onTap: () => context.go('/')),
                const SizedBox(height: 40),
                Text('Project not found',
                    style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 8),
                Text(
                  'No case study exists for "$slug".',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Back to portfolio',
                  icon: Icons.home_rounded,
                  onTap: () => context.go('/'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
