import 'dart:convert';

/// Structured India-context attached to each profession on the detail screen.
///
/// All three blocks are independently optional — a profession may have a
/// `salaryData` but no `demandOutlook`, etc. Backend stores them as JSON
/// strings in the `india_education_path` / `india_salary_data` /
/// `india_demand_outlook` columns; this file parses them defensively so a
/// malformed payload from Gemini never crashes the detail screen.

/// `education_path` — the Indian education ladder for this profession.
class EducationPath {
  const EducationPath({required this.summary, required this.stages});

  final String summary;
  final List<EducationStage> stages;

  static EducationPath? tryParse(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return null;
    final summary = (map['summary'] ?? '').toString().trim();
    final stagesRaw = map['stages'];
    final stages = <EducationStage>[];
    if (stagesRaw is List) {
      for (final entry in stagesRaw) {
        final stage = EducationStage._tryParse(entry);
        if (stage != null) stages.add(stage);
      }
    }
    if (summary.isEmpty && stages.isEmpty) return null;
    return EducationPath(summary: summary, stages: stages);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'summary': summary,
        'stages': stages.map((s) => s.toJson()).toList(),
      };
}

class EducationStage {
  const EducationStage({
    required this.level,
    required this.detail,
    this.exams,
  });

  final String level;
  final String detail;
  final List<String>? exams;

  static EducationStage? _tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final level = (raw['level'] ?? '').toString().trim();
    final detail = (raw['detail'] ?? '').toString().trim();
    if (level.isEmpty && detail.isEmpty) return null;
    List<String>? exams;
    final examsRaw = raw['exams'];
    if (examsRaw is List) {
      final list = examsRaw
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      if (list.isNotEmpty) exams = list;
    }
    return EducationStage(level: level, detail: detail, exams: exams);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'level': level,
        'detail': detail,
        if (exams != null) 'exams': exams,
      };
}

/// `salary_data` — INR salary bands + top hiring cities.
class SalaryData {
  const SalaryData({
    required this.currency,
    this.entryAnnual,
    this.midAnnual,
    this.seniorAnnual,
    this.notes,
    this.topCities = const [],
  });

  final String currency;
  final int? entryAnnual;
  final int? midAnnual;
  final int? seniorAnnual;
  final String? notes;
  final List<String> topCities;

  bool get hasAnyBand =>
      entryAnnual != null || midAnnual != null || seniorAnnual != null;

  static SalaryData? tryParse(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return null;
    final currency = (map['currency'] ?? 'INR').toString().trim();
    final entry = _asInt(map['entry_annual']);
    final mid = _asInt(map['mid_annual']);
    final senior = _asInt(map['senior_annual']);
    final notes = map['notes']?.toString().trim();
    final cities = <String>[];
    final citiesRaw = map['top_cities'];
    if (citiesRaw is List) {
      for (final c in citiesRaw) {
        final s = c?.toString().trim() ?? '';
        if (s.isNotEmpty) cities.add(s);
      }
    }
    if (entry == null && mid == null && senior == null && cities.isEmpty) {
      return null;
    }
    return SalaryData(
      currency: currency.isEmpty ? 'INR' : currency,
      entryAnnual: entry,
      midAnnual: mid,
      seniorAnnual: senior,
      notes: notes == null || notes.isEmpty ? null : notes,
      topCities: cities,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'currency': currency,
        if (entryAnnual != null) 'entry_annual': entryAnnual,
        if (midAnnual != null) 'mid_annual': midAnnual,
        if (seniorAnnual != null) 'senior_annual': seniorAnnual,
        if (notes != null) 'notes': notes,
        if (topCities.isNotEmpty) 'top_cities': topCities,
      };
}

/// `demand_outlook` — growing / stable / declining + drivers + risks.
enum DemandTrend { growing, stable, declining }

extension DemandTrendX on DemandTrend {
  String get label {
    switch (this) {
      case DemandTrend.growing:
        return 'Growing';
      case DemandTrend.stable:
        return 'Stable';
      case DemandTrend.declining:
        return 'Declining';
    }
  }
}

class DemandOutlook {
  const DemandOutlook({
    required this.trend,
    required this.growthRateLabel,
    required this.summary,
    this.drivers = const [],
    this.risks = const [],
  });

  final DemandTrend trend;
  final String growthRateLabel; // 'high' | 'moderate' | 'low'
  final String summary;
  final List<String> drivers;
  final List<String> risks;

  static DemandOutlook? tryParse(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return null;
    final trendStr = (map['trend'] ?? '').toString().trim().toLowerCase();
    DemandTrend trend;
    switch (trendStr) {
      case 'growing':
        trend = DemandTrend.growing;
        break;
      case 'declining':
        trend = DemandTrend.declining;
        break;
      case 'stable':
      default:
        trend = DemandTrend.stable;
    }
    final growthLabel = (map['growth_rate_label'] ?? '').toString().trim().toLowerCase();
    final summary = (map['summary'] ?? '').toString().trim();
    final drivers = <String>[];
    final risks = <String>[];
    final dRaw = map['drivers'];
    if (dRaw is List) {
      for (final d in dRaw) {
        final s = d?.toString().trim() ?? '';
        if (s.isNotEmpty) drivers.add(s);
      }
    }
    final rRaw = map['risks'];
    if (rRaw is List) {
      for (final r in rRaw) {
        final s = r?.toString().trim() ?? '';
        if (s.isNotEmpty) risks.add(s);
      }
    }
    if (summary.isEmpty && drivers.isEmpty && risks.isEmpty) return null;
    return DemandOutlook(
      trend: trend,
      growthRateLabel: growthLabel.isEmpty ? 'moderate' : growthLabel,
      summary: summary,
      drivers: drivers,
      risks: risks,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'trend': switch (trend) {
          DemandTrend.growing => 'growing',
          DemandTrend.declining => 'declining',
          DemandTrend.stable => 'stable',
        },
        'growth_rate_label': growthRateLabel,
        'summary': summary,
        if (drivers.isNotEmpty) 'drivers': drivers,
        if (risks.isNotEmpty) 'risks': risks,
      };
}

// ── shared helpers ───────────────────────────────────────────────────────

Map<String, dynamic>? _asMap(dynamic raw) {
  if (raw == null) return null;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is String && raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
  return null;
}

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) {
    final cleaned = v.replaceAll(RegExp(r'[^0-9\-]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }
  return null;
}
