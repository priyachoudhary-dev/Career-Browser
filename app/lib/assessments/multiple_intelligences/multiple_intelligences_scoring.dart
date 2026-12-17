// Scoring + result derivation for the Multiple Intelligences assessment.
//
// Per the framework brief:
//   - Per intelligence: mean of its 6 items, scaled to a 0–100 integer.
//   - Top 3 are surfaced as the user's "strongest intelligences".
//   - Headline: "{Top1Short} + {Top2Short}" e.g. "Interpersonal + Linguistic".
//   - Subtitle: a short generated phrase from the two strongest intelligences,
//     e.g. "You learn best through people and language."
//
// The result is intentionally framed as descriptive, not evaluative — there
// is no "weakness" surface; the bottom of the chart is described as
// "currently quieter / room to grow" in the result view.

import '../assessment_models.dart';
import 'multiple_intelligences_data.dart';
import 'multiple_intelligences_items.dart';

/// Number of intelligences highlighted as the user's strongest.
const int kMITopCount = 3;

/// Strongly-typed result of a completed MI assessment.
class MultipleIntelligencesResult {
  MultipleIntelligencesResult({
    required this.scores,
    required this.top3,
    required this.headline,
    required this.subtitle,
  });

  /// `intelligenceKey -> 0..100 integer score`. All 8 keys are present.
  final Map<String, int> scores;

  /// Top 3 intelligences by score, ordered highest first. Length is always
  /// [kMITopCount].
  final List<String> top3;

  /// Two-up headline shown on the landing card (e.g.
  /// "Interpersonal + Linguistic").
  final String headline;

  /// One-line subtitle shown on the landing card (e.g.
  /// "You learn best through people and language.").
  final String subtitle;

  /// Storage shape — exactly matches the contract documented in the brief.
  Map<String, dynamic> toJson() => {
        'kind': AssessmentKind.multipleIntelligences.storageKey,
        'completedAt': DateTime.now().toIso8601String(),
        'scores': scores,
        'top3': top3,
        'headline': headline,
        'subtitle': subtitle,
      };

  /// Rehydrate a persisted result. Tolerant of missing/extra fields — but
  /// returns null if the per-intelligence scores map is missing or doesn't
  /// cover all 8 keys (in which case the screen will treat it as a fresh
  /// start rather than show a half-broken result).
  static MultipleIntelligencesResult? fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    if (rawScores is! Map) return null;
    final scores = <String, int>{};
    for (final entry in rawScores.entries) {
      final v = entry.value;
      if (v is num) {
        scores[entry.key.toString()] = v.toInt().clamp(0, 100);
      }
    }
    for (final m in kIntelligences) {
      if (!scores.containsKey(m.key)) return null;
    }

    final rawTop = json['top3'];
    final top3 = (rawTop is List)
        ? rawTop.map((e) => e.toString()).toList()
        : <String>[];

    return MultipleIntelligencesResult(
      scores: scores,
      top3: top3.length == kMITopCount ? top3 : _rankTop3(scores),
      headline: (json['headline'] as String?) ?? _buildHeadline(_rankTop3(scores)),
      subtitle: (json['subtitle'] as String?) ?? _buildSubtitle(_rankTop3(scores)),
    );
  }
}

/// Compute the full result from a complete set of responses.
///
/// `responses` is keyed by `AssessmentItem.id`. Items without a response
/// default to [LikertResponse.neutral] so partial scoring never crashes
/// (the UI guarantees completeness before calling here).
MultipleIntelligencesResult scoreMultipleIntelligences(
  Map<String, LikertResponse> responses,
) {
  final sums = <String, int>{for (final m in kIntelligences) m.key: 0};
  final counts = <String, int>{for (final m in kIntelligences) m.key: 0};

  for (final item in kMIItems) {
    final r = responses[item.id] ?? LikertResponse.neutral;
    final contribution = scoreContribution(r, reverseScored: item.reverseScored);
    sums[item.scaleId] = (sums[item.scaleId] ?? 0) + contribution;
    counts[item.scaleId] = (counts[item.scaleId] ?? 0) + 1;
  }

  final scores = <String, int>{};
  for (final m in kIntelligences) {
    final n = counts[m.key] ?? 0;
    final mean = n == 0 ? 3.0 : (sums[m.key]! / n);
    final scaled = ((mean - 1.0) / 4.0) * 100.0;
    scores[m.key] = scaled.round().clamp(0, 100);
  }

  final top3 = _rankTop3(scores);
  return MultipleIntelligencesResult(
    scores: scores,
    top3: top3,
    headline: _buildHeadline(top3),
    subtitle: _buildSubtitle(top3),
  );
}

/// Sort all 8 keys by score descending. Ties broken by the canonical order
/// in [kIntelligences] so the result is deterministic across runs.
List<String> _rankTop3(Map<String, int> scores) {
  final indexByKey = {
    for (var i = 0; i < kIntelligences.length; i++) kIntelligences[i].key: i,
  };
  final keys = kIntelligences.map((m) => m.key).toList()
    ..sort((a, b) {
      final cmp = (scores[b] ?? 0).compareTo(scores[a] ?? 0);
      if (cmp != 0) return cmp;
      return indexByKey[a]!.compareTo(indexByKey[b]!);
    });
  return keys.take(kMITopCount).toList();
}

/// "Interpersonal + Linguistic" — uses the short names for compactness.
String _buildHeadline(List<String> top3) {
  if (top3.isEmpty) return 'Your intelligences';
  final first = kIntelligenceByKey[top3.first];
  if (first == null) return 'Your intelligences';
  if (top3.length == 1) return first.shortName;
  final second = kIntelligenceByKey[top3[1]];
  if (second == null) return first.shortName;
  return '${first.shortName} + ${second.shortName}';
}

/// "You learn best through {tagline1} and {tagline2}."
String _buildSubtitle(List<String> top3) {
  if (top3.isEmpty) return 'Your strongest intelligences.';
  final first = kIntelligenceByKey[top3.first];
  if (first == null) return 'Your strongest intelligences.';
  if (top3.length < 2) {
    return 'You learn best through ${first.tagline}.';
  }
  final second = kIntelligenceByKey[top3[1]];
  if (second == null) return 'You learn best through ${first.tagline}.';
  return 'You learn best through ${first.tagline} and ${second.tagline}.';
}
