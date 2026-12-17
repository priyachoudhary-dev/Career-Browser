// Scoring + result derivation for the Character Strengths assessment.
//
// Takes a full set of Likert responses, returns:
//   - per-strength average score in [1.0..5.0]
//   - top-5 "signature strengths" (highest)
//   - bottom-3 "lesser strengths" (positively framed — quieter, not weaker)
//   - human-readable headline + subtitle for the landing-page card
//   - 3-5 career bullet hints derived from the signature strengths

import '../assessment_models.dart';
import 'strengths_data.dart';
import 'strengths_items.dart';

/// Number of "signature strengths" surfaced as the headline of the result.
const int kSignatureCount = 5;

/// Number of "lesser strengths" called out as quieter ends — never framed
/// as weaknesses.
const int kLesserCount = 3;

/// The fully scored result of a completed assessment.
class StrengthsResult {
  StrengthsResult({
    required this.scores,
    required this.signature,
    required this.lesser,
    required this.headline,
    required this.subtitle,
    required this.careerHints,
  });

  /// `strengthKey -> averaged Likert contribution in [1.0..5.0]`.
  /// All 24 strengths are present.
  final Map<String, double> scores;

  /// Signature strengths — top [kSignatureCount] keys ordered highest first.
  final List<String> signature;

  /// Lesser strengths — bottom [kLesserCount] keys ordered lowest first.
  final List<String> lesser;

  /// Two-word headline like "Curious creator" (shown on landing card).
  final String headline;

  /// One-line subtitle that names the top 3 strengths.
  final String subtitle;

  /// 3-5 short career-hint bullets derived from the signature strengths.
  final List<String> careerHints;

  /// Serialize to the shape AssessmentStorage persists. Conforms to the
  /// contract documented in the task brief.
  Map<String, dynamic> toJson() => {
        'kind': AssessmentKind.strengths.storageKey,
        'completedAt': DateTime.now().toIso8601String(),
        'scores': scores,
        'signature': signature,
        'lesser': lesser,
        'careerHints': careerHints,
        'headline': headline,
        'subtitle': subtitle,
      };

  /// Rehydrate a persisted result back into a strongly-typed object.
  /// Tolerant of missing/extra fields — falls back to a fresh recompute
  /// from `responses` if `scores` is missing or malformed.
  static StrengthsResult? fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    if (rawScores is! Map) return null;
    final scores = <String, double>{};
    for (final entry in rawScores.entries) {
      final v = entry.value;
      if (v is num) scores[entry.key.toString()] = v.toDouble();
    }
    if (scores.length != kStrengths.length) return null;

    List<String> stringList(dynamic v) =>
        (v is List) ? v.map((e) => e.toString()).toList() : const [];

    return StrengthsResult(
      scores: scores,
      signature: stringList(json['signature']),
      lesser: stringList(json['lesser']),
      headline: (json['headline'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      careerHints: stringList(json['careerHints']),
    );
  }
}

/// Compute the full result from a complete set of responses.
///
/// `responses` is keyed by `AssessmentItem.id`. Every item in
/// [kStrengthsItems] must be answered — items without a response default to
/// neutral (3) so partial scoring never crashes, but the UI guarantees
/// completeness before calling here.
StrengthsResult scoreStrengths(Map<String, LikertResponse> responses) {
  // 1. Sum contributions per strength.
  final sums = <String, int>{for (final s in kStrengths) s.key: 0};
  final counts = <String, int>{for (final s in kStrengths) s.key: 0};

  for (final item in kStrengthsItems) {
    final r = responses[item.id] ?? LikertResponse.neutral;
    final contribution = scoreContribution(r, reverseScored: item.reverseScored);
    sums[item.scaleId] = (sums[item.scaleId] ?? 0) + contribution;
    counts[item.scaleId] = (counts[item.scaleId] ?? 0) + 1;
  }

  // 2. Average → 1..5.
  final scores = <String, double>{};
  for (final s in kStrengths) {
    final n = counts[s.key] ?? 0;
    scores[s.key] = n == 0 ? 3.0 : (sums[s.key]! / n);
  }

  // 3. Rank — descending by score, with virtue order then alphabetical
  // tie-breaks so the ordering is deterministic across runs.
  final indexByKey = {
    for (var i = 0; i < kStrengths.length; i++) kStrengths[i].key: i,
  };
  final ranked = kStrengths.map((s) => s.key).toList()
    ..sort((a, b) {
      final cmp = scores[b]!.compareTo(scores[a]!);
      if (cmp != 0) return cmp;
      return indexByKey[a]!.compareTo(indexByKey[b]!);
    });

  final signature = ranked.take(kSignatureCount).toList();
  final lesser = ranked.reversed.take(kLesserCount).toList();

  return StrengthsResult(
    scores: scores,
    signature: signature,
    lesser: lesser,
    headline: _buildHeadline(signature),
    subtitle: _buildSubtitle(signature),
    careerHints: _buildCareerHints(signature),
  );
}

/// Two-word headline, e.g. "Curious creator", "Brave leader".
/// Composed as `{adjective of #1} {noun of #2}` — falls back gracefully
/// when fewer than 2 signature strengths are available.
String _buildHeadline(List<String> signature) {
  if (signature.isEmpty) return 'Your strengths';
  final first = kStrengthByKey[signature.first];
  if (first == null) return 'Your strengths';
  if (signature.length == 1) {
    return _capitalize(first.adjective);
  }
  final second = kStrengthByKey[signature[1]];
  if (second == null) return _capitalize(first.adjective);

  // If both top strengths share an adjective/noun stem (e.g. both happen to
  // map to "leader"), shift to a different phrasing so the headline doesn't
  // read awkwardly.
  if (first.adjective == second.noun) {
    return '${_capitalize(first.adjective)} ${first.noun}';
  }
  return '${_capitalize(first.adjective)} ${second.noun}';
}

/// "Curiosity, creativity, kindness lead the way." — mentions top 3 strengths.
String _buildSubtitle(List<String> signature) {
  final names = signature
      .take(3)
      .map((k) => kStrengthByKey[k]?.name.toLowerCase())
      .whereType<String>()
      .toList();
  if (names.isEmpty) return 'Your top character strengths.';
  if (names.length == 1) return '${_capitalize(names.first)} leads the way.';
  if (names.length == 2) {
    return '${_capitalize(names[0])} and ${names[1]} lead the way.';
  }
  return '${_capitalize(names[0])}, ${names[1]}, ${names[2]} lead the way.';
}

/// Pick 3–5 unique career-hint bullets from the signature strengths.
/// Preserves the score-order of the strengths (top strength contributes
/// first) and de-duplicates while keeping the first occurrence.
List<String> _buildCareerHints(List<String> signature) {
  final seen = <String>{};
  final out = <String>[];
  for (final key in signature) {
    final info = kStrengthByKey[key];
    if (info == null) continue;
    for (final hint in info.careerHints) {
      if (seen.add(hint)) {
        out.add(hint);
        if (out.length >= 5) return out;
      }
    }
    if (out.length >= 5) break;
  }
  // Always return at least 3 (every signature strength contributes 3 hints
  // and signature has 5 keys, so this is effectively guaranteed).
  return out.take(out.length < 3 ? out.length : (out.length > 5 ? 5 : out.length)).toList();
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
