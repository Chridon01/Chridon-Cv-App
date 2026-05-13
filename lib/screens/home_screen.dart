import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../widgets/common_widgets.dart';
import '../sections/hero_section.dart';
import '../sections/journey_section.dart';
import '../sections/skills_section.dart';
import '../sections/projects_section.dart';
import '../sections/contact_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _activeNav = 0;

  void _switchTab(int index) {
    if (_activeNav != index) {
      setState(() => _activeNav = index);
    }
  }

  Widget _page(Widget section, {bool withFooter = false}) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return SingleChildScrollView(
      key: ValueKey(_activeNav),
      padding: EdgeInsets.only(
        top: 56,
        bottom: 80 + bottomPad + 24,
      ),
      child: Column(
        children: [
          section,
          if (withFooter) const _Footer(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final pages = <Widget>[
      _page(
        HeroSection(
          onViewProjects: () => _switchTab(3),
          onContact: () => _switchTab(4),
        ),
        withFooter: true,
      ),
      _page(const JourneySection()),
      _page(const SkillsSection()),
      _page(const ProjectsSection()),
      _page(const ContactSection()),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AnimatedBackground(
        child: Stack(
          children: [
            // Sections live in their own RepaintBoundary so the animated
            // background never invalidates section paint and vice-versa.
            RepaintBoundary(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
                child: pages[_activeNav],
              ),
            ),

            // Bottom floating dock — isolated paint layer so dock hover/press
            // animations never repaint the section behind it.
            Positioned(
              bottom: bottomPad + 16,
              left: 32,
              right: 32,
              child: RepaintBoundary(
                child: _BottomDock(
                  activeIndex: _activeNav,
                  onTap: _switchTab,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomDock extends StatelessWidget {
  final int activeIndex;
  final void Function(int) onTap;

  const _BottomDock({required this.activeIndex, required this.onTap});

  static const _items = [
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.timeline_rounded, label: 'Journey'),
    (icon: Icons.bolt_rounded, label: 'Skills'),
    (icon: Icons.grid_view_rounded, label: 'Projects'),
    (icon: Icons.mail_outline_rounded, label: 'Contact'),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppTheme.glassFill,
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(color: AppTheme.glassBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _items.asMap().entries.map((e) {
                return Expanded(
                  child: _DockItem(
                    icon: e.value.icon,
                    label: e.value.label,
                    isActive: e.key == activeIndex,
                    onTap: () => onTap(e.key),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_DockItem> createState() => _DockItemState();
}

class _DockItemState extends State<_DockItem>
    with TickerProviderStateMixin {
  late AnimationController _activeCtrl;
  late AnimationController _pressCtrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _activeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    // Press: scale-90 on tap-down, matching active:scale-90 from the designs
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );
    if (widget.isActive) _activeCtrl.forward();
  }

  @override
  void didUpdateWidget(_DockItem old) {
    super.didUpdateWidget(old);
    if (widget.isActive != old.isActive) {
      widget.isActive ? _activeCtrl.forward() : _activeCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _activeCtrl.dispose();
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedBuilder(
          animation: Listenable.merge([_activeCtrl, _scale]),
          builder: (_, __) {
            final t = _activeCtrl.value;
            final iconColor = Color.lerp(
              AppTheme.textMuted,
              AppTheme.accentCyan,
              t,
            )!;
            return Transform.scale(
              scale: _scale.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, color: iconColor, size: 22),
                  const SizedBox(height: 3),
                  // Cyan glow indicator dot underneath active icon
                  AnimatedOpacity(
                    opacity: widget.isActive ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accentCyan,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentCyan.withValues(alpha: 0.8),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          const GradientDivider(),
          const SizedBox(height: 28),
          // Tech philosophy — the hire signal
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppTheme.accentCyan.withValues(alpha: 0.04),
              border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.format_quote_rounded,
                    color: AppTheme.accentCyan, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'I treat software like I treated tickets: '
                    'reproduce, root-cause, document, automate.',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GradientText(
                'CP.',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
                gradient: const LinearGradient(
                  colors: [AppTheme.accentBlue, AppTheme.accentCyan],
                ),
              ),
              Flexible(
                child: Text(
                  '© ${DateTime.now().year} Chridon Panizza',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: const [
              _FooterChip(label: 'Built with Flutter'),
              _FooterChip(label: '60 fps'),
              _FooterChip(label: 'Android + Web'),
              _FooterChip(label: 'May 2026'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FooterChip extends StatelessWidget {
  final String label;
  const _FooterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9999),
        color: AppTheme.outlineVariant.withValues(alpha: 0.2),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          color: AppTheme.textMuted,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
