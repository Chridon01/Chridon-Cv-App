class ProjectModel {
  final String title;
  final String description;
  final List<String> techStack;
  final String category;
  final String? liveUrl;
  final String? repoUrl;
  final bool featured;
  /// Lowercase slug used for `/projects/:slug` deep links. Null = no case study.
  final String? slug;

  const ProjectModel({
    required this.title,
    required this.description,
    required this.techStack,
    required this.category,
    this.liveUrl,
    this.repoUrl,
    this.featured = false,
    this.slug,
  });
}

class SkillModel {
  final String name;
  final double proficiency; // 0.0 – 1.0
  final String category;
  final String iconPath;
  /// Concrete proof points — certificates, jobs, projects — that justify the
  /// proficiency claim. Rendered as compact chips under the skill bar.
  final List<SkillEvidence> evidence;

  const SkillModel({
    required this.name,
    required this.proficiency,
    required this.category,
    required this.iconPath,
    this.evidence = const [],
  });
}

enum EvidenceKind { cert, project, role, course }

class SkillEvidence {
  final String label;
  final EvidenceKind kind;
  /// If set, tapping this chip deep-links to `/projects/$projectSlug`.
  final String? projectSlug;
  /// External URL (cert verification, course page).
  final String? url;

  const SkillEvidence({
    required this.label,
    required this.kind,
    this.projectSlug,
    this.url,
  });
}

class SocialLink {
  final String label;
  final String url;
  final String icon;

  const SocialLink({
    required this.label,
    required this.url,
    required this.icon,
  });
}
