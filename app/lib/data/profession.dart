import 'dart:convert';

import '../config/env.dart';
import 'india_context.dart';

class YouTubeVideo {
  const YouTubeVideo({
    required this.videoId,
    required this.title,
    required this.thumbnailUrl,
    required this.channelTitle,
  });

  final String videoId;
  final String title;
  final String thumbnailUrl;
  final String channelTitle;

  String get watchUrl => 'https://www.youtube.com/watch?v=$videoId';

  factory YouTubeVideo.fromJson(Map<String, dynamic> json) => YouTubeVideo(
        videoId: (json['videoId'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        thumbnailUrl: (json['thumbnailUrl'] ?? '').toString(),
        channelTitle: (json['channelTitle'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'videoId': videoId,
        'title': title,
        'thumbnailUrl': thumbnailUrl,
        'channelTitle': channelTitle,
      };
}

/// Mirror of the backend `professions` table row. JSON fields decode to lists.
class Profession {
  const Profession({
    required this.slug,
    required this.name,
    required this.category,
    required this.emoji,
    this.shortHint,
    this.posterFrontUrl,
    this.bannerUrl,
    this.whatTheyDo,
    this.responsibilities,
    this.tagline,
    this.overview,
    this.dayInLife,
    this.skillsNeeded,
    this.educationPath,
    this.salaryRangeIndia,
    this.growthTrajectory,
    this.mythsVsReality,
    this.goodFitIf,
    this.notGreatIf,
    this.relatedProfessions,
    this.videos,
    this.indiaEducationPath,
    this.indiaSalaryData,
    this.indiaDemandOutlook,
    this.matchReason,
    this.isGenerated = false,
  });

  final String slug;
  final String name;
  final String category;
  final String emoji;
  final String? shortHint;

  // Card faces:
  final String? posterFrontUrl;

  /// Wide cinematic workplace banner for the detail page.
  final String? bannerUrl;

  final String? whatTheyDo;
  final List<String>? responsibilities;

  /// Resolves a relative poster URL (e.g. `/posters/foo.png`) against the
  /// configured API base. Returns the absolute URL or `null` if missing.
  String? get resolvedPosterUrl => _resolve(posterFrontUrl);

  /// Banner image for the detail-page hero. Falls back to the card poster
  /// when a dedicated banner hasn't been generated (older rows).
  String? get resolvedBannerUrl => _resolve(bannerUrl) ?? resolvedPosterUrl;

  static String? _resolve(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return '${Env.apiBaseUrl}$raw';
  }

  // Full detail page:
  final String? tagline;
  final String? overview;
  final String? dayInLife;
  final List<String>? skillsNeeded;
  final String? educationPath;
  final String? salaryRangeIndia;
  final String? growthTrajectory;
  final String? mythsVsReality;
  final List<String>? goodFitIf;
  final List<String>? notGreatIf;
  final List<String>? relatedProfessions;
  final List<YouTubeVideo>? videos;

  /// Structured India-context (Agent F). Parsed defensively from the
  /// backend's `india_education_path` / `india_salary_data` /
  /// `india_demand_outlook` columns; any of the three may be `null` for
  /// rows that haven't been backfilled yet, and the detail screen renders
  /// the relevant section only when its block is present.
  final EducationPath? indiaEducationPath;
  final SalaryData? indiaSalaryData;
  final DemandOutlook? indiaDemandOutlook;

  /// Optional explanation from interest-matching; not stored, only present on
  /// `/api/interests` responses.
  final String? matchReason;

  final bool isGenerated;

  bool get hasDetails => isGenerated && (overview?.isNotEmpty ?? false);

  /// Heuristic fit score against a user's RIASEC interest profile.
  ///
  /// Added for the (stretch) deck-biasing feature — when an interest
  /// profile has been completed, the swipe deck can surface professions
  /// matching the user's top Holland code first. `scores` is the per-letter
  /// map produced by the RIASEC quiz, e.g. `{ 'R': 24, 'I': 31, ... }`.
  ///
  /// Returns `0` if `scores` is empty (graceful no-op when no quiz result
  /// exists). The weight table here mirrors the canonical one inside
  /// `assessments/riasec/riasec_scoring.dart` — keep them in sync.
  double riasecScore(Map<String, int> scores) {
    if (scores.isEmpty) return 0;
    final c = category.toLowerCase();
    String? primary;
    String? secondary;
    if (c.contains('health') || c.contains('medic')) {
      primary = 'S';
      secondary = 'I';
    } else if (c.contains('engineering') || c.contains('tech') || c.contains('technology')) {
      primary = 'R';
      secondary = 'I';
    } else if (c.contains('science')) {
      primary = 'I';
      secondary = 'R';
    } else if (c.contains('creative') || c.contains('media') || c.contains('art') || c.contains('design')) {
      primary = 'A';
      secondary = 'E';
    } else if (c.contains('business') || c.contains('finance') || c.contains('commerce')) {
      primary = 'E';
      secondary = 'C';
    } else if (c.contains('public service') || c.contains('law') || c.contains('government') || c.contains('civil services')) {
      primary = 'S';
      secondary = 'E';
    } else if (c.contains('hospitality') || c.contains('trade') || c.contains('craft')) {
      primary = 'R';
      secondary = 'S';
    } else if (c.contains('environment') || c.contains('agriculture') || c.contains('farming') || c.contains('nature')) {
      primary = 'R';
      secondary = 'I';
    } else if (c.contains('emerging') || c.contains('future')) {
      primary = 'I';
      secondary = 'A';
    }
    if (primary == null) return 0;
    final pScore = (scores[primary] ?? 0).toDouble();
    final sScore = secondary == null ? 0.0 : (scores[secondary] ?? 0).toDouble();
    return 2.0 * pScore + 1.0 * sScore;
  }

  factory Profession.fromJson(Map<String, dynamic> json) {
    List<String>? parseList(dynamic v) {
      if (v == null) return null;
      if (v is List) return v.map((e) => e.toString()).toList();
      if (v is String && v.isNotEmpty) {
        try {
          final decoded = jsonDecode(v);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
      return null;
    }

    List<YouTubeVideo>? parseVideos(dynamic v) {
      if (v == null) return null;
      List? list;
      if (v is List) list = v;
      if (v is String && v.isNotEmpty) {
        try {
          final decoded = jsonDecode(v);
          if (decoded is List) list = decoded;
        } catch (_) {}
      }
      return list
          ?.whereType<Map>()
          .map((e) => YouTubeVideo.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return Profession(
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      emoji: json['emoji']?.toString() ?? '',
      shortHint: json['short_hint']?.toString(),
      posterFrontUrl: json['poster_front_url']?.toString(),
      bannerUrl: json['banner_url']?.toString(),
      whatTheyDo: json['what_they_do']?.toString(),
      responsibilities: parseList(json['responsibilities']),
      tagline: json['tagline']?.toString(),
      overview: json['overview']?.toString(),
      dayInLife: json['day_in_life']?.toString(),
      skillsNeeded: parseList(json['skills_needed']),
      educationPath: json['education_path']?.toString(),
      salaryRangeIndia: json['salary_range_india']?.toString(),
      growthTrajectory: json['growth_trajectory']?.toString(),
      mythsVsReality: json['myths_vs_reality']?.toString(),
      goodFitIf: parseList(json['good_fit_if']),
      notGreatIf: parseList(json['not_great_if']),
      relatedProfessions: parseList(json['related_professions']),
      videos: parseVideos(json['videos']),
      indiaEducationPath: EducationPath.tryParse(json['india_education_path']),
      indiaSalaryData: SalaryData.tryParse(json['india_salary_data']),
      indiaDemandOutlook: DemandOutlook.tryParse(json['india_demand_outlook']),
      matchReason: json['reason']?.toString(),
      isGenerated: json['is_generated'] == true,
    );
  }

  /// Round-trip-safe JSON encoding used by the local `ProfessionCache`. The
  /// key names mirror the backend's snake_case payload so [Profession.fromJson]
  /// can decode the result without a separate cache-only schema.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'slug': slug,
        'name': name,
        'category': category,
        'emoji': emoji,
        if (shortHint != null) 'short_hint': shortHint,
        if (posterFrontUrl != null) 'poster_front_url': posterFrontUrl,
        if (bannerUrl != null) 'banner_url': bannerUrl,
        if (whatTheyDo != null) 'what_they_do': whatTheyDo,
        if (responsibilities != null) 'responsibilities': responsibilities,
        if (tagline != null) 'tagline': tagline,
        if (overview != null) 'overview': overview,
        if (dayInLife != null) 'day_in_life': dayInLife,
        if (skillsNeeded != null) 'skills_needed': skillsNeeded,
        if (educationPath != null) 'education_path': educationPath,
        if (salaryRangeIndia != null) 'salary_range_india': salaryRangeIndia,
        if (growthTrajectory != null) 'growth_trajectory': growthTrajectory,
        if (mythsVsReality != null) 'myths_vs_reality': mythsVsReality,
        if (goodFitIf != null) 'good_fit_if': goodFitIf,
        if (notGreatIf != null) 'not_great_if': notGreatIf,
        if (relatedProfessions != null) 'related_professions': relatedProfessions,
        if (videos != null)
          'videos': videos!.map((v) => v.toJson()).toList(),
        if (indiaEducationPath != null)
          'india_education_path': indiaEducationPath!.toJson(),
        if (indiaSalaryData != null)
          'india_salary_data': indiaSalaryData!.toJson(),
        if (indiaDemandOutlook != null)
          'india_demand_outlook': indiaDemandOutlook!.toJson(),
        if (matchReason != null) 'reason': matchReason,
        'is_generated': isGenerated,
      };
}
