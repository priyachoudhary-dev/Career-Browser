// Scoring + result derivation for the SSREI-style Emotional Intelligence
// assessment.
//
// Pipeline:
//   1. Each item collects a 1..5 [LikertResponse]; reverse-keyed items
//      are flipped to (6 - raw) by `scoreContribution()` so high
//      agreement on a negatively-worded item LOWERS that subscale.
//   2. Per-subscale 0..100 score = mean of (reverse-adjusted) responses
//      rescaled linearly: `((mean - 1) / 4) * 100`.
//   3. Total EI 0..100 = mean of ALL 33 (reverse-adjusted) responses,
//      scaled the same way. (This is the SSREI total-EI convention.)
//
// Total bands:
//   <40   "Building EI"
//   40–60 "Developing EI"
//   60–80 "Solid EI"
//   >80   "High EI"
//
// "Strongest" subscale = highest 0..100 (ties broken by display order).
// "Growth area"        = lowest  0..100 (ties broken by display order).

import '../assessment_models.dart';
import 'emotional_intelligence_items.dart';

/// Fully scored result of a completed EI assessment.
class EmotionalIntelligenceResult {
  EmotionalIntelligenceResult({
    required this.completedAt,
    required this.total,
    required this.perception,
    required this.managingOwn,
    required this.managingOthers,
    required this.utilization,
    required this.band,
    required this.strongestScaleId,
    required this.growthScaleId,
    required this.headline,
    required this.subtitle,
  });

  final DateTime completedAt;

  /// 0..100 overall EI score (mean of all 33 reverse-adjusted responses).
  final int total;

  /// 0..100 score per subscale.
  final int perception;
  final int managingOwn;
  final int managingOthers;
  final int utilization;

  /// Band label for [total] — e.g. "Solid EI".
  final String band;

  /// Internal scale id (e.g. [EIScale.perception]) of the strongest
  /// subscale. The view layer maps it to a snake_case JSON key when
  /// persisting.
  final String strongestScaleId;
  final String growthScaleId;

  /// Headline shown on landing card and result hero — e.g. "Solid EI · 72/100".
  final String headline;

  /// One-line subtitle saved with the result.
  final String subtitle;

  /// 0..100 score for a given internal scale id.
  int subscaleScore(String scaleId) {
    switch (scaleId) {
      case EIScale.perception:
        return perception;
      case EIScale.managingOwn:
        return managingOwn;
      case EIScale.managingOthers:
        return managingOthers;
      case EIScale.utilization:
        return utilization;
      default:
        return 0;
    }
  }

  /// Persisted JSON shape — exactly the contract documented in the brief.
  Map<String, dynamic> toJson() => {
        'kind': AssessmentKind.emotionalIntelligence.storageKey,
        'completedAt': completedAt.toIso8601String(),
        'scores': {
          'total': total,
          'perception': perception,
          'managing_own': managingOwn,
          'managing_others': managingOthers,
          'utilization': utilization,
        },
        'band': band,
        'strongest': EIScale.jsonKey[strongestScaleId] ?? 'perception',
        'growth_area': EIScale.jsonKey[growthScaleId] ?? 'utilization',
        'headline': headline,
        'subtitle': subtitle,
      };

  /// Rehydrate a persisted result. Returns null if the payload is
  /// malformed (older shape, corrupted prefs, etc.) so the caller can
  /// fall back to re-running the quiz.
  static EmotionalIntelligenceResult? fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    if (rawScores is! Map) return null;

    int? readScore(String key) {
      final v = rawScores[key];
      return v is num ? v.toInt() : null;
    }

    final total = readScore('total');
    final perception = readScore('perception');
    final mgs = readScore('managing_own');
    final mgo = readScore('managing_others');
    final utl = readScore('utilization');
    if (total == null ||
        perception == null ||
        mgs == null ||
        mgo == null ||
        utl == null) {
      return null;
    }

    final completedAtRaw = json['completedAt'];
    final completedAt = completedAtRaw is String
        ? DateTime.tryParse(completedAtRaw) ?? DateTime.now()
        : DateTime.now();

    final strongestKey = (json['strongest'] as String?) ?? 'perception';
    final growthKey = (json['growth_area'] as String?) ?? 'utilization';

