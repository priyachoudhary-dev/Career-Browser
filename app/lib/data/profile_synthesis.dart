// Pure synthesis layer for the "You" screen.
//
// Pulls the most recent result of every [AssessmentKind] out of
// [AssessmentStorage] and turns it into three view-friendly artefacts:
//
//   1. [topTraits]          — short chips for the hero strip.
//   2. [oneLineSummaries]   — single sentence per completed assessment.
//   3. [rawScoresForLlm]    — compact JSON safe to POST to /api/narrative.
//
// Every extraction is wrapped in try/catch so a malformed (older) payload
// for one assessment can never break the whole synthesis. Missing keys
// degrade silently — we just skip that signal.

import '../assessments/assessment_models.dart';
import '../assessments/assessment_storage.dart';

class ProfileSynthesis {
  ProfileSynthesis({
    required this.completedCount,
    required this.totalCount,
    required this.completedKinds,
    required this.topTraits,
    required this.oneLineSummaries,
    required this.rawScoresForLlm,
  });

  final int completedCount;
  final int totalCount;
  final Set<AssessmentKind> completedKinds;

  /// Up to 8 short trait chips for the hero strip.
  final List<String> topTraits;

  /// Per-assessment human-readable one-liner. Only contains entries for
  /// assessments that have a usable cached result.
  final Map<AssessmentKind, String> oneLineSummaries;

  /// Compact JSON payload sent to the narrative endpoint. Keys match the
  /// labels in the task brief (camelCase top-level, original storage keys
  /// inside).
  final Map<String, dynamic> rawScoresForLlm;

  bool isComplete(AssessmentKind k) => completedKinds.contains(k);
}

