import 'package:flutter/material.dart';

import '../data/api_errors.dart';
import '../theme/app_theme.dart';

/// Wraps an arbitrary thrown [Object] (e.g. `snapshot.error`) into the
/// nearest matching [ApiError]. Repository code already maps known
/// exceptions, but `FutureBuilder.snapshot.error` is statically `Object?`,
/// so call-sites use this helper to feed [ErrorView] safely.
ApiError asApiError(Object error) {
  if (error is ApiError) return error;
  return UnknownApiError(cause: error);
}

/// Unified error presentation used by every screen in the app.
///
/// Renders:
///   * an icon chosen from the [ApiError] subtype (network / timeout / generic),
///   * the friendly [ApiError.userMessage],
///   * an optional Retry button, shown only when both [onRetry] is provided
///     AND [ApiError.canRetry] is true,
///   * an optional "Show details" expander that prints the raw cause in a
///     monospace box for the curious / for dev builds.
///
/// Use `compact: true` for inline embedding in a list cell — it strips the
/// big icon and the expander and tightens padding, while keeping the same
/// retry affordance and friendly message.
class ErrorView extends StatefulWidget {
  const ErrorView({
    super.key,
    required this.error,
    this.onRetry,
    this.compact = false,
  });

  final ApiError error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  bool _detailsOpen = false;

  IconData get _icon {
    final e = widget.error;
    if (e is NetworkError) return Icons.cloud_off_rounded;
    if (e is TimeoutError) return Icons.schedule_rounded;
    return Icons.error_outline_rounded;
  }

  bool get _showRetry =>
      widget.onRetry != null && widget.error.canRetry;

  @override
  Widget build(BuildContext context) {
    return widget.compact ? _buildCompact(context) : _buildFull(context);
  }

  Widget _buildFull(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    final cause = widget.error.cause;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: tc.cardSurface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(_icon, size: 40, color: tc.error),
              ),
              const SizedBox(height: 18),
              Text(
                widget.error.userMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: tc.heading,
                      height: 1.3,
                    ),
              ),
              if (_showRetry) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
              if (cause != null) ...[
                const SizedBox(height: 18),
                _DetailsExpander(
                  open: _detailsOpen,
                  onToggle: () =>
                      setState(() => _detailsOpen = !_detailsOpen),
                  cause: cause.toString(),
                  surface: tc.cardSurface,
                  bodyColor: tc.bodyOnPrimary,
                  accent: tc.heading,
                  radius: shape.radiusMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(shape.radiusMedium),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(_icon, size: 22, color: tc.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.error.userMessage,
              style: TextStyle(
                color: tc.bodyOnPrimary,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ),
          if (_showRetry) ...[
            const SizedBox(width: 10),
            TextButton(
              onPressed: widget.onRetry,
              style: TextButton.styleFrom(
                foregroundColor: tc.buttonFg,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailsExpander extends StatelessWidget {
  const _DetailsExpander({
    required this.open,
    required this.onToggle,
    required this.cause,
    required this.surface,
    required this.bodyColor,
    required this.accent,
    required this.radius,
  });

  final bool open;
  final VoidCallback onToggle;
  final String cause;
  final Color surface;
  final Color bodyColor;
  final Color accent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          onPressed: onToggle,
          style: TextButton.styleFrom(
            foregroundColor: accent,
            visualDensity: VisualDensity.compact,
          ),
          icon: Icon(
            open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            size: 20,
          ),
          label: Text(open ? 'Hide details' : 'Show details'),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 180),
          firstChild: const SizedBox(height: 0, width: double.infinity),
          secondChild: Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Text(
              cause,
              style: TextStyle(
                fontFamily: 'monospace',
                fontFamilyFallback: const ['Courier', 'Courier New'],
                fontSize: 12,
                height: 1.4,
                color: bodyColor.withValues(alpha: 0.8),
              ),
            ),
          ),
          crossFadeState:
              open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        ),
      ],
    );
  }
}