    return EmotionalIntelligenceResult(
      completedAt: completedAt,
      total: total,
      perception: perception,
      managingOwn: mgs,
      managingOthers: mgo,
      utilization: utl,
      band: (json['band'] as String?) ?? bandFor(total),
      strongestScaleId:
          EIScale.fromJsonKey[strongestKey] ?? EIScale.perception,
      growthScaleId:
          EIScale.fromJsonKey[growthKey] ?? EIScale.utilization,
      headline: (json['headline'] as String?) ?? '${bandFor(total)} · $total/100',
      subtitle: (json['subtitle'] as String?) ?? '',
    );
  }
}

/// Rescale a 1..5 mean → 0..100 display score (clamped + rounded).
int _meanToDisplay(double mean) =>
    (((mean - 1.0) / 4.0) * 100).round().clamp(0, 100);

/// Compute subscale + total scores from a complete response map.
EmotionalIntelligenceResult scoreEmotionalIntelligence(
  Map<String, LikertResponse> responses, {
  DateTime? now,
}) {
  // Per-scale running totals.
  final sums = <String, int>{
    EIScale.perception: 0,
    EIScale.managingOwn: 0,
    EIScale.managingOthers: 0,
    EIScale.utilization: 0,
  };
  final counts = <String, int>{
    EIScale.perception: 0,
    EIScale.managingOwn: 0,
    EIScale.managingOthers: 0,
    EIScale.utilization: 0,
  };

  var totalSum = 0;
  var totalCount = 0;

  for (final item in kEIItems) {
    final r = responses[item.id] ?? LikertResponse.neutral;
    final contribution =
        scoreContribution(r, reverseScored: item.reverseScored);
    sums[item.scaleId] = (sums[item.scaleId] ?? 0) + contribution;
    counts[item.scaleId] = (counts[item.scaleId] ?? 0) + 1;
    totalSum += contribution;
    totalCount += 1;
  }

  int subscale(String id) {
    final n = counts[id] ?? 0;
    if (n == 0) return 0;
    return _meanToDisplay((sums[id] ?? 0) / n);
  }

  final perception = subscale(EIScale.perception);
  final managingOwn = subscale(EIScale.managingOwn);
  final managingOthers = subscale(EIScale.managingOthers);
  final utilization = subscale(EIScale.utilization);
  final total =
      totalCount == 0 ? 0 : _meanToDisplay(totalSum / totalCount);

  // Find strongest + growth-area subscales. Iterate in display order so
  // ties resolve to the earliest subscale (deterministic across runs).
  final byScale = <String, int>{
    EIScale.perception: perception,
    EIScale.managingOwn: managingOwn,
    EIScale.managingOthers: managingOthers,
    EIScale.utilization: utilization,
  };

  String strongestId = EIScale.displayOrder.first;
  String growthId = EIScale.displayOrder.first;
  var bestScore = -1;
  var worstScore = 101;
  for (final id in EIScale.displayOrder) {
    final s = byScale[id]!;
    if (s > bestScore) {
      bestScore = s;
      strongestId = id;
    }
    if (s < worstScore) {
      worstScore = s;
      growthId = id;
    }
  }

  final band = bandFor(total);
  final headline = '$band · $total/100';
  final subtitle = subtitleFor(strongestId, growthId);

  return EmotionalIntelligenceResult(
    completedAt: now ?? DateTime.now(),
    total: total,
    perception: perception,
    managingOwn: managingOwn,
    managingOthers: managingOthers,
    utilization: utilization,
    band: band,
    strongestScaleId: strongestId,
    growthScaleId: growthId,
    headline: headline,
    subtitle: subtitle,
  );
}

/// Band label for the 0..100 total. Boundaries match the brief:
///   <40 Building · 40–60 Developing · 60–80 Solid · >80 High
/// Edge cases: 40 → Developing, 60 → Solid, 80 → Solid (>80 → High).
String bandFor(int total) {
  if (total > 80) return 'High EI';
  if (total >= 60) return 'Solid EI';
  if (total >= 40) return 'Developing EI';
  return 'Building EI';
}

