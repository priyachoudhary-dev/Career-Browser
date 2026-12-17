import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Shared card-style section used by the About + Disclaimer screens.
///
/// Renders a white rounded card with a deep-magenta heading on top of the
/// magenta app background so headings and body copy are legible without
/// hardcoding any colours — every token is pulled from [AppTokens].
class BrandingSection extends StatelessWidget {
  const BrandingSection({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 18),
  });

  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final c = tokens.colors;
    final s = tokens.shape;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: c.cardSurface,
        borderRadius: BorderRadius.circular(s.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            offset: const Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: c.appBackgroundDeep,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
          ],
          DefaultTextStyle.merge(
            style: TextStyle(
              color: c.bodyOnPrimary,
              fontSize: 14.5,
              height: 1.55,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}
