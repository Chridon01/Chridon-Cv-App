import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/case_studies.dart';
import '../models/github_repo.dart';
import '../models/portfolio_models.dart';
import '../services/github_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

const _githubUser = 'Chridon01';

Future<void> _openUrl(String? url) async {
  if (url == null) return;
  HapticFeedback.selectionClick();
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Private repos that won't come back from the GitHub API but should still
/// appear in the portfolio with a "Private" badge and case-study copy.
final List<ProjectModel> _privateProjects = [
  () {
    final cs = caseStudies['renovtech']!;
    return ProjectModel(
      title: cs.displayTitle,
      description: cs.overrideDescription ?? '',
      techStack: cs.highlightedTech,
      category: cs.category,
      featured: cs.featured,
      slug: cs.slug,
    );
  }(),
];

/// Maps a live GitHub repo into the portfolio's `ProjectModel`, applying any
/// hand-authored case-study overlay so featured projects get rich copy and
/// curated tech stacks while one-off repos still render with their raw API data.
ProjectModel _projectFromRepo(GitHubRepo r) {
  final cs = caseStudyFor(r.name);
  return ProjectModel(
    title: cs?.displayTitle ?? r.name,
    description: cs?.overrideDescription ??
        (r.description?.isNotEmpty == true
            ? r.description!
            : 'No description provided.'),
    techStack: cs?.highlightedTech ??
        [if (r.language != null) r.language!, ...r.topics.take(4)],
    category: cs?.category ?? (r.language ?? 'Code'),
    featured: cs?.featured ?? false,
    repoUrl: r.htmlUrl,
    liveUrl: r.homepage,
    slug: cs?.slug,
  );
}

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  final _service = GitHubService();
  late Future<List<ProjectModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ProjectModel>> _load() async {
    final repos = await _service.fetchPublicRepos(_githubUser);
    final live = repos.map(_projectFromRepo).toList();
    // Merge: private case studies first, then live repos. Featured projects
    // float to the top within each group.
    final merged = [..._privateProjects, ...live];
    merged.sort((a, b) {
      if (a.featured == b.featured) return 0;
      return a.featured ? -1 : 1;
    });
    return merged;
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: SectionHeading(
                    eyebrow: 'Work',
                    title: 'Projects &\nBuilds',
                    subtitle:
                        'Live from github.com/Chridon01. Refreshed every 6 hours.',
                  ),
                ),
                _RefreshButton(onTap: _refresh),
              ],
            ),
          ),
          const SizedBox(height: 32),
          FutureBuilder<List<ProjectModel>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const _ProjectsSkeleton();
              }
              if (snap.hasError) {
                return _ErrorState(
                  message: 'Could not load GitHub repos.',
                  onRetry: _refresh,
                );
              }
              final projects = snap.data ?? const [];
              if (projects.isEmpty) {
                return _ErrorState(
                  message: 'No public repositories found.',
                  onRetry: _refresh,
                );
              }
              return _ProjectsGrid(projects: projects);
            },
          ),
        ],
      ),
    );
  }
}

class _ProjectsGrid extends StatelessWidget {
  final List<ProjectModel> projects;
  const _ProjectsGrid({required this.projects});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 820;
    final featured = projects.where((p) => p.featured).toList();
    final others = projects.where((p) => !p.featured).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...featured.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: FadeSlideIn(
                  delay: Duration(milliseconds: 80 * e.key),
                  child: _FeaturedProjectCard(project: e.value),
                ),
              ),
            ),
        const SizedBox(height: 12),
        if (others.isNotEmpty)
          isWide
              ? Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: others
                      .map((p) => SizedBox(
                            width:
                                (MediaQuery.of(context).size.width - 60) / 2,
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 200),
                              child: _SmallProjectCard(project: p),
                            ),
                          ))
                      .toList(),
                )
              : Column(
                  children: others
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 200),
                              child: _SmallProjectCard(project: p),
                            ),
                          ))
                      .toList(),
                ),
      ],
    );
  }
}

// ─── Skeleton & Error states ────────────────────────────────────────────────

class _ProjectsSkeleton extends StatelessWidget {
  const _ProjectsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceContLow,
      highlightColor: AppTheme.surfaceContHigh,
      period: const Duration(milliseconds: 1400),
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _skel(height: 320, radius: 24),
            ),
          Row(
            children: [
              Expanded(child: _skel(height: 200, radius: 20)),
              const SizedBox(width: 12),
              Expanded(child: _skel(height: 200, radius: 20)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skel({required double height, required double radius}) => Container(
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.surfaceContLow,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.cloud_off_rounded,
                color: AppTheme.accentOrange.withValues(alpha: 0.9), size: 22),
            const SizedBox(width: 10),
            Text(
              'Offline or rate-limited',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ]),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          SecondaryButton(
            label: 'Retry',
            icon: Icons.refresh_rounded,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RefreshButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: _IconBtn(icon: Icons.refresh_rounded, onTap: onTap),
    );
  }
}

