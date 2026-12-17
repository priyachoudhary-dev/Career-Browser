import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/api_errors.dart';
import '../../data/feedback_repository.dart';
import '../../services/crash_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart';
import '../../widgets/error_view.dart';

/// Categories the user can pick from. Display label ↔ backend `kind` enum.
enum _FeedbackKind {
  bug('Bug', 'bug', Icons.bug_report_outlined),
  idea('Idea', 'idea', Icons.lightbulb_outline),
  careerRequest('Career to add', 'career-request', Icons.add_business_outlined),
  other('Other', 'other', Icons.chat_bubble_outline);

  const _FeedbackKind(this.label, this.apiValue, this.icon);
  final String label;
  final String apiValue;
  final IconData icon;
}

/// In-app feedback form. Sends a JSON payload to the backend's
/// `/api/feedback` endpoint via [FeedbackRepository]. Failures bubble up to
/// an [ErrorView] _and_ are forwarded to Sentry (so we know our own
/// feedback channel is broken).
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const int _maxBody = 4000;

  final _bodyController = TextEditingController();
  final _contactController = TextEditingController();
  final _bodyFocus = FocusNode();
  final _scrollController = ScrollController();

  _FeedbackKind _kind = _FeedbackKind.bug;
  bool _submitting = false;
  bool _success = false;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    // Refresh the char counter and clear stale errors as the user types.
    _bodyController.addListener(() {
      if (mounted) setState(() => _error = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bodyFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _bodyController.dispose();
    _contactController.dispose();
    _bodyFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_submitting && _bodyController.text.trim().length >= 3;

  bool _isValidContact(String s) {
    if (s.isEmpty) return true;
    // Loose: must contain '@' and a '.' after it. Anything else is fine.
    final at = s.indexOf('@');
    if (at <= 0) return false;
    final dot = s.indexOf('.', at);
    return dot > at + 1 && dot < s.length - 1;
  }

  Future<void> _submit() async {
    final body = _bodyController.text.trim();
    if (body.length < 3) return;
    final contactRaw = _contactController.text.trim();
    if (!_isValidContact(contactRaw)) {
      setState(() => _error = const BadRequestError(
            message: 'That email looks off. Leave it blank or fix it.',
          ));
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await FeedbackRepository.instance.send(
        kind: _kind.apiValue,
        body: body,
        contact: contactRaw.isEmpty ? null : contactRaw,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _success = true;
      });
    } catch (e, st) {
      // Forward to Sentry so we know our own feedback path is broken. We
      // intentionally do NOT include the user's typed body in the breadcrumb.
      unawaited(CrashService.captureException(e, st));
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = asApiError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Send feedback')),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _success ? _buildSuccess(tc) : _buildForm(tc),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Form
  // ---------------------------------------------------------------------------

  Widget _buildForm(ThemeColors tc) {
    final charCount = _bodyController.text.characters.length;
    return SingleChildScrollView(
      key: const ValueKey('form'),
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What's this about?",
            style: TextStyle(
              color: tc.heading,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _FeedbackKind.values
                .map((k) => _KindChip(
                      kind: k,
                      selected: _kind == k,
                      onTap: () => setState(() => _kind = k),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Your message',
            style: TextStyle(
              color: tc.heading,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _bodyController,
            focusNode: _bodyFocus,
            minLines: 5,
            maxLines: 10,
            maxLength: _maxBody,
            inputFormatters: [LengthLimitingTextInputFormatter(_maxBody)],
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: "Tell us what happened or what you'd like to see.",
              counterText: '',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$charCount / $_maxBody',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.75),
                fontSize: 11.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Email (so we can reply)',
            style: TextStyle(
              color: tc.heading,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contactController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              hintText: 'optional · you@example.com',
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tc.cardSurface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tc.cardBorder.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: tc.bodyOnPrimary.withValues(alpha: 0.75)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'We also include your app version and Android version so we can reproduce issues.',
                    style: TextStyle(
                      color: tc.bodyOnPrimary.withValues(alpha: 0.85),
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            ErrorView(
              error: _error!,
              onRetry: _submit,
              compact: true,
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: _submitting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(tc.buttonFg),
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_submitting ? 'Sending…' : 'Send feedback'),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "We don't collect your name or IP. The contact email is optional and only used to reply to you.",
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.78),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Success state
  // ---------------------------------------------------------------------------

  Widget _buildSuccess(ThemeColors tc) {
    return Padding(
      key: const ValueKey('success'),
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: tc.cardSurface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_circle_rounded,
                size: 56,
                color: tc.success,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Thank you — your feedback is in.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tc.heading,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "We read every note. If you left an email we'll get back to you.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.85),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final _FeedbackKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        kind.icon,
        size: 16,
        color: selected ? tc.buttonFg : tc.chipFg,
      ),
      label: Text(kind.label),
      labelStyle: TextStyle(
        color: selected ? tc.buttonFg : tc.chipFg,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      backgroundColor: tc.chipBg,
      selectedColor: tc.buttonBg,
      side: BorderSide(
        color: selected
            ? tc.buttonFg.withValues(alpha: 0.35)
            : tc.cardBorder.withValues(alpha: 0.6),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}
