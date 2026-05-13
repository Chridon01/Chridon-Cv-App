/// Lean wire-format model for the GitHub REST `/users/:user/repos` endpoint.
/// Only the fields actually rendered in the UI are decoded.
class GitHubRepo {
  final String name;
  final String fullName;
  final String? description;
  final String? language;
  final int stars;
  final int forks;
  final String htmlUrl;
  final String? homepage;
  final List<String> topics;
  final DateTime updatedAt;
  final bool isFork;
  final bool isArchived;

  const GitHubRepo({
    required this.name,
    required this.fullName,
    required this.description,
    required this.language,
    required this.stars,
    required this.forks,
    required this.htmlUrl,
    required this.homepage,
    required this.topics,
    required this.updatedAt,
    required this.isFork,
    required this.isArchived,
  });

  factory GitHubRepo.fromJson(Map<String, dynamic> j) => GitHubRepo(
        name: j['name'] as String,
        fullName: j['full_name'] as String? ?? j['name'] as String,
        description: j['description'] as String?,
        language: j['language'] as String?,
        stars: (j['stargazers_count'] as num?)?.toInt() ?? 0,
        forks: (j['forks_count'] as num?)?.toInt() ?? 0,
        htmlUrl: j['html_url'] as String,
        homepage: (j['homepage'] is String && (j['homepage'] as String).isNotEmpty)
            ? j['homepage'] as String
            : null,
        topics: (j['topics'] as List?)?.cast<String>() ?? const [],
        updatedAt: DateTime.tryParse(j['updated_at'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        isFork: j['fork'] as bool? ?? false,
        isArchived: j['archived'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'full_name': fullName,
        'description': description,
        'language': language,
        'stargazers_count': stars,
        'forks_count': forks,
        'html_url': htmlUrl,
        'homepage': homepage,
        'topics': topics,
        'updated_at': updatedAt.toIso8601String(),
        'fork': isFork,
        'archived': isArchived,
      };
}
