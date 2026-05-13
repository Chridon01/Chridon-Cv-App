import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Obsidian Glass card — Level 1 (default) or Level 2 (active/elevated).
///
/// Performance note: by default cards render in **flat mode** — a
/// semi-opaque fill with a soft top-light gradient and a 1px gradient border.
/// The animated background already provides the "glow through glass" effect,
/// so per-card `BackdropFilter` is redundant *and* expensive (each blur layer
/// re-samples the pixels behind it every frame the background animates).
///
/// Set [frosted] to true for the rare one-off case where a real BackdropFilter
/// blur is required (e.g. floating dock, modal overlays).
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool enableHover;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Gradient? borderGradient;

  /// Level 2 = active state (cyan border + blue fill tint)
  final bool elevated;

  /// When true, applies a real `BackdropFilter` blur. Default false for perf.
  final bool frosted;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 24,
    this.enableHover = true,
    this.width,
    this.height,
    this.onTap,
    this.borderGradient,
    this.elevated = false,
    this.frosted = false,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _hoverCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.015).animate(
      CurvedAnimation(parent: _hoverCtrl, curve: Curves.easeOut),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hoverCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (widget.enableHover) _hoverCtrl.forward();
      },
      onExit: (_) {
        if (widget.enableHover) _hoverCtrl.reverse();
      },
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _hoverCtrl,
          builder: (context, child) {
            final hovered = _glowAnim.value;
            final isActive = widget.elevated;

            final borderColor = isActive
                ? AppTheme.glassActiveBorder
                : Color.lerp(
                    AppTheme.glassBorder,
                    AppTheme.accentCyan.withValues(alpha: 0.4),
                    hovered,
                  )!;

            // Flat mode uses a richer, near-opaque fill so cards still read as
            // "glass" without relying on a real blur layer.
            final flatFill = Color.lerp(
              const Color(0xCC141821), // ~80% over deep obsidian
              AppTheme.accentBlue.withValues(alpha: 0.18),
              hovered,
            )!;

            final frostedFill = isActive
                ? AppTheme.glassActiveFill
                : Color.lerp(
                    AppTheme.glassFill,
                    AppTheme.accentBlue.withValues(alpha: 0.08),
                    hovered,
                  )!;

            // Inner = padded content surface. In flat mode an additional
            // top-light gradient simulates how light catches a real glass edge.
            final inner = Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                color: widget.frosted ? frostedFill : flatFill,
                gradient: widget.frosted
                    ? null
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.04),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
              ),
              padding: widget.padding ??
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: child,
            );

            return Transform.scale(
              scale: _scaleAnim.value,
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: Border.all(color: borderColor, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentCyan.withValues(
                          alpha: isActive ? 0.18 : 0.0 + 0.12 * hovered),
                      blurRadius: 20,
                      spreadRadius: -4,
                    ),
                    const BoxShadow(
                      color: Color(0x4D000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: widget.frosted
                      ? BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: inner,
                        )
                      : inner,
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
