import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Obsidian Glass animated background — deep obsidian base with
/// slowly drifting Electric Blue / Neon Cyan radial orbs.
class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _orb1Ctrl;
  late AnimationController _orb2Ctrl;

  @override
  void initState() {
    super.initState();
    _orb1Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _orb2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orb1Ctrl.dispose();
    _orb2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base + orbs + dot grid live in their own layer so foreground
        // content (sections, cards) never invalidates the background and
        // vice-versa. Orbs animate continuously at 60fps; isolating them
        // keeps the rest of the tree at 0 repaints/frame when idle.
        Positioned.fill(
          child: RepaintBoundary(
            child: Stack(
              children: [
                // Base — Deep Obsidian
                const ColoredBox(color: AppTheme.background),

                // Orb 1 — Electric Blue (top-left). AnimatedBuilder wraps only
                // Transform so Positioned parent-data isn't rebuilt 60×/sec.
                Positioned(
                  top: -140,
                  left: -100,
                  child: AnimatedBuilder(
                    animation: _orb1Ctrl,
                    builder: (_, child) {
                      final t = Curves.easeInOut.transform(_orb1Ctrl.value);
                      return Transform.translate(
                        offset: Offset(60 * t, 80 * t),
                        child: child,
                      );
                    },
                    child: _Orb(
                      size: 420,
                      color: AppTheme.accentBlue.withValues(alpha: 0.18),
                    ),
                  ),
                ),

                // Orb 2 — Neon Cyan (bottom-right)
                Positioned(
                  bottom: -160,
                  right: -80,
                  child: AnimatedBuilder(
                    animation: _orb2Ctrl,
                    builder: (_, child) {
                      final t = Curves.easeInOut.transform(_orb2Ctrl.value);
                      return Transform.translate(
                        offset: Offset(-60 * t, -100 * t),
                        child: child,
                      );
                    },
                    child: _Orb(
                      size: 500,
                      color: AppTheme.accentCyan.withValues(alpha: 0.12),
                    ),
                  ),
                ),

                // Subtle dot grid — static, repaint cost = zero
                const Positioned.fill(child: _DotGrid()),
              ],
            ),
          ),
        ),

        // Foreground content
        widget.child,
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final Color color;

  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}

class _DotGrid extends StatelessWidget {
  const _DotGrid();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DotGridPainter());
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 1
      ..style = PaintingStyle.fill;

    const spacing = 32.0;
    const radius = 1.0;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
