import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../assessments/riasec/riasec_screen.dart';
import '../home_screen.dart';
import 'onboarding_state.dart';

/// First-launch onboarding wizard — 5 pages, skippable from page 2 onward.
///
/// Design language: a living violet aurora backdrop with drifting light orbs,
/// floating white cards, and staggered entrance animations that replay every
/// time a page becomes active. Same flow, same data — richer motion.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();

  static const List<String> _gradeOptions = [
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11',
    'Class 12',
    '1st year college',
    '2nd year college',
    '3rd year college',
    'Final year',
    'Out of school',
    'Prefer not to say',
  ];

  int _page = 0;
  String? _grade;
  bool _finishing = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() => _goTo(_page + 1);

  Future<void> _persistProfile() async {
    final name = _nameController.text.trim();
    final grade = _grade;
    if (name.isEmpty && (grade == null || grade.isEmpty)) return;
    await OnboardingState.writeProfile(
      UserProfile(
        firstName: name.isEmpty ? null : name,
        gradeLabel: grade,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _finish({bool skip = false}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await _persistProfile();
    await OnboardingState.markCompleted();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  Future<void> _takeQuiz() async {
    await _persistProfile();
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RiasecAssessmentScreen()));
    if (!mounted) return;
    _next();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _Palette.violetDeep,
        body: Stack(
          children: [
            // ── Living aurora backdrop ──────────────────────────────────
            const Positioned.fill(child: _AuroraBackground()),
            // ── Foreground ──────────────────────────────────────────────
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _TopBar(
                    page: _page,
                    onSkip: _page == 0 ? null : () => _finish(skip: true),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [
                        _WelcomePage(active: _page == 0, onStart: _next),
                        _NameGradePage(
                          active: _page == 1,
                          nameController: _nameController,
                          grade: _grade,
                          gradeOptions: _gradeOptions,
                          onGradeChanged: (g) => setState(() => _grade = g),
                          onNext: _next,
                        ),
                        _PrimerPage(
                          active: _page == 2,
                          onTakeQuiz: _takeQuiz,
                          onSkip: _next,
                        ),
                        _SwipePrimerPage(active: _page == 3, onNext: _next),
                        _FinishPage(
                          active: _page == 4,
                          name: _nameController.text.trim(),
                          finishing: _finishing,
                          onFinish: _finish,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Palette
// ══════════════════════════════════════════════════════════════════════════

class _Palette {
  static const violet = Color(0xFF7C5CFF);
  static const violetDeep = Color(0xFF5A3DE8);
  static const violetSoft = Color(0xFF9B7BFF);
  static const indigo = Color(0xFF4326B5);
  static const ink = Color(0xFF151420);
  static const body = Color(0xFF454A5E);
  static const muted = Color(0xFF8B90A6);
  static const field = Color(0xFFF4F5FA);
}

// ══════════════════════════════════════════════════════════════════════════
//  Animated aurora background + drifting light orbs
// ══════════════════════════════════════════════════════════════════════════

class _AuroraBackground extends StatefulWidget {
  const _AuroraBackground();

  @override
  State<_AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<_AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value * 2 * math.pi;
        // Slowly orbit the gradient direction for a breathing, living feel.
        final begin = Alignment(math.cos(t) * 0.9, math.sin(t) * 0.9);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: begin,
              end: -begin,
              colors: const [
                _Palette.violetSoft,
                _Palette.violet,
                _Palette.violetDeep,
                _Palette.indigo,
              ],
              stops: const [0.0, 0.4, 0.75, 1.0],
            ),
          ),
          child: Stack(
            children: [
              _Orb(
                size: 300,
                color: Colors.white.withValues(alpha: 0.16),
                dx: 0.7 + 0.18 * math.sin(t),
                dy: 0.12 + 0.06 * math.cos(t * 1.3),
              ),
              _Orb(
                size: 240,
                color: const Color(0xFFB49BFF).withValues(alpha: 0.22),
                dx: 0.12 + 0.1 * math.cos(t * 0.8),
                dy: 0.68 + 0.08 * math.sin(t),
              ),
              _Orb(
                size: 180,
                color: const Color(0xFF6A48F5).withValues(alpha: 0.28),
                dx: 0.85 + 0.08 * math.cos(t * 1.1),
                dy: 0.85 + 0.05 * math.sin(t * 0.7),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A soft, blur-free glow blob positioned by fractional [dx]/[dy].
class _Orb extends StatelessWidget {
  const _Orb({
    required this.size,
    required this.color,
    required this.dx,
    required this.dy,
  });

  final double size;
  final Color color;
  final double dx;
  final double dy;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        return Positioned(
          left: box.maxWidth * dx - size / 2,
          top: box.maxHeight * dy - size / 2,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color, color.withValues(alpha: 0)],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Top bar — logo chip · progress pills · skip
// ══════════════════════════════════════════════════════════════════════════

class _TopBar extends StatelessWidget {
  const _TopBar({required this.page, required this.onSkip});
  final int page;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(7),
            child: Image.asset(
              'assets/branding/cinute_icon.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.school_rounded,
                color: _Palette.violet,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: List.generate(5, (i) {
                final done = i < page;
                final active = i == page;
                return Expanded(
                  flex: active ? 2 : 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 340),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    height: 6,
                    decoration: BoxDecoration(
                      color: (done || active)
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          if (onSkip != null)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.9),
                textStyle: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              child: const Text('Skip'),
            )
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Staggered entrance — fades + slides its child in when [active] flips true,
//  and resets when the page leaves, so the motion replays on every visit.
// ══════════════════════════════════════════════════════════════════════════

class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.active,
    required this.step,
    required this.child,
    this.dy = 26,
  });

  final bool active;
  final int step;
  final Widget child;
  final double dy;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.active) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: 70 * widget.step), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void didUpdateWidget(covariant _Reveal old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _c.value = 0;
      _schedule();
    } else if (!widget.active && old.active) {
      _timer?.cancel();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        return Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, widget.dy * (1 - curved.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Shared scaffolding
// ══════════════════════════════════════════════════════════════════════════

class _Scroll extends StatelessWidget {
  const _Scroll({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: _Palette.indigo.withValues(alpha: 0.28),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Primary button — gradient fill + press-scale micro-interaction
// ══════════════════════════════════════════════════════════════════════════

class _VioletBtn extends StatefulWidget {
  const _VioletBtn({
    required this.label,
    required this.onTap,
    this.icon,
    this.loading = false,
    this.outlined = false,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final bool outlined;

  @override
  State<_VioletBtn> createState() => _VioletBtnState();
}

class _VioletBtnState extends State<_VioletBtn> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final child = SizedBox(
      width: double.infinity,
      height: 54,
      child: widget.outlined
          ? OutlinedButton(
              onPressed: widget.onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: _Palette.violet,
                side: const BorderSide(color: _Palette.violet, width: 1.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: GoogleFonts.outfit(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(widget.label),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: enabled
                    ? const LinearGradient(
                        colors: [_Palette.violet, _Palette.violetDeep],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFCCC6F5), Color(0xFFCCC6F5)],
                      ),
                boxShadow: enabled && !_down
                    ? [
                        BoxShadow(
                          color: _Palette.violet.withValues(alpha: 0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: widget.onTap,
                  splashColor: Colors.white.withValues(alpha: 0.18),
                  child: Center(
                    child: widget.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.label,
                                style: GoogleFonts.outfit(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              if (widget.icon != null) ...[
                                const SizedBox(width: 8),
                                Icon(widget.icon, color: Colors.white, size: 18),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ),
    );

    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  1. Welcome — glowing avatar with orbiting sparks
// ══════════════════════════════════════════════════════════════════════════

class _GlowingAvatar extends StatefulWidget {
  const _GlowingAvatar();

  @override
  State<_GlowingAvatar> createState() => _GlowingAvatarState();
}

class _GlowingAvatarState extends State<_GlowingAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final t = _anim.value * 2 * math.pi;
        final pulse = 0.5 + 0.5 * math.sin(t);
        return SizedBox(
          width: 150,
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer breathing halo
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.22 + 0.16 * pulse),
                      blurRadius: 28 + 16 * pulse,
                      spreadRadius: 2 + 4 * pulse,
                    ),
                  ],
                ),
              ),
              // Orbiting sparks
              for (var i = 0; i < 3; i++)
                Transform.translate(
                  offset: Offset(
                    64 * math.cos(t + i * 2.09),
                    64 * math.sin(t + i * 2.09),
                  ),
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              child!,
            ],
          ),
        );
      },
      child: Container(
        width: 96,
        height: 96,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEDE8FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(22),
        child: Image.asset(
          'assets/branding/cinute_icon.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.school_rounded,
            color: _Palette.violet,
            size: 40,
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.active, required this.onStart});
  final bool active;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _Scroll(
      children: [
        const SizedBox(height: 8),
        _Reveal(
          active: active,
          step: 0,
          dy: 12,
          child: const Center(child: _GlowingAvatar()),
        ),
        const SizedBox(height: 24),
        _Reveal(
          active: active,
          step: 1,
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Hi!',
                      style: GoogleFonts.outfit(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: _Palette.violet,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text('👋', style: TextStyle(fontSize: 32)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "I'm Career Browser — a friendly guide to help you "
                  "figure out what you want to be when you grow up. "
                  "Let's get to know you first.",
                  style: GoogleFonts.outfit(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                    color: _Palette.body,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                _VioletBtn(
                  label: "Let's start",
                  icon: Icons.arrow_forward_rounded,
                  onTap: onStart,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  2. Name + grade — chip selector
// ══════════════════════════════════════════════════════════════════════════

class _NameGradePage extends StatelessWidget {
  const _NameGradePage({
    required this.active,
    required this.nameController,
    required this.grade,
    required this.gradeOptions,
    required this.onGradeChanged,
    required this.onNext,
  });

  final bool active;
  final TextEditingController nameController;
  final String? grade;
  final List<String> gradeOptions;
  final ValueChanged<String?> onGradeChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _Scroll(
      children: [
        _Reveal(
          active: active,
          step: 0,
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tell me about you',
                  style: GoogleFonts.outfit(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: _Palette.ink,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Totally optional — skip to stay anonymous.',
                  style: GoogleFonts.outfit(
                    fontSize: 13.5,
                    color: _Palette.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'YOUR FIRST NAME',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _Palette.violet,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.words,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _Palette.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. Asha (optional)',
                    hintStyle: GoogleFonts.outfit(
                      color: const Color(0xFFB0B5CC),
                      fontWeight: FontWeight.w500,
                    ),
                    counterText: '',
                    filled: true,
                    fillColor: _Palette.field,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _Palette.violet.withValues(alpha: 0.20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _Palette.ink.withValues(alpha: 0.10),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: _Palette.violet,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'WHERE ARE YOU IN YOUR STUDIES?',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _Palette.violet,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in gradeOptions)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onGradeChanged(g);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: grade == g ? _Palette.violet : _Palette.field,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: grade == g
                                  ? _Palette.violet
                                  : _Palette.ink.withValues(alpha: 0.08),
                              width: 1.5,
                            ),
                            boxShadow: grade == g
                                ? [
                                    BoxShadow(
                                      color: _Palette.violet
                                          .withValues(alpha: 0.28),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            g,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: grade == g
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: grade == g ? Colors.white : _Palette.body,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                _VioletBtn(
                  label: 'Next',
                  icon: Icons.arrow_forward_rounded,
                  onTap: onNext,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  3. RIASEC primer — spinning compass
// ══════════════════════════════════════════════════════════════════════════

class _SpinningCompass extends StatefulWidget {
  const _SpinningCompass();

  @override
  State<_SpinningCompass> createState() => _SpinningCompassState();
}

class _SpinningCompassState extends State<_SpinningCompass>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            _Palette.violet.withValues(alpha: 0.16),
            _Palette.violet.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _Palette.violet.withValues(alpha: 0.20)),
      ),
      alignment: Alignment.center,
      child: RotationTransition(
        turns: _anim,
        child: const Text('🧭', style: TextStyle(fontSize: 38)),
      ),
    );
  }
}

class _PrimerPage extends StatelessWidget {
  const _PrimerPage({
    required this.active,
    required this.onTakeQuiz,
    required this.onSkip,
  });
  final bool active;
  final VoidCallback onTakeQuiz;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return _Scroll(
      children: [
        _Reveal(
          active: active,
          step: 0,
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: _SpinningCompass()),
                const SizedBox(height: 18),
                Text(
                  'A quick interest quiz',
                  style: GoogleFonts.outfit(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: _Palette.ink,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "We'll start with a fast 30-question interest quiz so the "
                  "cards we show you are actually relevant. About 4 minutes.",
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    color: _Palette.body,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                _VioletBtn(
                  label: 'Take the quiz now',
                  icon: Icons.play_arrow_rounded,
                  onTap: onTakeQuiz,
                ),
                const SizedBox(height: 12),
                _VioletBtn(
                  label: "Skip — I'll explore freely",
                  onTap: onSkip,
                  outlined: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  4. Swipe primer — interactive drag-card simulator
// ══════════════════════════════════════════════════════════════════════════

class _SwipePrimerPage extends StatelessWidget {
  const _SwipePrimerPage({required this.active, required this.onNext});
  final bool active;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _Scroll(
      children: [
        _Reveal(
          active: active,
          step: 0,
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How the deck works',
                  style: GoogleFonts.outfit(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: _Palette.ink,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Practice flipping and choosing cards below to learn!',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: _Palette.muted,
                  ),
                ),
                const SizedBox(height: 18),
                const _InteractiveCardSimulator(),
                const SizedBox(height: 24),
                _VioletBtn(
                  label: 'Got it',
                  icon: Icons.check_rounded,
                  onTap: onNext,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InteractiveCardSimulator extends StatefulWidget {
  const _InteractiveCardSimulator();

  @override
  State<_InteractiveCardSimulator> createState() =>
      _InteractiveCardSimulatorState();
}

class _InteractiveCardSimulatorState extends State<_InteractiveCardSimulator> {
  bool _isFront = true;
  double _dragX = 0;
  bool _swiped = false;
  String _status = "Tap to flip. Drag left or right!";

  void _like() {
    setState(() {
      _swiped = true;
      _dragX = 350;
      _status = "Saved! ❤️ Find it in Menu → Saved careers.";
    });
  }

  void _pass() {
    setState(() {
      _swiped = true;
      _dragX = -350;
      _status = "Passed! ✖️ Tap 'Got it' to continue.";
    });
  }

  void _reset() {
    setState(() {
      _swiped = false;
      _dragX = 0;
      _isFront = true;
      _status = "Tap to flip. Drag left or right!";
    });
  }

  @override
  Widget build(BuildContext context) {
    final double rotation = (_dragX / 300).clamp(-0.25, 0.25);

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            if (_swiped) return;
            setState(() {
              _isFront = !_isFront;
              _status = _isFront
                  ? "Card flipped to front!"
                  : "Description revealed! Swipe left/right.";
            });
          },
          onHorizontalDragUpdate: (details) {
            if (_swiped) return;
            setState(() {
              _dragX += details.delta.dx;
              if (_dragX > 80) {
                _status = "Release to SAVE! ❤️";
              } else if (_dragX < -80) {
                _status = "Release to PASS! ✖️";
              } else {
                _status = "Dragging... release to drop";
              }
            });
          },
          onHorizontalDragEnd: (details) {
            if (_swiped) return;
            if (_dragX > 120) {
              _like();
            } else if (_dragX < -120) {
              _pass();
            } else {
              setState(() {
                _dragX = 0;
                _status = "Tap to flip. Drag left or right!";
              });
            }
          },
          child: Transform.translate(
            offset: Offset(_dragX, 0),
            child: Transform.rotate(
              angle: rotation,
              child: AnimatedContainer(
                duration: _dragX == 0
                    ? const Duration(milliseconds: 250)
                    : Duration.zero,
                curve: Curves.easeOut,
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: _isFront
                      ? const LinearGradient(
                          colors: [_Palette.violetSoft, _Palette.violet],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: _isFront ? null : Colors.white,
                  border: Border.all(
                    color: _Palette.violet.withValues(alpha: 0.15),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                child: _isFront
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🚀', style: TextStyle(fontSize: 42)),
                          const SizedBox(height: 10),
                          Text(
                            'Aerospace Engineer',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to flip • Drag/Swipe card',
                            style: GoogleFonts.outfit(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'WHAT THEY DO:',
                            style: GoogleFonts.outfit(
                              color: _Palette.violet,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Design and build aircraft, spacecraft, satellites, and aerospace systems.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: _Palette.ink,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to flip back',
                            style: GoogleFonts.outfit(
                              color: _Palette.muted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _swiped
                ? (_dragX > 0
                      ? const Color(0xFF12B886).withValues(alpha: 0.1)
                      : const Color(0xFFE23048).withValues(alpha: 0.1))
                : _Palette.field,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            _status,
            style: GoogleFonts.outfit(
              color: _swiped
                  ? (_dragX > 0
                        ? const Color(0xFF12B886)
                        : const Color(0xFFE23048))
                  : _Palette.body,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MiniCircleAction(
              icon: Icons.close_rounded,
              color: const Color(0xFFE23048),
              onTap: _swiped ? null : _pass,
            ),
            const SizedBox(width: 16),
            _MiniCircleAction(
              icon: Icons.refresh_rounded,
              color: _Palette.violet,
              onTap: _reset,
            ),
            const SizedBox(width: 16),
            _MiniCircleAction(
              icon: Icons.favorite_rounded,
              color: const Color(0xFF12B886),
              onTap: _swiped ? null : _like,
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniCircleAction extends StatelessWidget {
  const _MiniCircleAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      shape: const CircleBorder(),
      color: Colors.white,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: onTap == null ? Colors.grey[300] : color,
            size: 20,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  5. Finish — confetti burst + celebration
// ══════════════════════════════════════════════════════════════════════════

class _FinishPage extends StatelessWidget {
  const _FinishPage({
    required this.active,
    required this.name,
    required this.finishing,
    required this.onFinish,
  });

  final bool active;
  final String name;
  final bool finishing;
  final Future<void> Function({bool skip}) onFinish;

  @override
  Widget build(BuildContext context) {
    final greeting = name.isEmpty ? "You're all set!" : "Welcome, $name!";
    return Stack(
      children: [
        Positioned.fill(child: _Confetti(active: active)),
        _Scroll(
          children: [
            const SizedBox(height: 12),
            _Reveal(
              active: active,
              step: 0,
              dy: 10,
              child: const Center(child: _CelebrationAnimation()),
            ),
            const SizedBox(height: 20),
            _Reveal(
              active: active,
              step: 1,
              child: _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: GoogleFonts.outfit(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        color: _Palette.ink,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Tap the You tab any time to see your insights, the menu "
                      "for everything else. Have fun exploring.",
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        color: _Palette.body,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _VioletBtn(
                      label: 'Take me to the careers',
                      icon: Icons.arrow_forward_rounded,
                      onTap: finishing ? null : () => onFinish(),
                      loading: finishing,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CelebrationAnimation extends StatefulWidget {
  const _CelebrationAnimation();

  @override
  State<_CelebrationAnimation> createState() => _CelebrationAnimationState();
}

class _CelebrationAnimationState extends State<_CelebrationAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final scale = 1.0 + 0.08 * _anim.value;
        final rotation = 0.05 * (_anim.value - 0.5);
        return Transform.scale(
          scale: scale,
          child: Transform.rotate(angle: rotation, child: child),
        );
      },
      child: const Text('🎉', style: TextStyle(fontSize: 84)),
    );
  }
}

/// One-shot confetti burst that fires whenever [active] flips true.
class _Confetti extends StatefulWidget {
  const _Confetti({required this.active});
  final bool active;

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    const colors = [
      Colors.white,
      Color(0xFFFFD93D),
      Color(0xFFB49BFF),
      Color(0xFF9B7BFF),
      Color(0xFF12B886),
      Color(0xFFFF6B9D),
    ];
    _particles = List.generate(46, (i) {
      return _Particle(
        x: rnd.nextDouble(),
        delay: rnd.nextDouble() * 0.35,
        speed: 0.7 + rnd.nextDouble() * 0.6,
        drift: (rnd.nextDouble() - 0.5) * 0.4,
        size: 6 + rnd.nextDouble() * 7,
        color: colors[rnd.nextInt(colors.length)],
        spin: (rnd.nextDouble() - 0.5) * 8,
        phase: rnd.nextDouble(),
      );
    });
    if (widget.active) _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant _Confetti old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _c.forward(from: 0);
    } else if (!widget.active && old.active) {
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(_particles, _c.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.size,
    required this.color,
    required this.spin,
    required this.phase,
  });

  final double x;
  final double delay;
  final double speed;
  final double drift;
  final double size;
  final Color color;
  final double spin;
  final double phase;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final eased = local * p.speed;
      final y = size.height * (eased * 1.15) - p.size;
      if (y > size.height + p.size) continue;
      final x = size.width * (p.x + p.drift * eased) +
          math.sin((local + p.phase) * 6.28 * 2) * 14;
      final fade = (1 - local).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withValues(alpha: fade)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((local * p.spin) + p.phase * 6.28);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