/// Build a [ProfileSynthesis] from whatever is currently in
/// [AssessmentStorage]. Safe to call before [warmUp] — kinds whose cache
/// hasn't been hydrated simply don't contribute.
ProfileSynthesis buildSynthesis() {
  final completed = <AssessmentKind>{};
  final summaries = <AssessmentKind, String>{};
  final llm = <String, dynamic>{};
  final traits = <String>[];
  final seenTraits = <String>{};
  void addTrait(String t) {
    final norm = t.trim();
    if (norm.isEmpty) return;
    if (seenTraits.add(norm.toLowerCase())) traits.add(norm);
  }

  Map<String, dynamic>? peek(AssessmentKind k) {
    try {
      return AssessmentStorage.instance.peek(k);
    } catch (_) {
      return null;
    }
  }

  // ── RIASEC ────────────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.riasec);
    if (r != null) {
      final scores = _intMap(r['scores']);
      final code = (r['hollandCode'] as String?) ?? '';
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.riasec);
        llm['riasec'] = {
          'scores': scores,
          'hollandCode': code,
        };
        final top2 = _topKeys(scores, 2);
        if (top2.isNotEmpty) {
          addTrait(_riasecLabel(top2[0]));
          if (top2.length > 1) addTrait(_riasecLabel(top2[1]));
        }
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.riasec] = headline.isNotEmpty
            ? 'You lean ${_riasecPhrase(top2)} — $headline.'
            : 'You lean ${_riasecPhrase(top2)}.';
      }
    }
  } catch (_) {}

  // ── Work values ───────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.workValues);
    if (r != null) {
      final scores = _intMap(r['scores']);
      final top3 = (r['top3'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[];
      if (scores.isNotEmpty || top3.isNotEmpty) {
        completed.add(AssessmentKind.workValues);
        llm['workValues'] = {
          'scores': scores,
          'top3': top3,
        };
        if (top3.isNotEmpty) addTrait(_titleCase(top3.first));
        final subtitle = (r['subtitle'] as String?) ?? '';
        summaries[AssessmentKind.workValues] = subtitle.isNotEmpty
            ? subtitle
            : 'Your top work values: ${top3.map(_titleCase).join(', ')}.';
      }
    }
  } catch (_) {}

  // ── Big Five ──────────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.bigFive);
    if (r != null) {
      final display = _intMap(r['displayScores']);
      final raw = _intMap(r['rawScores']);
      if (display.isNotEmpty || raw.isNotEmpty) {
        completed.add(AssessmentKind.bigFive);
        llm['bigFive'] = {
          if (raw.isNotEmpty) 'rawScores': raw,
          if (display.isNotEmpty) 'displayScores': display,
        };
        if (display.isNotEmpty) {
          final top = _topKeys(display, 1).firstOrNull;
          if (top != null) addTrait(_bigFiveLabel(top));
        }
        final headline = (r['headline'] as String?) ?? '';
        final subtitle = (r['subtitle'] as String?) ?? '';
        summaries[AssessmentKind.bigFive] = subtitle.isNotEmpty
            ? subtitle
            : (headline.isNotEmpty
                ? headline
                : 'Your personality profile is captured.');
      }
    }
  } catch (_) {}

  // ── Strengths (VIA) ───────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.strengths);
    if (r != null) {
      final signature = (r['signature'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[];
      final scores = _doubleMap(r['scores']);
      if (signature.isNotEmpty || scores.isNotEmpty) {
        completed.add(AssessmentKind.strengths);
        llm['strengths'] = {
          if (scores.isNotEmpty) 'scores': scores,
          if (signature.isNotEmpty) 'signature': signature,
        };
        for (final s in signature.take(2)) {
          addTrait(_titleCase(s.replaceAll('-', ' ')));
        }
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.strengths] = subtitle.isNotEmpty
            ? subtitle
            : (headline.isNotEmpty
                ? headline
                : 'Top strengths: ${signature.take(3).map((s) => _titleCase(s.replaceAll('-', ' '))).join(', ')}.');
      }
    }
  } catch (_) {}

  // ── Multiple Intelligences ────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.multipleIntelligences);
    if (r != null) {
      final scores = _intMap(r['scores']);
      final top3 = (r['top3'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[];
      if (scores.isNotEmpty || top3.isNotEmpty) {
        completed.add(AssessmentKind.multipleIntelligences);
        llm['multipleIntelligences'] = {
          if (scores.isNotEmpty) 'scores': scores,
          if (top3.isNotEmpty) 'top3': top3,
        };
        if (top3.isNotEmpty) {
          addTrait(_titleCase(top3.first.replaceAll('_', ' ')));
        }
        final subtitle = (r['subtitle'] as String?) ?? '';
        summaries[AssessmentKind.multipleIntelligences] = subtitle.isNotEmpty
            ? subtitle
            : 'You learn best through ${top3.take(2).map((s) => _titleCase(s.replaceAll('_', ' '))).join(' and ')}.';
      }
    }
  } catch (_) {}

  // ── Emotional Intelligence ────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.emotionalIntelligence);
    if (r != null) {
      final scores = _intMap(r['scores']);
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.emotionalIntelligence);
        llm['emotionalIntelligence'] = {
          'scores': scores,
          if (r['band'] != null) 'band': r['band'],
          if (r['strongest'] != null) 'strongest': r['strongest'],
          if (r['growth_area'] != null) 'growth_area': r['growth_area'],
        };
        final total = scores['total'] ?? 0;
        if (total >= 60) addTrait('Emotionally tuned-in');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.emotionalIntelligence] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // ── Grit ──────────────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.grit);
    if (r != null) {
      final scores = _intMap(r['scores']);
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.grit);
        llm['grit'] = {
          'scores': scores,
          if (r['quartile'] != null) 'quartile': r['quartile'],
        };
        final total = scores['total'] ?? 0;
        if (total >= 75) addTrait('Gritty');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.grit] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // ── Self-efficacy ─────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.selfEfficacy);
    if (r != null) {
      final scores = _intMap(r['scores']);
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.selfEfficacy);
        llm['selfEfficacy'] = {
          'scores': scores,
          if (r['band'] != null) 'band': r['band'],
        };
        final norm = scores['gse_normalised'] ?? 0;
        if (norm >= 60) addTrait('Confident');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.selfEfficacy] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // ── Career Decision Efficacy ──────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.careerDecisionEfficacy);
    if (r != null) {
      final scores = _intMap(r['scores']);
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.careerDecisionEfficacy);
        llm['careerDecisionEfficacy'] = {
          'scores': scores,
          if (r['band'] != null) 'band': r['band'],
          if (r['strongest'] != null) 'strongest': r['strongest'],
          if (r['growth_area'] != null) 'growth_area': r['growth_area'],
        };
        final total = scores['total'] ?? 0;
        if (total >= 70) addTrait('Career-ready');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.careerDecisionEfficacy] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // ── Decision style ────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.decisionStyle);
    if (r != null) {
      final scores = _intMap(r['scores']);
      final top2 = (r['top2'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[];
      if (scores.isNotEmpty || top2.isNotEmpty) {
        completed.add(AssessmentKind.decisionStyle);
        llm['decisionStyle'] = {
          if (scores.isNotEmpty) 'scores': scores,
          if (top2.isNotEmpty) 'top2': top2,
        };
        if (top2.isNotEmpty) addTrait('${_titleCase(top2.first)} decider');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.decisionStyle] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // ── Growth mindset ────────────────────────────────────────────────────
  try {
    final r = peek(AssessmentKind.growthMindset);
    if (r != null) {
      final scores = _intMap(r['scores']);
      if (scores.isNotEmpty) {
        completed.add(AssessmentKind.growthMindset);
        llm['growthMindset'] = {
          'scores': scores,
          if (r['quadrant'] != null) 'quadrant': r['quadrant'],
        };
        final growth = scores['growth'] ?? 0;
        final internal = scores['internal'] ?? 0;
        if (growth > 50) addTrait('Growth-minded');
        if (internal > 50) addTrait('Inner-driven');
        final subtitle = (r['subtitle'] as String?) ?? '';
        final headline = (r['headline'] as String?) ?? '';
        summaries[AssessmentKind.growthMindset] =
            subtitle.isNotEmpty ? subtitle : (headline.isNotEmpty ? headline : '');
      }
    }
  } catch (_) {}

  // Trim trait strip to 8.
  final trimmed = traits.take(8).toList(growable: false);

  return ProfileSynthesis(
    completedCount: completed.length,
    totalCount: AssessmentKind.values.length,
    completedKinds: completed,
    topTraits: trimmed,
    oneLineSummaries: summaries,
    rawScoresForLlm: llm,
  );
}

// ── Helpers ─────────────────────────────────────────────────────────────

Map<String, int> _intMap(Object? raw) {
  if (raw is! Map) return const {};
  final out = <String, int>{};
  for (final entry in raw.entries) {
    final v = entry.value;
    if (v is num) out[entry.key.toString()] = v.toInt();
  }
  return out;
}

Map<String, double> _doubleMap(Object? raw) {
  if (raw is! Map) return const {};
  final out = <String, double>{};
  for (final entry in raw.entries) {
    final v = entry.value;
    if (v is num) out[entry.key.toString()] = v.toDouble();
  }
  return out;
}

/// Returns the [n] highest-scoring keys, descending.
List<String> _topKeys(Map<String, int> scores, int n) {
  if (scores.isEmpty) return const [];
  final entries = scores.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return entries.take(n).map((e) => e.key).toList(growable: false);
}

String _titleCase(String input) {
  if (input.isEmpty) return input;
  return input
      .split(RegExp(r'[\s_]+'))
      .where((p) => p.isNotEmpty)
      .map((p) =>
          p[0].toUpperCase() + (p.length > 1 ? p.substring(1).toLowerCase() : ''))
      .join(' ');
}

const _riasecNames = <String, String>{
  'R': 'Realistic',
  'I': 'Investigative',
  'A': 'Artistic',
  'S': 'Social',
  'E': 'Enterprising',
  'C': 'Conventional',
};

String _riasecLabel(String letter) =>
    _riasecNames[letter.toUpperCase()] ?? letter;

String _riasecPhrase(List<String> letters) {
  if (letters.isEmpty) return 'a mix of interests';
  if (letters.length == 1) return _riasecLabel(letters[0]);
  return '${_riasecLabel(letters[0])} and ${_riasecLabel(letters[1])}';
}

const _bigFiveLabels = <String, String>{
  'O': 'Open',
  'C': 'Conscientious',
  'E': 'Extraverted',
  'A': 'Agreeable',
  'S': 'Calm',
  'N': 'Sensitive',
};

String _bigFiveLabel(String key) =>
    _bigFiveLabels[key.toUpperCase()] ?? _titleCase(key);
