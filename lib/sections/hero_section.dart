import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

/// Hero section — first impression. Optimized for the recruiter 5-second scan:
/// who -> what -> why hire -> proof -> next action.
class HeroSection extends StatefulWidget {
  final VoidCallback? onViewProjects;
  final VoidCallback? onContact;

  const HeroSection({
    super.key,
    this.onViewProjects,
    this.onContact,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _cursorCtrl;

  @override
  void initState() {
    super.initState();
    _cursorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530), // matches macOS cursor blink
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlideIn(
            delay: Duration(milliseconds: 40),
            child: _BrandMark(),
          ),
          const SizedBox(height: 28),
          const FadeSlideIn(
            delay: Duration(milliseconds: 60),
            child: _ProfilePortrait(),
          ),
          const SizedBox(height: 28),
          const FadeSlideIn(
            delay: Duration(milliseconds: 80),
            child: _AvailabilityBadge(),
          ),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: Text(
              "Hi, I'm",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 4),
          FadeSlideIn(
            delay: const Duration(milliseconds: 220),
            child: GradientText(
              'Chridon\nPanizza',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.96,
                height: 1.1,
              ),
              gradient: const LinearGradient(
                colors: [AppTheme.accentBlue, AppTheme.accentCyan],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'Systems-focused software engineer',
                    style:
                        Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _cursorCtrl,
                  builder: (_, __) => Opacity(
                    opacity: _cursorCtrl.value,
                    child: const Text(
                      ' |',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w300,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 380),
            child: Text(
              'IT support, hardware diagnostics, and cybersecurity discipline, '
              'applied to code. I ship Flutter apps and full-stack systems with '
              'the same rigor I brought to triaging tickets and warranty repairs.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 24),
          const FadeSlideIn(
            delay: Duration(milliseconds: 460),
            child: _CredentialChips(),
          ),
          const SizedBox(height: 32),
          FadeSlideIn(
            delay: const Duration(milliseconds: 540),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                PrimaryButton(
                  label: 'View Projects',
                  icon: Icons.arrow_forward_rounded,
                  onTap: widget.onViewProjects ?? () {},
                ),
                SecondaryButton(
                  label: 'Get in Touch',
                  icon: Icons.mail_outline_rounded,
                  onTap: widget.onContact ?? () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const FadeSlideIn(
            delay: Duration(milliseconds: 620),
            child: _ProofRow(),
          ),
          const SizedBox(height: 32),
          FadeSlideIn(
            delay: const Duration(milliseconds: 700),
            child: _ProfileCard(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Availability badge — pulsing green dot, conversion trigger
// ─────────────────────────────────────────────────────────────────────────────

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge();

  static const _green = Color(0xFF4ADE80);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(
              color: _green.withValues(alpha: 0.30),
              width: 1,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingDot(color: _green),
              SizedBox(width: 8),
              Text(
                'Available for hire · booking 1 role',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _green,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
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
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color:
                  widget.color.withValues(alpha: 0.3 + 0.5 * _ctrl.value),
              blurRadius: 6 + 6 * _ctrl.value,
              spreadRadius: 1 * _ctrl.value,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Credential chips — authority signal (real, verifiable creds)
// ─────────────────────────────────────────────────────────────────────────────

class _CredentialChips extends StatelessWidget {
  const _CredentialChips();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _CredChip(
          label: 'CompTIA A+',
          icon: Icons.verified_rounded,
          color: AppTheme.accentCyan,
        ),
        _CredChip(
          label: 'Cybersecurity Dip.',
          icon: Icons.security_rounded,
          color: AppTheme.accentBlue,
        ),
        _CredChip(
          label: 'HP & Dell Certified',
          icon: Icons.build_rounded,
          color: AppTheme.accentOrange,
        ),
      ],
    );
  }
}

class _CredChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _CredChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(
              color: color.withValues(alpha: 0.30),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Proof row — replaces vanity stats with honest, recruiter-friendly signals
// ─────────────────────────────────────────────────────────────────────────────

class _ProofRow extends StatelessWidget {
  const _ProofRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _ProofItem(value: '15+', label: 'Certs'),
        _ProofDivider(),
        _ProofItem(value: '2+', label: 'Yrs IT'),
        _ProofDivider(),
        _ProofItem(value: '1', label: 'Mission'),
      ],
    );
  }
}

class _ProofItem extends StatelessWidget {
  final String value;
  final String label;

  const _ProofItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientText(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
          gradient: const LinearGradient(
            colors: [AppTheme.accentBlue, AppTheme.accentCyan],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ProofDivider extends StatelessWidget {
  const _ProofDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      color: AppTheme.outlineVariant,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile card — name, role, current focus
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 28,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.accentBlue, AppTheme.accentCyan],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentCyan.withValues(alpha: 0.35),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'CP',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chridon Panizza',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Building smart systems with Flutter',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.accentCyan,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                const Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    TechTag(label: 'Flutter'),
                    TechTag(label: 'Dart', color: AppTheme.accentBlue),
                    TechTag(label: 'Security', color: AppTheme.accentOrange),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accentCyan.withValues(alpha: 0.1),
              border: Border.all(
                  color: AppTheme.accentCyan.withValues(alpha: 0.3), width: 1),
            ),
            child: const Icon(Icons.verified_rounded,
                color: AppTheme.accentCyan, size: 18),
          ),
        ],
      ),
    );
  }
}

// ─── Brand mark ──────────────────────────────────────────────────────────────
// Top of the hero: small CP logo seal + "CHRIDON PANIZZA" eyebrow + portfolio
// version. Reads as a branded letterhead, not a stuck-on image.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.surfaceContLow,
            border: Border.all(
                color: AppTheme.accentCyan.withValues(alpha: 0.35), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentCyan.withValues(alpha: 0.35),
                blurRadius: 18,
                spreadRadius: -4,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'CHRIDON PANIZZA',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentCyan,
                letterSpacing: 2.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Portfolio · v1.0',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Large circular portrait card for the hero. The picture is the first thing
/// a recruiter sees so it gets a deliberate frame: cyan ring, soft outer glow,
/// inner gradient halo, and a subtle pulse on first paint.
class _ProfilePortrait extends StatelessWidget {
  const _ProfilePortrait();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.accentCyan, AppTheme.accentBlue],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentCyan.withValues(alpha: 0.45),
              blurRadius: 30,
              spreadRadius: -4,
            ),
            BoxShadow(
              color: AppTheme.accentBlue.withValues(alpha: 0.30),
              blurRadius: 60,
              spreadRadius: -10,
            ),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.background,
          ),
          padding: const EdgeInsets.all(3),
          child: ClipOval(
            child: Image.asset(
              'assets/profile.jpg',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }
}
