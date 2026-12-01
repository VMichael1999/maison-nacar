import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/widgets/illustration_factory.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../l10n/l10n_ext.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import 'auth_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.autoNavigate = true,
  });

  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timelineController;
  late final AnimationController _bgShiftController;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _timelineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _bgShiftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _navTimer?.cancel();
    if (disableAnimations) {
      _timelineController.value = 1.0;
      _bgShiftController.stop();
      if (widget.autoNavigate) {
        _navTimer = Timer(const Duration(milliseconds: 1200), _goNext);
      }
    } else {
      if (!_timelineController.isAnimating && _timelineController.value == 0) {
        _timelineController.forward();
      }
      if (!_bgShiftController.isAnimating) {
        _bgShiftController.repeat(reverse: true);
      }
      if (widget.autoNavigate) {
        _navTimer = Timer(const Duration(milliseconds: 3600), _goNext);
      }
    }
  }

  void _goNext() {
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    router?.go('/onboarding');
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _timelineController.dispose();
    _bgShiftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    const brandLetters = 'Maison Nácar';

    return Scaffold(
      backgroundColor: t.bg,
      body: AnimatedBuilder(
        animation: Listenable.merge([_timelineController, _bgShiftController]),
        builder: (context, _) {
          final v = _timelineController.value;
          final shift = _bgShiftController.value;
          final orbOpacity = (v / 0.33).clamp(0.0, 1.0) * 0.85;
          final ring1Progress = Curves.easeInOut.transform(
            ((v - 0.055) / 0.305).clamp(0.0, 1.0),
          );
          final ring2Progress = Curves.easeInOut.transform(
            ((v - 0.125) / 0.305).clamp(0.0, 1.0),
          );
          final nProgress = Curves.easeOutCubic.transform(
            ((v - 0.25) / 0.22).clamp(0.0, 1.0),
          );
          final glintProgress = Curves.easeInOut.transform(
            ((v - 0.44) / 0.25).clamp(0.0, 1.0),
          );
          final scriptProgress = Curves.easeOut.transform(
            ((v - 0.55) / 0.22).clamp(0.0, 1.0),
          );
          final barProgress = Curves.easeInOut.transform(
            ((v - 0.055) / 0.83).clamp(0.0, 1.0),
          );

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.0 + shift * 0.6, -1.0 + shift * 0.4),
                end: Alignment(1.0 - shift * 0.4, 1.0 - shift * 0.6),
                colors: NacarTokens.pearlGradient.colors,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Blurred floating orbs
                Positioned(
                  left: -80 + 26 * shift,
                  top: 120 - 30 * shift,
                  child: Opacity(
                    opacity: orbOpacity,
                    child: _BlurredOrb(
                      size: 260,
                      color: NacarTokens.splashOrb1,
                    ),
                  ),
                ),
                Positioned(
                  right: -70 - 20 * shift,
                  top: 300 + 24 * shift,
                  child: Opacity(
                    opacity: orbOpacity,
                    child: _BlurredOrb(
                      size: 220,
                      color: NacarTokens.splashOrb2,
                    ),
                  ),
                ),
                Positioned(
                  left: 90 + 18 * shift,
                  bottom: -60 - 20 * shift,
                  child: Opacity(
                    opacity: orbOpacity,
                    child: _BlurredOrb(
                      size: 240,
                      color: NacarTokens.splashOrb3,
                    ),
                  ),
                ),

                // Center seal + wordmark + script
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(120, 120),
                            painter: _SplashSealRingsPainter(
                              ring1Progress: ring1Progress,
                              ring2Progress: ring2Progress,
                            ),
                          ),
                          Opacity(
                            opacity: nProgress,
                            child: Transform.scale(
                              scale: 0.86 + 0.14 * nProgress,
                              child: ImageFiltered(
                                imageFilter: ImageFilter.blur(
                                  sigmaX: (1.0 - nProgress) * 6.0,
                                  sigmaY: (1.0 - nProgress) * 6.0,
                                ),
                                child: Text(
                                  'N',
                                  style: NacarTypography.cormorant(
                                    size: 54,
                                    color: t.rose,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (glintProgress > 0 && glintProgress < 1)
                            ClipOval(
                              child: SizedBox(
                                width: 96,
                                height: 96,
                                child: FractionalTranslation(
                                  translation: Offset(
                                    -1.2 + 2.4 * glintProgress,
                                    0,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: const Alignment(-0.8, -0.3),
                                        end: const Alignment(0.8, 0.3),
                                        stops: const [0.35, 0.50, 0.65],
                                        colors: [
                                          t.transparent,
                                          t.white.withValues(alpha: 0.85),
                                          t.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Semantics(
                      label: l10n.appName,
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < brandLetters.length; i++)
                              Builder(
                                builder: (context) {
                                  final delay = (1.15 + i * 0.055) / 3.6;
                                  final lp = Curves.easeOutCubic.transform(
                                    ((v - delay) / 0.166).clamp(0.0, 1.0),
                                  );
                                  final ch = brandLetters[i].toUpperCase();
                                  return Opacity(
                                    opacity: lp,
                                    child: Transform.translate(
                                      offset: Offset(0, (1.0 - lp) * 10.0),
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: i == brandLetters.length - 1
                                              ? 0
                                              : 6.6,
                                        ),
                                        child: Text(
                                          ch == ' ' ? '  ' : ch,
                                          style: NacarTypography.jost(
                                            size: 22,
                                            weight: FontWeight.w500,
                                            color: t.ink,
                                            height: 1.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Opacity(
                      opacity: scriptProgress,
                      child: Transform.translate(
                        offset: Offset(0, (1.0 - scriptProgress) * 6.0),
                        child: Text(
                          l10n.splashTagline,
                          style: NacarTypography.script(size: 24),
                        ),
                      ),
                    ),
                  ],
                ),

                // Bottom loading bar
                Positioned(
                  bottom: 78,
                  child: Container(
                    width: 120,
                    height: 2,
                    decoration: BoxDecoration(
                      color: t.rose.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(1),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: barProgress,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              NacarTokens.splashRingGradientColors[0],
                              NacarTokens.splashRingGradientColors[1],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BlurredOrb extends StatelessWidget {
  const _BlurredOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class _SplashSealRingsPainter extends CustomPainter {
  const _SplashSealRingsPainter({
    required this.ring1Progress,
    required this.ring2Progress,
  });

  final double ring1Progress;
  final double ring2Progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Offset.zero & size;
    const gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: NacarTokens.splashRingGradientColors,
    );

    if (ring1Progress > 0) {
      final paint1 = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 54),
        -math.pi / 2,
        2 * math.pi * ring1Progress,
        false,
        paint1,
      );
    }

    if (ring2Progress > 0) {
      final paint2 = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 46),
        -math.pi / 2,
        2 * math.pi * ring2Progress,
        false,
        paint2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashSealRingsPainter oldDelegate) {
    return oldDelegate.ring1Progress != ring1Progress ||
        oldDelegate.ring2Progress != ring2Progress;
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.catalog,
    required this.illustrationFactory,
    required this.clock,
  });

  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;
  final NacarClock clock;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _barController;
  late final AnimationController _floatController;
  Timer? _card1Timer;
  int _currentPage = 0;
  int _card1Tick = 0;

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          if (_currentPage < 2) {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
            );
          }
        }
      });

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _barController.stop();
      _floatController.stop();
      _card1Timer?.cancel();
    } else {
      if (!_barController.isAnimating) {
        _barController.forward(from: 0.0);
      }
      if (!_floatController.isAnimating) {
        _floatController.repeat(reverse: true);
      }
      _startCard1Ticker();
    }
  }

  void _startCard1Ticker() {
    _card1Timer?.cancel();
    if (_currentPage == 0 && !MediaQuery.disableAnimationsOf(context)) {
      _card1Timer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
        if (mounted && _currentPage == 0) {
          setState(() {
            _card1Tick = (_card1Tick + 1) % 5;
          });
        }
      });
    }
  }

  void _finishOnboarding() {
    context.read<AuthBloc>().add(const AuthOnboardingCompleted());
    GoRouter.maybeOf(context)?.go('/login');
  }

  void _onNextPressed() {
    if (_currentPage >= 2) {
      _finishOnboarding();
    } else {
      final disableAnimations = MediaQuery.disableAnimationsOf(context);
      if (disableAnimations) {
        _pageController.jumpToPage(_currentPage + 1);
      } else {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _card1Timer?.cancel();
    _pageController.dispose();
    _barController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final isLast = _currentPage == 2;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
                _card1Tick = 0;
              });
              if (!MediaQuery.disableAnimationsOf(context)) {
                _barController.forward(from: 0.0);
                _startCard1Ticker();
              }
            },
            children: [
              _OnboardingSlide(
                gradient: NacarTokens.onboarding1Gradient,
                title: l10n.onb1Title,
                subtitle: l10n.onb1Subtitle,
                composition: _Slide1Composition(
                  tick: _card1Tick,
                  floatController: _floatController,
                  catalog: widget.catalog,
                  illustrationFactory: widget.illustrationFactory,
                ),
              ),
              _OnboardingSlide(
                gradient: NacarTokens.onboarding2Gradient,
                title: l10n.onb2Title,
                subtitle: l10n.onb2Subtitle,
                composition: _Slide2Composition(
                  floatController: _floatController,
                  catalog: widget.catalog,
                  illustrationFactory: widget.illustrationFactory,
                ),
              ),
              _OnboardingSlide(
                gradient: NacarTokens.onboarding3Gradient,
                title: l10n.onb3Title,
                subtitle: l10n.onb3Subtitle,
                composition: _Slide3Composition(
                  floatController: _floatController,
                  clock: widget.clock,
                ),
              ),
            ],
          ),

          // Skip button
          Positioned(
            top: 60,
            right: 22,
            child: GestureDetector(
              onTap: _finishOnboarding,
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: t.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(19),
                ),
                alignment: Alignment.center,
                child: Text(
                  l10n.skip,
                  style: NacarTypography.jost(
                    size: 14,
                    weight: FontWeight.w500,
                    color: t.ink,
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            left: 30,
            right: 30,
            bottom: 42,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 3 progress bars (34 x 4)
                AnimatedBuilder(
                  animation: _barController,
                  builder: (context, _) {
                    return Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Container(
                            width: 34,
                            height: 4,
                            decoration: BoxDecoration(
                              color: NacarTokens.onboardingBarTrack,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: i < _currentPage
                                  ? 1.0
                                  : i == _currentPage
                                      ? _barController.value
                                      : 0.0,
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: t.rose,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),

                // Circular 64 button that stretches to 168 pill on last page
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onNextPressed,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    width: isLast ? 168 : 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: t.rose,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: NacarTokens.primaryButtonShadow,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isLast) ...[
                          Text(
                            l10n.start,
                            style: NacarTypography.jost(
                              size: 16,
                              weight: FontWeight.w500,
                              color: t.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        NacarIcon('i-chev', size: 26, color: t.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.composition,
  });

  final LinearGradient gradient;
  final String title;
  final String subtitle;
  final Widget composition;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = math.min(600.0, constraints.maxHeight * 0.62);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(48),
              ),
              child: Container(
                height: headerHeight,
                width: double.infinity,
                decoration: BoxDecoration(gradient: gradient),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  alignment: Alignment.center,
                  children: [
                    const CustomPaint(
                      size: Size(560, 560),
                      painter: _ConcentricRingsPainter(),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 440,
                        height: 600,
                        child: composition,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 26, 30, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: NacarTypography.cormorant(
                        size: 40,
                        height: 1.0,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Text(
                        subtitle,
                        style: NacarTypography.jost(
                          size: 15.5,
                          color: t.ink2,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConcentricRingsPainter extends CustomPainter {
  const _ConcentricRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final whitePaint = Paint()
      ..color = NacarTokens.light.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final goldPaint = Paint()
      ..color = NacarTokens.light.gold.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, 130, whitePaint);
    canvas.drawCircle(center, 190, goldPaint);
    canvas.drawCircle(center, 250, whitePaint);

    canvas.drawCircle(
      Offset(center.dx, center.dy - 250),
      4,
      Paint()..color = NacarTokens.light.gold.withValues(alpha: 0.5),
    );
    canvas.drawCircle(
      Offset(center.dx + 190, center.dy),
      3,
      Paint()..color = NacarTokens.light.rose.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) => false;
}

class _Slide1Composition extends StatelessWidget {
  const _Slide1Composition({
    required this.tick,
    required this.floatController,
    required this.catalog,
    required this.illustrationFactory,
  });

  final int tick;
  final AnimationController floatController;
  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sofia = catalog.getStylistById('sofia');

    return AnimatedBuilder(
      animation: floatController,
      builder: (context, _) {
        final dy = -8.0 * floatController.value;
        return Stack(
          children: [
            // Balayage circle on left
            Positioned(
              left: -36,
              top: 120 + dy,
              child: Transform.rotate(
                angle: -8 * math.pi / 180,
                child: Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: t.white.withValues(alpha: 0.75),
                      width: 7,
                    ),
                    boxShadow: NacarTokens.cardShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: illustrationFactory.serviceIllustration(
                    'assets/services/balayage.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Rotated booking card
            Positioned(
              left: 78,
              top: 150 + dy * 0.8,
              child: Transform.rotate(
                angle: 2 * math.pi / 180,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: NacarTokens.tabBarShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Mini stepper
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            left: 14,
                            right: 14,
                            child: Container(
                              height: 1.5,
                              color: t.line,
                              alignment: Alignment.centerLeft,
                              child: AnimatedFractionallySizedBox(
                                duration: const Duration(milliseconds: 350),
                                widthFactor: (math.min(tick, 3) / 3.0)
                                    .clamp(0.0, 1.0),
                                child: Container(
                                  height: 1.5,
                                  color: t.rose,
                                ),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (var j = 0; j < 4; j++)
                                Container(
                                  width: 29,
                                  height: 29,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: j == tick ? t.rose : t.card,
                                    border: Border.all(
                                      color: j <= tick ? t.rose : t.line,
                                      width: 1.5,
                                    ),
                                    boxShadow: j == tick
                                        ? [
                                            BoxShadow(
                                              color: t.rose.withValues(
                                                alpha: 0.14,
                                              ),
                                              spreadRadius: 4,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: NacarIcon(
                                    const [
                                      'i-scissors',
                                      'i-user',
                                      'i-cal',
                                      'i-check',
                                    ][j],
                                    size: 14,
                                    color: j == tick
                                        ? t.white
                                        : j < tick
                                            ? t.rose
                                            : t.ink3,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(height: 1, color: t.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 42,
                                height: 42,
                                child: illustrationFactory.serviceIllustration(
                                  'assets/services/balayage.svg',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Balayage',
                                    style: NacarTypography.cormorant(size: 17),
                                  ),
                                  Text(
                                    '2 h 30 min',
                                    style: NacarTypography.jost(
                                      size: 11.5,
                                      color: t.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'S/ 455',
                              style: NacarTypography.jost(
                                size: 14,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: t.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            illustrationFactory.stylistAvatar(
                              sofia.avatar,
                              size: 42,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sofia.name,
                                    style: NacarTypography.cormorant(size: 17),
                                  ),
                                  Text(
                                    '${sofia.role} · ★ 4.9',
                                    style: NacarTypography.jost(
                                      size: 11.5,
                                      color: t.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: t.line),
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 12),
                        child: Row(
                          children: [
                            for (var j = 0; j < 4; j++) ...[
                              if (j > 0) const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: tick >= 2 && j == 1
                                        ? t.rose
                                        : t.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color:
                                          tick >= 2 && j == 1 ? t.rose : t.line,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    const ['09:30', '10:00', '10:30', '11:00'][j],
                                    style: NacarTypography.jost(
                                      size: 12.5,
                                      weight: FontWeight.w500,
                                      color: tick >= 2 && j == 1
                                          ? t.white
                                          : t.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Mini slider
                      Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: tick >= 4 ? t.success : t.rose,
                          borderRadius: BorderRadius.circular(21),
                        ),
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 24),
                              child: Center(
                                child: Text(
                                  l10n.onb1SlideHint,
                                  style: NacarTypography.jost(
                                    size: 12.5,
                                    color: t.white,
                                  ),
                                ),
                              ),
                            ),
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 400),
                              left: tick >= 4 ? 230 : 4,
                              top: 4,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: t.white,
                                ),
                                alignment: Alignment.center,
                                child: NacarIcon(
                                  tick >= 4 ? 'i-check' : 'i-chev',
                                  size: 16,
                                  color: tick >= 4 ? t.success : t.rose,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Floating pills
            Positioned(
              left: 264,
              top: 112 + dy,
              child: _FloatingPill(
                icon: 'i-check',
                iconBg: t.successSoft,
                iconColor: t.success,
                label: l10n.onb1PillNoCalls,
              ),
            ),
            Positioned(
              left: 36,
              top: 506 + dy,
              child: _FloatingPill(
                icon: 'i-spark',
                iconBg: t.white.withValues(alpha: 0.12),
                iconColor: t.pillSparkIcon,
                label: l10n.onb1PillInstant,
                dark: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Slide2Composition extends StatelessWidget {
  const _Slide2Composition({
    required this.floatController,
    required this.catalog,
    required this.illustrationFactory,
  });

  final AnimationController floatController;
  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sofia = catalog.getStylistById('sofia');
    final elena = catalog.getStylistById('elena');
    final valeria = catalog.getStylistById('valeria');

    return AnimatedBuilder(
      animation: floatController,
      builder: (context, _) {
        final dy = -8.0 * floatController.value;
        return Stack(
          children: [
            // Elena behind (-10 deg)
            Positioned(
              left: 14,
              top: 196 + dy,
              child: Transform.rotate(
                angle: -10 * math.pi / 180,
                child: _MiniStylistCard(
                  stylist: elena,
                  avatarSize: 64,
                  width: 178,
                  illustrationFactory: illustrationFactory,
                ),
              ),
            ),

            // Valeria behind (+9 deg)
            Positioned(
              left: 248,
              top: 206 + dy,
              child: Transform.rotate(
                angle: 9 * math.pi / 180,
                child: _MiniStylistCard(
                  stylist: valeria,
                  avatarSize: 64,
                  width: 178,
                  illustrationFactory: illustrationFactory,
                ),
              ),
            ),

            // Sofia in front
            Positioned(
              left: 117,
              top: 128 + dy * 0.7,
              child: Container(
                width: 206,
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: NacarTokens.tabBarShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    illustrationFactory.stylistAvatar(sofia.avatar, size: 88),
                    const SizedBox(height: 10),
                    Text(
                      sofia.name,
                      style: NacarTypography.cormorant(size: 21),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sofia.role,
                      style: NacarTypography.jost(size: 12, color: t.ink2),
                    ),
                    const SizedBox(height: 8),
                    const StarRatingDisplay(rating: 5, size: 14),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final art in const [
                          'assets/services/balayage.svg',
                          'assets/services/mechas.svg',
                          'assets/services/brushing.svg',
                        ]) ...[
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2.5),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: illustrationFactory.serviceIllustration(
                                    art,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: t.successSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          NacarIcon('i-clock', size: 14, color: t.success),
                          const SizedBox(width: 6),
                          Text(
                            l10n.onb2Tomorrow10,
                            style: NacarTypography.jost(
                              size: 12,
                              weight: FontWeight.w500,
                              color: t.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating pills
            Positioned(
              left: 30,
              top: 104 + dy,
              child: _FloatingPill(
                icon: 'i-star',
                iconBg: t.goldSoft,
                iconColor: t.gold,
                filledIcon: true,
                label: l10n.onb2PillReviews,
              ),
            ),
            Positioned(
              left: 262,
              top: 512 + dy,
              child: _FloatingPill(
                icon: 'i-heart',
                iconBg: t.roseSoft,
                iconColor: t.rose,
                filledIcon: true,
                label: l10n.onb2PillFavorite,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MiniStylistCard extends StatelessWidget {
  const _MiniStylistCard({
    required this.stylist,
    required this.avatarSize,
    required this.width,
    required this.illustrationFactory,
  });

  final Stylist stylist;
  final double avatarSize;
  final double width;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(26),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          illustrationFactory.stylistAvatar(stylist.avatar, size: avatarSize),
          const SizedBox(height: 10),
          Text(
            stylist.name,
            style: NacarTypography.cormorant(size: 18),
          ),
          const SizedBox(height: 2),
          Text(
            stylist.role,
            style: NacarTypography.jost(size: 12, color: t.ink2),
          ),
          const SizedBox(height: 8),
          const StarRatingDisplay(rating: 5, size: 14),
        ],
      ),
    );
  }
}

class _Slide3Composition extends StatelessWidget {
  const _Slide3Composition({
    required this.floatController,
    required this.clock,
  });

  final AnimationController floatController;
  final NacarClock clock;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final today = clock.today;
    final todayIso = NacarDates.toIso(today);
    final tmr = NacarDates.nonSunday(NacarDates.addDays(today, 1));
    final tmrIso = NacarDates.toIso(tmr);

    return AnimatedBuilder(
      animation: floatController,
      builder: (context, _) {
        final dy = -8.0 * floatController.value;
        return Stack(
          children: [
            // Lock screen time
            Positioned(
              left: 0,
              right: 0,
              top: 96,
              child: Column(
                children: [
                  Text(
                    '9:41',
                    style: NacarTypography.cormorant(
                      size: 92,
                      weight: FontWeight.w500,
                      height: 1.0,
                      letterSpacing: -1.8,
                    ),
                  ),
                  Text(
                    NacarDates.capitalize(NacarDates.formatLong(todayIso)),
                    style: NacarTypography.jost(size: 14, color: t.ink2),
                  ),
                ],
              ),
            ),

            // Stacked ghost notifications
            Positioned(
              left: 75,
              top: 384 + dy,
              child: Opacity(
                opacity: 0.5,
                child: Container(
                  width: 290,
                  height: 60,
                  decoration: BoxDecoration(
                    color: t.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 62,
              top: 372 + dy,
              child: Container(
                width: 316,
                height: 60,
                decoration: BoxDecoration(
                  color: t.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),

            // Main notification card
            Positioned(
              left: 55,
              top: 236 + dy * 0.7,
              child: Container(
                width: 330,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: NacarTokens.tabBarShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: t.rose,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'N',
                            style: NacarTypography.cormorant(
                              size: 13,
                              color: t.white,
                              height: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.brandWordmark,
                          style: NacarTypography.jost(
                            size: 11.5,
                            color: t.ink2,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.onb3Now,
                          style: NacarTypography.jost(
                            size: 11.5,
                            color: t.ink3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.onb3NotifTitle,
                      style: NacarTypography.jost(
                        size: 14.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.onb3NotifBody(NacarDates.formatShort(tmrIso)),
                      style: NacarTypography.jost(
                        size: 13,
                        color: t.ink2,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.rose,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.onb3Confirm,
                              style: NacarTypography.jost(
                                size: 13,
                                weight: FontWeight.w500,
                                color: t.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.chip,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.change,
                              style: NacarTypography.jost(
                                size: 13,
                                weight: FontWeight.w500,
                                color: t.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Calendar leaf
            Positioned(
              left: 36,
              top: 470 + dy,
              child: Transform.rotate(
                angle: -8 * math.pi / 180,
                child: Container(
                  width: 78,
                  height: 88,
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: NacarTokens.cardShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        color: t.rose,
                        alignment: Alignment.center,
                        child: Text(
                          NacarDates.dowShortFor(tmr).toUpperCase(),
                          style: NacarTypography.jost(
                            size: 11,
                            weight: FontWeight.w500,
                            color: t.white,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '${tmr.day}',
                            style: NacarTypography.cormorant(
                              size: 40,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Pill
            Positioned(
              left: 206,
              top: 508 + dy,
              child: _FloatingPill(
                icon: 'i-shield',
                iconBg: t.successSoft,
                iconColor: t.success,
                label: l10n.onb3PillFree24h,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    this.filledIcon = false,
    this.dark = false,
  });

  final String icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final bool filledIcon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 8, right: 14),
      decoration: BoxDecoration(
        color: dark ? t.ink : t.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBg,
            ),
            alignment: Alignment.center,
            child: NacarIcon(
              icon,
              size: 15,
              color: iconColor,
              filled: filledIcon,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: NacarTypography.jost(
              size: 13,
              weight: FontWeight.w500,
              color: dark ? t.white : t.ink,
            ),
          ),
        ],
      ),
    );
  }
}
