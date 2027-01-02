import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../components/buttons/primary_button.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/session_storage.dart';
import '../authentication/role_selection_screen.dart';
import '../tutorial/tutorial_screen.dart';
import '../../core/theme/app_text.dart';

/// First screen. A deep green night brightens into morning, three hostel
/// pictures pop in one after another, then the sheet with the message and the
/// Get Started button rises. Nothing overlaps the text.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  static const _covers = [
    'assets/images/hostels/cover_campus_view.jpg',
    'assets/images/hostels/cover_university_living.jpg',
    'assets/images/hostels/cover_green_valley.jpg',
  ];

  late final AnimationController _intro;
  late final AnimationController _float;
  late final AnimationController _exit;
  bool _opening = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _exit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    _exit.dispose();
    super.dispose();
  }

  Future<void> _openDoor() async {
    if (_opening) return;
    setState(() => _opening = true);
    if (!reduceMotion(context)) await _exit.forward();
    if (!mounted) return;

    var onboardingDone = false;
    try {
      onboardingDone = await SessionStorage.isOnboardingDone();
    } catch (_) {
      onboardingDone = false;
    }
    if (!mounted) return;

    final Widget destination =
        onboardingDone ? const RoleSelectionScreen() : const TutorialScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3B36),
      body: LayoutBuilder(
        builder: (context, box) {
          final heroHeight = (box.maxHeight * 0.47).clamp(250.0, 430.0);
          final total = math.max(box.maxHeight, heroHeight + 380);
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              height: total,
              child: Stack(
                children: [
                  Positioned.fill(child: _sky()),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: heroHeight,
                    child: SafeArea(
                      bottom: false,
                      child: _hero(heroHeight),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: heroHeight - 28,
                    bottom: 0,
                    child: _sheet(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Night to morning: the gradient shifts while the sun climbs.
  Widget _sky() {
    return AnimatedBuilder(
      animation: _intro,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(
          Interval(0.0, 0.8).transform(_intro.value),
        );
        final top = Color.lerp(
            const Color(0xFF082C29), const Color(0xFF0B6F66), t)!;
        final bottom = Color.lerp(
            const Color(0xFF0B3B36), const Color(0xFF58B9A5), t)!;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [top, bottom],
            ),
          ),
          child: CustomPaint(painter: _HillsPainter(t)),
        );
      },
    );
  }

  Widget _hero(double height) {
    return AnimatedBuilder(
      animation: Listenable.merge([_intro, _float, _exit]),
      builder: (context, _) {
        final exit = Curves.easeInCubic.transform(_exit.value);
        final logoIn = Curves.easeOutCubic
            .transform(const Interval(0.05, 0.35).transform(_intro.value));
        return LayoutBuilder(
          builder: (context, box) {
            final cardW = math.min(box.maxWidth * 0.44, 190.0);
            final cardH = math.min(cardW * 1.28, height * 0.56);
            final width = cardH / 1.28;
            return Opacity(
              opacity: 1 - exit,
              child: Transform.scale(
                scale: 1 + exit * 0.08,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 16,
                      left: 24,
                      right: 24,
                      child: Opacity(
                        opacity: logoIn,
                        child: Transform.translate(
                          offset: Offset(0, (1 - logoIn) * -10),
                          child: Semantics(
                            identifier: 'splash_logo',
                            label: 'StayNest',
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  height: 42,
                                  width: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const AppIcon(
                                    AppIcons.homeWorkRounded,
                                    color: AppColors.primary,
                                    size: AppIconSize.md,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'StayNest',
                                  style: TextStyle(
                                    fontSize: AppText.headline,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 76,
                      child: SizedBox(
                        width: width * 2.1,
                        height: cardH + 36,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            _fanCard(0, -width * 0.62, 14, -0.13, width, cardH),
                            _fanCard(2, width * 0.62, 14, 0.13, width, cardH),
                            _fanCard(1, 0, -4, 0, width * 1.06, cardH * 1.06),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// One hostel picture that pops in with a springy overshoot.
  Widget _fanCard(
    int slot,
    double dx,
    double dy,
    double angle,
    double w,
    double h,
  ) {
    const order = [1, 0, 2]; // centre pops first, then left, then right
    final rank = order[slot];
    final start = 0.22 + rank * 0.13;
    final pop = Curves.easeOutBack.transform(
      Interval(start, math.min(start + 0.34, 1), curve: Curves.linear)
          .transform(_intro.value),
    );
    final bob = math.sin((_float.value + slot * 0.33) * math.pi) * 5;
    return Transform.translate(
      offset: Offset(dx, dy + bob),
      child: Transform.rotate(
        angle: angle * pop,
        child: Transform.scale(
          scale: pop.clamp(0.0, 1.2),
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                _covers[slot],
                fit: BoxFit.cover,
                alignment: Alignment.center,
                cacheWidth: 600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet() {
    return AnimatedBuilder(
      animation: Listenable.merge([_intro, _exit]),
      builder: (context, child) {
        final rise = Curves.easeOutCubic
            .transform(const Interval(0.5, 0.95).transform(_intro.value));
        final exit = Curves.easeInCubic.transform(_exit.value);
        return Transform.translate(
          offset: Offset(0, (1 - rise) * 80 + exit * 120),
          child: Opacity(opacity: rise * (1 - exit), child: child),
        );
      },
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find your perfect student hostel.',
                  style: TextStyle(
                    fontSize: AppText.display,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explore verified hostels, compare facilities and discover '
                  'affordable student accommodation in Rawalpindi and '
                  'Islamabad.',
                  style: TextStyle(
                    fontSize: AppText.body,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  text: _opening ? 'Opening your new home...' : 'Get Started',
                  onPressed: _openDoor,
                  icon: _opening
                      ? AppIcons.doorSlidingRounded
                      : AppIcons.arrowForwardRounded,
                  height: 58,
                  isBusy: _opening,
                  semanticsId: _opening ? 'btn_opening' : 'btn_get_started',
                ),
                const SizedBox(height: 14),
                const Center(
                  child: Text(
                    'A smarter way to find your next home.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: AppText.small,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two soft ridgelines of the Margalla hills along the bottom of the sky.
class _HillsPainter extends CustomPainter {
  final double t;
  _HillsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height * 0.56;
    void ridge(double y, double amp, double phase, Color color) {
      final path = Path()..moveTo(0, size.height);
      path.lineTo(0, y);
      const steps = 40;
      for (var i = 0; i <= steps; i++) {
        final x = size.width * i / steps;
        final wave = math.sin(i / steps * math.pi * 2.2 + phase) * amp +
            math.sin(i / steps * math.pi * 5.1 + phase * 2) * amp * 0.35;
        path.lineTo(x, y - wave);
      }
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    // Sun glow behind the hills.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE2A8).withValues(alpha: 0.55 * t),
          const Color(0x00FFE2A8),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.78, base - 40 * t),
          radius: size.width * 0.55,
        ),
      );
    canvas.drawRect(Offset.zero & size, glow);

    ridge(base, 22, 0.6, Color.lerp(const Color(0xFF0A4A44), const Color(0xFF2E8F7F), t)!.withValues(alpha: 0.75));
    ridge(base + 40, 16, 2.1, Color.lerp(const Color(0xFF083A36), const Color(0xFF14675D), t)!);
  }

  @override
  bool shouldRepaint(_HillsPainter old) => old.t != t;
}