class _FeaturedProjectCard extends StatelessWidget {
  final ProjectModel project;

  const _FeaturedProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final isPrivate = project.repoUrl == null;
    final slug = project.slug;
    final card = GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(28),
      onTap: slug == null ? null : () => context.push('/projects/$slug'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  project.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentCyan,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (isPrivate) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppTheme.accentOrange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded,
                          size: 11, color: AppTheme.accentOrange),
                      SizedBox(width: 4),
                      Text(
                        'Private',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentOrange,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (project.repoUrl != null)
                _IconBtn(
                  icon: Icons.code_rounded,
                  onTap: () => _openUrl(project.repoUrl),
                ),
              if (project.liveUrl != null) ...[
                const SizedBox(width: 8),
                _IconBtn(
                  icon: Icons.open_in_new_rounded,
                  onTap: () => _openUrl(project.liveUrl),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Decorative mock screen
          Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.accentCyan.withValues(alpha: 0.07),
                  AppTheme.accentBlue.withValues(alpha: 0.07),
                ],
              ),
              border: Border.all(color: AppTheme.glassBorder, width: 1),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.phone_android_rounded,
                        size: 48,
                        color: AppTheme.accentCyan.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.title.split('—').first.trim(),
                        style: TextStyle(
                          color: AppTheme.textPrimary.withValues(alpha: 0.3),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            project.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            project.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: project.techStack
                .map((t) => TechTag(label: t, small: true))
                .toList(),
          ),
        ],
      ),
    );
    if (slug == null) return card;
    return Hero(
      tag: 'project-$slug',
      flightShuttleBuilder: _heroShuttle,
      child: Material(color: Colors.transparent, child: card),
    );
  }
}

class _SmallProjectCard extends StatelessWidget {
  final ProjectModel project;

  const _SmallProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final slug = project.slug;
    final card = GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(24),
      onTap: slug == null ? null : () => context.push('/projects/$slug'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [AppTheme.accentBlue, AppTheme.accentCyan],
                  ),
                ),
                child: const Icon(Icons.folder_rounded,
                    color: Colors.white, size: 20),
              ),
              const Spacer(),
              _IconBtn(
                icon: Icons.code_rounded,
                onTap: () => _openUrl(project.repoUrl),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            project.title.split('—').first.trim(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            project.description,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textSecondary),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: project.techStack
                .map((t) => TechTag(
                      label: t,
                      small: true,
                      color: AppTheme.accentBlue,
                    ))
                .toList(),
          ),
        ],
      ),
    );
    if (slug == null) return card;
    return Hero(
      tag: 'project-$slug',
      flightShuttleBuilder: _heroShuttle,
      child: Material(color: Colors.transparent, child: card),
    );
  }
}

Widget _heroShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final Hero toHero = toHeroContext.widget as Hero;
  return Material(color: Colors.transparent, child: toHero.child);
}

class _IconBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  State<_IconBtn> createState() => _IconBtnState();
}

class _IconBtnState extends State<_IconBtn>
    with TickerProviderStateMixin {
  late AnimationController _hoverCtrl;
  late AnimationController _pressCtrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _hoverCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 180));
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverCtrl.dispose();
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverCtrl.forward(),
      onExit: (_) => _hoverCtrl.reverse(),
      child: GestureDetector(
        onTapDown: (_) => _pressCtrl.forward(),
        onTapUp: (_) {
          _pressCtrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressCtrl.reverse(),
        child: AnimatedBuilder(
          animation: Listenable.merge([_hoverCtrl, _scale]),
          builder: (_, __) => Transform.scale(
            scale: _scale.value,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppTheme.accentCyan
                    .withValues(alpha: 0.05 + 0.08 * _hoverCtrl.value),
                border: Border.all(
                  color: Color.lerp(
                    AppTheme.glassBorder,
                    AppTheme.accentCyan.withValues(alpha: 0.4),
                    _hoverCtrl.value,
                  )!,
                  width: 1,
                ),
              ),
              child: Icon(
                widget.icon,
                size: 16,
                color: Color.lerp(
                  AppTheme.textMuted,
                  AppTheme.accentCyan,
                  _hoverCtrl.value,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
