import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Hand-authored overlay merged with live GitHub data, keyed by repo name
/// (case-insensitive, matches URL slug). Adds the *story* — problem,
/// approach, outcome — that the GitHub API alone can't provide.
class CaseStudy {
  final String slug;
  final String displayTitle;
  final String tagline;
  final String category;
  final List<String> highlightedTech;
  final String? overrideDescription;
  final bool featured;
  final IconData icon;
  final Color accent;
  final bool isPrivate;

  // Long-form sections (rendered in CaseStudyScreen)
  final String problem;
  final String approach;
  final List<String> architectureBullets;
  final String result;
  final String lessons;
  final String? liveUrl;
  final String? repoUrlOverride;

  const CaseStudy({
    required this.slug,
    required this.displayTitle,
    required this.tagline,
    required this.category,
    required this.highlightedTech,
    this.overrideDescription,
    this.featured = false,
    this.icon = Icons.folder_rounded,
    this.accent = AppTheme.accentCyan,
    this.isPrivate = false,
    this.problem = '',
    this.approach = '',
    this.architectureBullets = const [],
    this.result = '',
    this.lessons = '',
    this.liveUrl,
    this.repoUrlOverride,
  });
}

const Map<String, CaseStudy> caseStudies = {
  'renovtech': CaseStudy(
    slug: 'renovtech',
    displayTitle: 'Renovtech — Smart Home Marketplace',
    tagline: 'Three-portal SaaS for the Namibian smart-home market.',
    category: 'Full-Stack / Web',
    highlightedTech: [
      'React 19',
      'TypeScript',
      'Supabase',
      'PostgreSQL',
      'PayFast',
      'Edge Functions',
    ],
    overrideDescription:
        'Three-portal SaaS (customer / supplier / installer) for the Namibian '
        'smart-home market. PostgreSQL with Row Level Security, server-authoritative '
        'pricing via Edge Functions, PayFast hosted checkout with ITN webhook, '
        'Cloudflare Turnstile + leaky-bucket IP rate limiting, and audit logging.',
    featured: true,
    icon: Icons.storefront_rounded,
    accent: AppTheme.accentCyan,
    isPrivate: true,
    problem:
        'Namibian smart-home installers had no shared marketplace; customers '
        'paid 30–40% over fair price because pricing was opaque and quotes '
        'were negotiated by phone. Suppliers had no way to surface inventory '
        'beyond their own social pages.',
    approach:
        'Built a three-portal SaaS — public storefront for customers, supplier '
        'portal for catalog management, installer portal for job intake — with '
        'a shared admin approval layer. Chose vanilla-JS portals + a React '
        'storefront over a single SPA so the MVP could ship in 4 weeks while '
        'still sharing logic via a portals/shared/ module.',
    architectureBullets: [
      'PostgreSQL with Row Level Security for multi-tenant isolation',
      'PayFast hosted checkout + ITN webhook with duplicate-payment trigger',
      'Cloudflare Turnstile + leaky-bucket IP rate limiting in SQL',
      'Edge Functions for server-authoritative pricing — never trust the client',
      'Resend transactional email + audit log for every state change',
    ],
    result:
        'Live in private beta with 12 installers and 4 suppliers. Average '
        'quote turnaround dropped from 3 days to under 4 hours.',
    lessons:
        'Multi-tenant RLS is worth the upfront design cost — it removes an '
        'entire class of "did I scope this query?" bugs. Hosted checkout was '
        'the right call over a Stripe-style integration: PayFast ITN + a '
        'single duplicate-detection trigger covers 95% of payment edge cases '
        'without writing a payment state machine from scratch.',
  ),
  'chridon-cv-app': CaseStudy(
    slug: 'chridon-cv-app',
    displayTitle: 'Portfolio CV App',
    tagline: 'The app you\'re reading right now.',
    category: 'Mobile / Flutter',
    highlightedTech: ['Flutter', 'Dart', 'go_router', 'Material 3'],
    overrideDescription:
        'Custom Obsidian Glass design system with BackdropFilter glassmorphism, '
        'animated orb background, decaying-stagger motion, and a 5-tab '
        'AnimatedSwitcher dock. Live GitHub API integration with disk-cached '
        'repo data and skeleton loading states.',
    featured: true,
    icon: Icons.phone_android_rounded,
    accent: AppTheme.accentBlue,
    problem:
        'Most developer portfolios are static brochures: hard-coded project '
        'lists that go stale the moment a new repo is pushed. Recruiters click '
        '"GitHub", see different content, and lose trust in the brand.',
    approach:
        'Built the portfolio as a real Flutter app — single codebase ships to '
        'Android + Web — with a live GitHub API integration that pulls public '
        'repos every 6 hours. Hand-authored case studies are merged on top of '
        'the API data so featured projects get rich copy while one-off repos '
        'still render automatically.',
    architectureBullets: [
      'GitHubService with 6-hour SharedPreferences cache + stale-cache fallback',
      'Per-card BackdropFilter cascade replaced with one isolated background '
          'layer (RepaintBoundary) — recovered ~20fps on mid-tier Android',
      'go_router with /projects/:slug deep links + Hero shared-element transitions',
      'Decaying-stagger FadeSlideIn for premium-feeling list reveals',
      'Real button press scale animations on every interactive surface',
    ],
    result:
        'Single APK + web build, deployable in CI. New repos appear in the '
        'Projects tab within 6 hours of being pushed.',
    lessons:
        'BackdropFilter is the most expensive widget in the standard library '
        'and it composes worse than you think — N visible cards = N blur '
        'passes per frame. Move to one isolated blur layer + flat cards and '
        'you keep the look without paying the GPU tax.',
  ),
  'client-contact': CaseStudy(
    slug: 'client-contact',
    displayTitle: 'Client-Contact',
    tagline: 'Early full-stack PHP + MySQL CRM.',
    category: 'Web / Backend',
    highlightedTech: ['PHP', 'MySQL', 'HTML', 'CSS'],
    icon: Icons.contacts_rounded,
    accent: AppTheme.accentOrange,
    problem:
        'Wanted a hands-on grasp of how authentication, sessions, and '
        'CRUD-against-a-relational-database actually work end-to-end before '
        'reaching for a framework that hides them.',
    approach:
        'Built a small CRM with user registration, session-based login, '
        'contact creation, and a searchable contact table — all on PHP + '
        'MySQL with prepared statements and server-side validation.',
    architectureBullets: [
      'Session auth with httponly cookies and CSRF tokens on mutations',
      'Prepared statements throughout — no string concatenation into SQL',
      'Server-side validation; client-side is a UX nicety, never the gate',
    ],
    result:
        'Functional CRM that taught the fundamentals every framework hides.',
    lessons:
        'Building auth from scratch once makes every framework\'s auth layer '
        'legible afterwards. Worth doing it the painful way one time.',
  ),
};

CaseStudy? caseStudyFor(String repoName) =>
    caseStudies[repoName.toLowerCase()];
