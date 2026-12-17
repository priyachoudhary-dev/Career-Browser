import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Fully animated splash screen that matches the Career Browser brand —
/// violet gradient background, the Cinute icon logo in a glowing white pill,
/// "Career Browser" in Outfit Bold, and a subtle shimmer line at the bottom.
///
/// Call [onDone] after the exit animation to route to the gate screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── controllers ────────────────────────────────────────────────────────
  late final AnimationController _enter; // logo + text appear
  late final AnimationController _idle;  // gentle float loop
  late final AnimationController _exit;  // fade out before route change

  // ── enter animations ───────────────────────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _textOffset;
  late final Animation<double> _textOpacity;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _shimmerOpacity;

  // ── idle float ─────────────────────────────────────────────────────────
  late final Animation<double> _floatY;

  // ── exit ───────────────────────────────────────────────────────────────
  late final Animation<double> _exitFade;

  @override
  void initState() {
    super.initState();

    // ── enter controller (1 400 ms) ─────────────────────────────────────
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.55, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.00)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 35,
      ),
    ]).animate(_enter);

    _logoOpacity = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _textOffset = Tween<Offset>(
      begin: const Offset(0, 0.45),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.38, 0.75, curve: Curves.easeOutCubic),
    ));

    _textOpacity = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.38, 0.72, curve: Curves.easeIn),
    );

    _taglineOpacity = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.60, 1.0, curve: Curves.easeIn),
    );

    _shimmerOpacity = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
    );

    // ── idle float (repeating) ───────────────────────────────────────────
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _floatY = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _idle, curve: Curves.easeInOut),
    );

    // ── exit ─────────────────────────────────────────────────────────────
    _exit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _exitFade = CurvedAnimation(parent: _exit, curve: Curves.easeIn);

    // ── sequence ─────────────────────────────────────────────────────────
    _enter.forward().whenComplete(() {
      // Hold for 900 ms then exit
      Future.delayed(const Duration(milliseconds: 900), () async {
        if (!mounted) return;
        await _exit.forward();
        widget.onDone();
      });
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _idle.dispose();
    _exit.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_enter, _idle, _exit]),
      builder: (context, _) {
        return Opacity(
          opacity: 1.0 - _exitFade.value,
          child: Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              // ── Brand gradient — top violet → deep violet bottom ────────
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF9B7BFF), // soft violet top
                    Color(0xFF7C5CFF), // mid violet
                    Color(0xFF5A3DE8), // deep violet bottom
                  ],
                  stops: [0.0, 0.50, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  // ── Background circle decoration ────────────────────────
                  Positioned(
                    top: -size.width * 0.35,
                    right: -size.width * 0.25,
                    child: _Blob(
                      size: size.width * 0.85,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  Positioned(
                    bottom: -size.width * 0.30,
                    left: -size.width * 0.20,
                    child: _Blob(
                      size: size.width * 0.75,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),

                  // ── Dot grid ────────────────────────────────────────────
                  CustomPaint(
                    size: Size(size.width, size.height),
                    painter: _DotGridPainter(),
                  ),

                  // ── Main center content ─────────────────────────────────
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Floating logo pill
                        Transform.translate(
                          offset: Offset(0, _floatY.value),
                          child: Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: _LogoPill(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),

                        // App name
                        SlideTransition(
                          position: _textOffset,
                          child: Opacity(
                            opacity: _textOpacity.value,
                            child: Text(
                              'Career Browser',
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Tagline
                        Opacity(
                          opacity: _taglineOpacity.value,
                          child: Text(
                            'Discover your future career',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.72),
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── "by Cinute InfoMedia" footer ────────────────────────
                  Positioned(
                    bottom: 52,
                    left: 0,
                    right: 0,
                    child: Opacity(
                      opacity: _shimmerOpacity.value,
                      child: Column(
                        children: [
                          // Loading bar
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 80),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.20),
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                minHeight: 2.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/branding/cinute_icon.png',
                                height: 18,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'by Cinute InfoMedia',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.60),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Logo pill ────────────────────────────────────────────────────────────

class _LogoPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.35),
            blurRadius: 0,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Image.asset(
        'assets/branding/cinute_icon.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(
          Icons.school_rounded,
          color: Color(0xFF7C5CFF),
          size: 48,
        ),
      ),
    );
  }
}

// ── Background helpers ───────────────────────────────────────────────────

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    const spacing = 30.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
