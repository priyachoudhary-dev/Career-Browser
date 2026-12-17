import 'package:flutter/material.dart';

import '../../data/india_context.dart';
import '../../theme/app_theme.dart';

/// India-specific detail sections (Agent F) rendered at the bottom of the
/// profession detail page. Each section is self-contained and gracefully
/// renders `SizedBox.shrink()` when its data is `null`, so the call site
/// can include them unconditionally.

// ─────────────────────────────────────────────────────────────────────────
// Education path — a vertical timeline of Indian education stages.
// ─────────────────────────────────────────────────────────────────────────
class EducationPathSection extends StatelessWidget {
  const EducationPathSection(this.path, {super.key});

  final EducationPath? path;

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null) return const SizedBox.shrink();
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.shape.radiusMedium + 4),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded,
                  color: tc.detailSectionAccent, size: 22),
              const SizedBox(width: 10),
              Text(
                'Your path in India',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: tc.detailHeading,
                    ),
              ),
            ],
          ),
          if (p.summary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              p.summary,
              style: TextStyle(
                color: tc.detailBody,
                fontSize: 14.5,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 14),
          for (int i = 0; i < p.stages.length; i++)
            _StageRow(
              stage: p.stages[i],
              isFirst: i == 0,
              isLast: i == p.stages.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.isFirst,
    required this.isLast,
  });

  final EducationStage stage;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final accent = tc.detailSectionAccent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: EdgeInsets.only(top: isFirst ? 4 : 6),
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: tc.detailHeading, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: accent.withValues(alpha: 0.45),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      stage.level,
                      style: TextStyle(
                        color: tc.detailHeading,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  if (stage.detail.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      stage.detail,
                      style: TextStyle(
                        color: tc.detailBody,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (stage.exams != null && stage.exams!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: stage.exams!
                          .map((e) => _ExamChip(label: e))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamChip extends StatelessWidget {
  const _ExamChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tc.chipBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: tc.chipFg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Salary + demand outlook — combined card with INR bands, trend chip,
// top hiring cities, drivers (green), risks (amber).
// ─────────────────────────────────────────────────────────────────────────
class SalaryDemandSection extends StatelessWidget {
  const SalaryDemandSection(this.salary, this.demand, {super.key});

  final SalaryData? salary;
  final DemandOutlook? demand;

  @override
  Widget build(BuildContext context) {
    if (salary == null && demand == null) return const SizedBox.shrink();
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.shape.radiusMedium + 4),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded,
                  color: tc.detailSectionAccent, size: 22),
              const SizedBox(width: 10),
              Text(
                'Salary & demand in India',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: tc.detailHeading,
                    ),
              ),
            ],
          ),
          if (salary != null && salary!.hasAnyBand) ...[
            const SizedBox(height: 14),
            _SalaryBands(salary: salary!),
            if ((salary!.notes ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                salary!.notes!,
                style: TextStyle(
                  color: tc.detailBody.withValues(alpha: 0.85),
                  fontSize: 12.5,
                  height: 1.45,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
          if (demand != null) ...[
            const SizedBox(height: 14),
            _DemandRow(demand: demand!),
            if (demand!.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                demand!.summary,
                style: TextStyle(
                  color: tc.detailBody,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ],
            if (demand!.drivers.isNotEmpty) ...[
              const SizedBox(height: 12),
              _BulletList(
                title: 'Why it’s in demand',
                items: demand!.drivers,
                color: tc.success,
                icon: Icons.trending_up_rounded,
              ),
            ],
            if (demand!.risks.isNotEmpty) ...[
              const SizedBox(height: 10),
              _BulletList(
                title: 'Watch out for',
                items: demand!.risks,
                color: const Color(0xFFFFB300), // amber 600
                icon: Icons.warning_amber_rounded,
              ),
            ],
          ],
          if (salary != null && salary!.topCities.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Top hiring cities',
              style: TextStyle(
                color: tc.detailHeading,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: salary!.topCities
                  .map((c) => _CityChip(label: c))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SalaryBands extends StatelessWidget {
  const _SalaryBands({required this.salary});
  final SalaryData salary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SalaryStat(
            label: 'Entry',
            sub: '0–2 yrs',
            value: salary.entryAnnual,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SalaryStat(
            label: 'Mid',
            sub: '~5 yrs',
            value: salary.midAnnual,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SalaryStat(
            label: 'Senior',
            sub: '10+ yrs',
            value: salary.seniorAnnual,
          ),
        ),
      ],
    );
  }
}

class _SalaryStat extends StatelessWidget {
  const _SalaryStat({
    required this.label,
    required this.sub,
    required this.value,
  });

  final String label;
  final String sub;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final formatted = value == null ? '—' : _formatLpa(value!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: tc.detailSectionAccent,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.55),
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatted,
            style: TextStyle(
              color: tc.bodyOnPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemandRow extends StatelessWidget {
  const _DemandRow({required this.demand});
  final DemandOutlook demand;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final (emoji, color) = switch (demand.trend) {
      DemandTrend.growing => ('📈', tc.success),
      DemandTrend.stable => ('→', tc.detailSectionAccent),
      DemandTrend.declining => ('📉', tc.error),
    };
    final trendLabel = '$emoji  ${demand.trend.label} demand';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.6)),
          ),
          child: Text(
            trendLabel,
            style: TextStyle(
              color: tc.detailHeading,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: tc.cardSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: tc.cardBorder.withValues(alpha: 0.3)),
          ),
          child: Text(
            'Growth: ${_titleCase(demand.growthRateLabel)}',
            style: TextStyle(
              color: tc.bodyOnPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({
    required this.title,
    required this.items,
    required this.color,
    required this.icon,
  });

  final String title;
  final List<String> items;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: tc.detailHeading,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: tc.detailBody,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tc.chipBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_city_rounded, size: 13, color: tc.chipFg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: tc.chipFg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Format INR rupees as `₹6 LPA`. 1 LPA = 1,00,000 INR.
String _formatLpa(int rupees) {
  if (rupees <= 0) return '—';
  final lpa = rupees / 100000.0;
  if (lpa >= 100) {
    // Crore range — switch to ₹ Cr to avoid silly numbers like "₹250 LPA".
    final cr = lpa / 100.0;
    final str = cr >= 10
        ? cr.toStringAsFixed(0)
        : cr.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    return '₹$str Cr';
  }
  final rounded = lpa.round();
  return '₹$rounded LPA';
}

String _titleCase(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1).toLowerCase();
}