// ── Strongest / Growth narrative copy ─────────────────────────────────────

/// Short verb-phrase describing what this subscale lets the user do well
/// when it is their *strongest*. Used in the result subtitle.
String _strongestVerbPhrase(String scaleId) {
  switch (scaleId) {
    case EIScale.perception:
      return 'read emotion well';
    case EIScale.managingOwn:
      return 'steer your moods well';
    case EIScale.managingOthers:
      return 'steady the people around you';
    case EIScale.utilization:
      return 'channel your moods into action';
    default:
      return 'know yourself well';
  }
}

/// Short verb-phrase for the *growth area*. Used in the result subtitle.
String _growthVerbPhrase(String scaleId) {
  switch (scaleId) {
    case EIScale.perception:
      return 'tuning into emotional signals';
    case EIScale.managingOwn:
      return 'regulating your own moods';
    case EIScale.managingOthers:
      return "supporting people through their feelings";
    case EIScale.utilization:
      return 'using your moods deliberately';
    default:
      return 'practising self-awareness';
  }
}

/// One-line subtitle saved with the result, e.g.
/// "You read emotion well — practice using your moods deliberately."
///
/// If strongest == growth (degenerate but possible when all four are
/// equal), the subtitle simplifies to a balanced single-clause line.
String subtitleFor(String strongestId, String growthId) {
  if (strongestId == growthId) {
    return 'Your four EI skills are evenly balanced — keep practising across the board.';
  }
  return 'You ${_strongestVerbPhrase(strongestId)} — practice ${_growthVerbPhrase(growthId)}.';
}

/// Career-context paragraph for the user's strongest subscale.
/// Short, plain-language, non-prescriptive — these are starting hints,
/// not a verdict.
String careerInsightFor(String scaleId) {
  switch (scaleId) {
    case EIScale.perception:
      return 'Strong perception is a real edge in any role that depends on '
          'reading people and contexts — counselling, journalism, design '
          'research, UX, teaching, marketing, sales, and anywhere empathy '
          'compounds into great work.';
    case EIScale.managingOwn:
      return 'Steady self-regulation is gold in high-stakes work — emergency '
          'medicine, performing arts, sport, founding a company, military '
          'or aviation roles — anywhere staying clear-headed under pressure '
          'is the difference between okay and excellent.';
    case EIScale.managingOthers:
      return "Skill at moving others' emotions powers leadership, teaching, "
          'therapy, coaching, hospitality, HR, mediation, and almost any '
          'team-leading role. You make rooms calmer, more confident, and '
          'more able to do their best work.';
    case EIScale.utilization:
      return 'Channelling emotion into action fuels creative and '
          'entrepreneurial work — writing, music, design, film, founding, '
          'research — fields where momentum and inspired bursts matter '
          'more than rigid rules.';
    default:
      return 'You bring real emotional intelligence to whatever you do.';
  }
}

/// 2–3 short, concrete practice suggestions tailored to a growth area.
List<String> practiceTipsFor(String scaleId) {
  switch (scaleId) {
    case EIScale.perception:
      return const [
        "Spend 30 seconds scanning faces and tone before responding in tense moments.",
        "Once a day, name what you're feeling with a specific word — 'frustrated' or 'wistful', not just 'bad'.",
        "When a friend goes quiet, ask one curious question instead of guessing why.",
      ];
    case EIScale.managingOwn:
      return const [
        "Build a 3-item 'reset list' — a song, a walk, a person — for when emotions spike.",
        "Catch the early signs of a bad mood and try a 10-second pause before reacting.",
        "Write a one-line journal note before bed: what felt big today, and why.",
      ];
    case EIScale.managingOthers:
      return const [
        "When a friend's upset, ask: 'Want advice, or do you just want me to listen?'",
        "Once a day, check in on someone who looks off — even one short message counts.",
        "Before a group project, scan how everyone's feeling and adjust how you open the meeting.",
      ];
    case EIScale.utilization:
      return const [
        "When you're energised, schedule the boring-but-important task for that hour.",
        "Track which moods help you do creative work, and protect time during them.",
        "When stuck, label your mood — sometimes the feeling itself is a clue about what to try next.",
      ];
    default:
      return const [];
  }
}
