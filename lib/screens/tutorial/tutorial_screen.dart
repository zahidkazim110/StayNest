import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/session_storage.dart';
import '../authentication/role_selection_screen.dart';
import '../../core/theme/app_text.dart';

const String _imgDir = 'assets/images/hostels/';

/// Four short pages. Each page has its own small scene above and the message
/// below. The scene is scaled to the room that is left, so on a small phone
/// it gets smaller instead of running into the text. Skip and Continue stay
/// on screen while the scene is still moving.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_TutorialData> _pages = [
    _TutorialData(
      title: 'Your next home\nstarts here.',
      description:
          'Discover student hostels around your university without wasting hours searching.',
      top: Color(0xFF0B6F66),
      bottom: Color(0xFF0B3B36),
    ),
    _TutorialData(
      title: 'Your budget.\nYour choice.',
      description:
          'Set your price range, room preference and facilities. Find what matters to you.',
      top: Color(0xFF14806F),
      bottom: Color(0xFF0B3B36),
    ),
    _TutorialData(
      title: 'See it before\nyou choose it.',
      description:
          'Explore hostel locations on the map and compare nearby accommodation options.',
      top: Color(0xFF2A8F7C),
      bottom: Color(0xFF0E4A43),
    ),
    _TutorialData(
      title: 'One step closer\nto feeling home.',
      description:
          'Choose your preferred accommodation and get ready for a better student living experience.',
      top: Color(0xFFB98A36),
      bottom: Color(0xFF0B3B36),
    ),
  ];

  bool get _isLast => _currentPage == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() {
    // Remember that onboarding was seen so it is not shown on every launch.
    SessionStorage.markOnboardingDone();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    );
  }

  void _go(int page) {
    if (reduceMotion(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 520),
      curve: kSettle,
    );
  }

  void _next() => _isLast ? _finish() : _go(_currentPage + 1);

  void _back() {
    if (_currentPage > 0) _go(_currentPage - 1);
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: const Color(0xFF0B3B36),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [page.top, page.bottom],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: _Scene.width,
                        height: _Scene.height,
                        child: _Scene(page: index),
                      ),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: height * 0.6),
                child: _sheet(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 12, 0),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const AppIcon(
              AppIcons.homeWorkRounded,
              color: AppColors.primary,
              size: AppIconSize.sm,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'StayNest',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppText.title,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),
          Semantics(
            identifier: 'btn_skip',
            child: TextButton(
              onPressed: _finish,
              style: TextButton.styleFrom(
                minimumSize: const Size(56, 44),
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Skip',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.body),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheet() {
    final page = _pages[_currentPage];
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: kSettle,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.12),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topLeft,
                    children: [...previous, if (current != null) current],
                  ),
                  child: Column(
                    key: ValueKey(_currentPage),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        page.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppText.display,
                          height: 1.14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.9,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        page.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppText.body,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.only(right: 6),
                    height: 7,
                    width: i == _currentPage ? 26 : 7,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? AppColors.primary
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_currentPage > 0) ...[
                  SizedBox(
                    height: 56,
                    width: 58,
                    child: Semantics(
                      identifier: 'btn_back',
                      label: 'Previous page',
                      button: true,
                      child: OutlinedButton(
                        onPressed: _back,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const AppIcon(AppIcons.arrowBackRounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: Semantics(
                      identifier: _isLast ? 'btn_explore' : 'btn_continue',
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _isLast ? 'Explore StayNest' : 'Continue',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: AppText.body,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const AppIcon(AppIcons.arrowForwardRounded),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}

class _TutorialData {
  final String title;
  final String description;
  final Color top;
  final Color bottom;

  const _TutorialData({
    required this.title,
    required this.description,
    required this.top,
    required this.bottom,
  });
}

/// One scene, drawn on a fixed 300 x 260 canvas. The parent scales the whole
/// canvas down to fit, so nothing inside has to know the screen size.
class _Scene extends StatefulWidget {
  static const double width = 300;
  static const double height = 260;

  final int page;
  const _Scene({required this.page});

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progress of one element, starting at [start] and lasting [length],
  /// both as a fraction of the whole scene.
  double _t(double start, double length, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(
        Interval(start, math.min(start + length, 1.0)).transform(_c.value),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        switch (widget.page) {
          case 0:
            return _discover();
          case 1:
            return _budget();
          case 2:
            return _location();
          default:
            return _ready();
        }
      },
    );
  }

  // Page 1: three hostel pictures pop in one after another.
  Widget _discover() {
    Widget photo(String file, double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D000000),
                blurRadius: 22,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset('$_imgDir$file', fit: BoxFit.cover, cacheWidth: 500),
          ),
        );

    Widget popped(double start, Offset at, double angle, Widget child) {
      final p = _t(start, 0.4, Curves.easeOutBack);
      return Positioned(
        left: at.dx,
        top: at.dy,
        child: Transform.rotate(
          angle: angle * p,
          child: Transform.scale(scale: p.clamp(0.0, 1.15), child: child),
        ),
      );
    }

    final chip = _t(0.62, 0.3);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        popped(0.12, const Offset(6, 40), -0.12,
            photo('cover_campus_view.jpg', 124, 160)),
        popped(0.26, const Offset(170, 40), 0.12,
            photo('cover_green_valley.jpg', 124, 160)),
        popped(0.0, const Offset(74, 6), 0,
            photo('cover_university_living.jpg', 152, 196)),
        Positioned(
          left: 58,
          bottom: 8 - (1 - chip) * 14,
          child: Opacity(
            opacity: chip,
            child: _pill(AppIcons.verifiedRounded, 'Verified hostels near campus'),
          ),
        ),
      ],
    );
  }

  // Page 2: a budget card. The price counts up and the range fills.
  Widget _budget() {
    final card = _t(0.0, 0.3);
    final fill = _t(0.2, 0.5);
    Widget chipItem(String label, bool on, double start) {
      final p = _t(start, 0.25, Curves.easeOutBack);
      return Transform.scale(
        scale: p.clamp(0.0, 1.1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: on ? Colors.white : AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: AppText.small,
            ),
          ),
        ),
      );
    }

    final amount = (9000 + (18000 - 9000) * fill).round();
    return Center(
      child: Transform.translate(
        offset: Offset(0, (1 - card) * 30),
        child: Opacity(
          opacity: card,
          child: Container(
            width: 276,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Monthly budget',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppText.small,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs ${_grouped(amount)}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppText.display,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 28,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final x = box.maxWidth * (0.1 + 0.55 * fill);
                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          Positioned(
                            left: box.maxWidth * 0.1,
                            child: Container(
                              height: 6,
                              width: x - box.maxWidth * 0.1,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          Positioned(
                            left: x - 11,
                            child: Container(
                              height: 22,
                              width: 22,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    chipItem('Single', true, 0.45),
                    chipItem('Double', false, 0.55),
                    chipItem('Shared', false, 0.65),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Page 3: a room picture, a pin that drops onto it, and the distance.
  Widget _location() {
    final photo = _t(0.0, 0.35);
    final drop = _t(0.3, 0.45, Curves.bounceOut);
    final info = _t(0.6, 0.35);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 12,
          right: 12,
          top: 0,
          height: 176,
          child: Opacity(
            opacity: photo,
            child: Transform.scale(
              scale: 0.92 + 0.08 * photo,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D000000),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    '${_imgDir}room_single.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 700,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 44,
          top: 14 + (1 - drop) * -70,
          child: Opacity(
            opacity: _t(0.28, 0.1),
            child: Container(
              height: 46,
              width: 46,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const AppIcon(
                AppIcons.locationOnRounded,
                color: AppColors.primary,
                size: AppIconSize.md,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 4 - (1 - info) * 18,
          child: Opacity(
            opacity: info,
            child: Center(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      AppIcons.locationOnRounded,
                      color: AppColors.primary,
                      size: AppIconSize.sm,
                    ),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'H-13, Islamabad',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: AppText.body,
                          ),
                        ),
                        Text(
                          '0.8 km from campus',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppText.small,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Page 4: the picked hostel and a request that is sent.
  Widget _ready() {
    final photo = _t(0.0, 0.35);
    final card = _t(0.35, 0.35, Curves.easeOutBack);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 22,
          right: 22,
          top: 0,
          height: 190,
          child: Opacity(
            opacity: photo,
            child: Transform.translate(
              offset: Offset(0, (1 - photo) * 24),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D000000),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    '${_imgDir}cover_scholars_inn.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 700,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Center(
            child: Transform.scale(
              scale: card.clamp(0.0, 1.08),
              child: Opacity(
                opacity: card.clamp(0.0, 1.0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 22, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 22,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DrawnCheck(size: 44),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Booking request sent',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: AppText.body,
                            ),
                          ),
                          Text(
                            'Scholars Inn',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppText.small,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, color: AppColors.primary, size: AppIconSize.sm),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: AppText.small,
            ),
          ),
        ],
      ),
    );
  }

  String _grouped(int v) {
    final s = v.toString();
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }
}
