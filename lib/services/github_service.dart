import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/github_repo.dart';

/// Fetches public repositories for a GitHub user with a 6-hour disk cache.
/// Cache survives app restarts; falls back to stale cache on network error
/// so the UI never shows an empty state to a recruiter on a flaky network.
class GitHubService {
  GitHubService({http.Client? client, this.cacheTtl = const Duration(hours: 6)})
      : _client = client ?? http.Client();

  static const _cacheKey = 'gh_repos_v1';
  static const _cacheStampKey = 'gh_repos_v1_stamp';

  final http.Client _client;
  final Duration cacheTtl;

  Future<List<GitHubRepo>> fetchPublicRepos(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final stampMs = prefs.getInt(_cacheStampKey);
    final cachedJson = prefs.getString(_cacheKey);
    final fresh = stampMs != null &&
        DateTime.now().millisecondsSinceEpoch - stampMs < cacheTtl.inMilliseconds;

    if (fresh && cachedJson != null) {
      try {
        return _decodeList(cachedJson);
      } catch (_) {
        // fall through to network
      }
    }

    try {
      final res = await _client.get(
        Uri.parse(
          'https://api.github.com/users/$username/repos'
          '?type=public&sort=updated&per_page=50',
        ),
        headers: const {
          'Accept': 'application/vnd.github+json',
          'X-GitHub-Api-Version': '2022-11-28',
        },
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw GitHubException(res.statusCode, res.reasonPhrase ?? 'GitHub error');
      }

      final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
      final repos = list
          .map(GitHubRepo.fromJson)
          .where((r) => !r.isFork && !r.isArchived)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      await prefs.setString(_cacheKey, jsonEncode(repos.map((r) => r.toJson()).toList()));
      await prefs.setInt(_cacheStampKey, DateTime.now().millisecondsSinceEpoch);
      return repos;
    } catch (e) {
      // Stale-cache fallback so the UI is never empty on flaky networks.
      if (cachedJson != null) {
        try {
          return _decodeList(cachedJson);
        } catch (_) {/* swallow */}
      }
      rethrow;
    }
  }

  List<GitHubRepo> _decodeList(String raw) =>
      (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(GitHubRepo.fromJson)
          .toList();
}

class GitHubException implements Exception {
  final int statusCode;
  final String message;
  const GitHubException(this.statusCode, this.message);
  @override
  String toString() => 'GitHubException($statusCode): $message';
}
