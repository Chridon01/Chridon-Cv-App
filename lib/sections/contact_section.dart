import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/cv_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

// ─── Action tile data ─────────────────────────────────────────────────────────
// Each tile is a one-tap action. No form required for first contact.

class _ActionTile {
  final String label;
  final String sub;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.label,
    required this.sub,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      // Open user's mail client pre-filled with the message; falls back to
      // showing the success card so we never leave the user stranded.
      final uri = Uri(
        scheme: 'mailto',
        path: 'chridon@renovtek.org',
        query: _encodeQuery({
          'subject': 'Portfolio enquiry from ${_emailCtrl.text.trim()}',
          'body':
              '${_messageCtrl.text.trim()}\n\n— Sent from chridon.dev portfolio',
        }),
      );
      launchUrl(uri, mode: LaunchMode.externalApplication);
      setState(() => _submitted = true);
    }
  }

  // mailto URIs require %20 for spaces (RFC 6068); Uri.encodeQueryComponent
  // produces '+' which many mail clients pass through literally.
  static String _encodeQuery(Map<String, String> params) => params.entries
      .map((e) =>
          '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');

  Future<void> _openExternal(Uri uri) async {
    HapticFeedback.selectionClick();
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      final fallback = uri.scheme == 'mailto'
          ? uri.path
          : uri.toString();
      await Clipboard.setData(ClipboardData(text: fallback));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.surfaceContHigh,
          content: Text(
            'Could not open. Copied to clipboard: $fallback',
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
        ),
      );
    }
  }

  List<_ActionTile> get _tiles => [
        _ActionTile(
          label: 'Email',
          sub: 'chridon@renovtek.org',
          icon: Icons.email_rounded,
          color: AppTheme.accentCyan,
          onTap: () => _openExternal(Uri(
            scheme: 'mailto',
            path: 'chridon@renovtek.org',
            query: _encodeQuery({
              'subject': 'Role opportunity for Chridon Panizza',
            }),
          )),
        ),
        _ActionTile(
          label: 'LinkedIn',
          sub: 'linkedin.com/in/chridon-panizza',
          icon: Icons.work_rounded,
          color: AppTheme.accentBlue,
          onTap: () => _openExternal(Uri.parse(
              'https://www.linkedin.com/in/chridon-panizza-420a39235/')),
        ),
        _ActionTile(
          label: 'GitHub',
          sub: 'github.com/Chridon01',
          icon: Icons.code_rounded,
          color: AppTheme.accentOrange,
          onTap: () => _openExternal(
              Uri.parse('https://github.com/Chridon01?tab=repositories')),
        ),
        _ActionTile(
          label: 'Call',
          sub: '+264 81 8932 391',
          icon: Icons.phone_rounded,
          color: AppTheme.accentCyan,
          onTap: () =>
              _openExternal(Uri(scheme: 'tel', path: '+264818932391')),
        ),
        _ActionTile(
          label: 'Download CV',
          sub: 'PDF · 4.8 MB',
          icon: Icons.download_rounded,
          color: AppTheme.accentBlue,
          onTap: _downloadCv,
        ),
      ];

  Future<void> _downloadCv() async {
    HapticFeedback.selectionClick();
    final result = await CvService.openCv();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.surfaceContHigh,
        content: Text(
          result.ok
              ? 'CV opened. Saved to: ${result.path}'
              : (result.error ?? 'Could not open CV.'),
          style: const TextStyle(color: AppTheme.textPrimary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlideIn(
            child: SectionHeading(
              eyebrow: 'Contact',
              title: 'Ready to hire?\nLet\'s talk.',
              subtitle:
                  'One tap. No form needed. Pick whatever works for you.',
            ),
          ),
          const SizedBox(height: 40),

          // ── Action grid ────────────────────────────────────────────────────
          // 2×3 grid — 5 actions + Download CV. Aspect ratio tuned so the
          // tile is tall enough for icon + label + sub-text on small phones.
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: _tiles
                  .map((t) => _ActionTileCard(tile: t))
                  .toList(),
          ),
          ),

          const SizedBox(height: 40),

          // ── Divider ────────────────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: Row(
              children: [
                const Expanded(child: GradientDivider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'OR SEND A MESSAGE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                const Expanded(child: GradientDivider()),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── Glass form ─────────────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 280),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 760;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _buildForm(context)),
                          const SizedBox(width: 32),
                          Expanded(child: _buildContactInfo(context)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildContactInfo(context),
                          const SizedBox(height: 32),
                          _buildForm(context),
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    if (_submitted) {
      return GlassCard(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppTheme.accentCyan, AppTheme.accentBlue],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentCyan.withValues(alpha: 0.4),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            Text(
              'Message Sent!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              "I'll get back to you within 24 hours.",
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send a message',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            _GlassTextField(
              controller: _emailCtrl,
              hint: 'your@email.com',
              label: 'Email',
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 16),
            _GlassTextField(
              controller: _messageCtrl,
              hint: 'Tell me about your project...',
              label: 'Message',
              maxLines: 5,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Message is required' : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: _SubmitButton(onTap: _handleSubmit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    Widget row({
      required IconData icon,
      required Color color,
      required String label,
      VoidCallback? onTap,
      Color? textColor,
      FontWeight? weight,
    }) {
      final content = Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: textColor ?? AppTheme.textSecondary,
                  fontWeight: weight,
                ),
          ),
        ),
        if (onTap != null)
          const Icon(Icons.arrow_outward_rounded,
              size: 14, color: AppTheme.textMuted),
      ]);
      if (onTap == null) return content;
      return InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: content,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(
                icon: Icons.email_rounded,
                color: AppTheme.accentCyan,
                label: 'chridon@renovtek.org',
                onTap: () => _openExternal(Uri(
                  scheme: 'mailto',
                  path: 'chridon@renovtek.org',
                )),
              ),
              const SizedBox(height: 10),
              row(
                icon: Icons.phone_rounded,
                color: AppTheme.accentCyan,
                label: '+264 81 8932 391',
                onTap: () => _openExternal(
                    Uri(scheme: 'tel', path: '+264818932391')),
              ),
              const SizedBox(height: 10),
              row(
                icon: Icons.work_rounded,
                color: AppTheme.accentBlue,
                label: 'linkedin.com/in/chridon-panizza',
                onTap: () => _openExternal(Uri.parse(
                    'https://www.linkedin.com/in/chridon-panizza-420a39235/')),
              ),
              const SizedBox(height: 10),
              row(
                icon: Icons.code_rounded,
                color: AppTheme.accentOrange,
                label: 'github.com/Chridon01',
                onTap: () => _openExternal(Uri.parse(
                    'https://github.com/Chridon01?tab=repositories')),
              ),
              const SizedBox(height: 10),
              row(
                icon: Icons.location_on_outlined,
                color: AppTheme.accentBlue,
                label: 'Windhoek, Khomas, Namibia',
              ),
              const SizedBox(height: 10),
              row(
                icon: Icons.schedule_rounded,
                color: AppTheme.accentBlue,
                label: 'Responds within 24 hrs',
              ),
              const SizedBox(height: 10),
              Row(children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0xFF4ADE80))),
                const SizedBox(width: 8),
                Text('Available for hire · 1 role',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                            color: const Color(0xFF4ADE80),
                            fontWeight: FontWeight.w600)),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String label;
  final int maxLines;
  final String? Function(String?)? validator;

  const _GlassTextField({
    required this.controller,
    required this.hint,
    required this.label,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 14,
            ),
            filled: true,
            fillColor: const Color(0x0DFFFFFF),
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.glassBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.glassBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: AppTheme.accentCyan, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatefulWidget {
  final VoidCallback onTap;

  const _SubmitButton({required this.onTap});

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 140));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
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
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) {
          _ctrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _ctrl.reverse(),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (_, child) => Transform.scale(
            scale: _scale.value,
            child: child,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.accentBlue, AppTheme.accentCyan],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentCyan.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'Send Message',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Action Tile Card ─────────────────────────────────────────────────────────

class _ActionTileCard extends StatefulWidget {
  final _ActionTile tile;
  const _ActionTileCard({required this.tile});

  @override
  State<_ActionTileCard> createState() => _ActionTileCardState();
}

class _ActionTileCardState extends State<_ActionTileCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 140));
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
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
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) {
          _ctrl.reverse();
          widget.tile.onTap();
        },
        onTapCancel: () => _ctrl.reverse(),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (_, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: GlassCard(
            borderRadius: 20,
            enableHover: true,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.tile.color.withValues(alpha: 0.12),
                    border: Border.all(
                      color: widget.tile.color.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(widget.tile.icon,
                      color: widget.tile.color, size: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.tile.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.tile.sub,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
