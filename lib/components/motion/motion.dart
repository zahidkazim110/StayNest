import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Motion helpers used across StayNest.
///
/// Every helper checks the system "remove animations" setting, so people who
/// turn animations off get the final state straight away.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Easing used for entrances: quick start, long soft landing.
const Curve kSettle = Cubic(0.2, 0.8, 0.2, 1.0);

/// Fades a child in while it rises a few pixels. Plays once, when the widget is
/// first built. [index] staggers a list so cards land one after another.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration step;
  final double offset;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 60),
    this.offset = 18,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: kSettle);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _controller.value = 1;
      return;
    }
    final delay = widget.step * math.min(widget.index, 8);
    Future<void>.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.offset),
          child: child,
        ),
      ),
    );
  }
}

/// Shrinks slightly while pressed and springs back, so every tappable card
/// answers the finger. Does not replace the child's own tap handling when
/// [onTap] is null.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _set(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final animate = !reduceMotion(context);
    final enabled = widget.onTap != null;
    Widget body = AnimatedScale(
      scale: _down && animate ? widget.scale : 1,
      duration: Duration(milliseconds: _down ? 90 : 220),
      curve: _down ? Curves.easeOut : Curves.easeOutBack,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: _focused
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: widget.child,
      ),
    );
    if (!enabled) return body;
    // Touch, keyboard (Enter / Space) and screen readers all reach onTap.
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap!();
              return null;
            },
          ),
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _set(true),
          onPointerUp: (_) => _set(false),
          onPointerCancel: (_) => _set(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: body,
          ),
        ),
      ),
    );
  }
}

/// Counts a number up to [value] the first time it is shown, and between
/// values when it changes.
class CountUp extends StatelessWidget {
  final num value;
  final TextStyle? style;
  final String Function(num) format;
  final Duration duration;

  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.format = _plain,
    this.duration = const Duration(milliseconds: 900),
  });

  static String _plain(num v) => v.round().toString();

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return Text(format(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: kSettle,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// A soft moving highlight over a grey block. Used while content loads.
class Shimmer extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const Shimmer({super.key, this.width, required this.height, this.radius = 14});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // With "remove animations" on, the placeholder stays still.
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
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
        final t = _c.value * 2 - 0.5;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2, 0),
              end: Alignment(t * 2, 0),
              colors: const [
                AppColors.surfaceSecondary,
                Color(0xFFF7FAF8),
                AppColors.surfaceSecondary,
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// A heart that pops when it is switched on.
class HeartPop extends StatelessWidget {
  final bool active;
  final Widget Function(bool active) builder;

  const HeartPop({super.key, required this.active, required this.builder});

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return builder(active);
    return TweenAnimationBuilder<double>(
      key: ValueKey(active),
      tween: Tween(begin: active ? 0.6 : 1.0, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: builder(active),
    );
  }
}

/// A check mark that draws itself, for the booking-sent moment.
class DrawnCheck extends StatefulWidget {
  final double size;
  final Color color;

  const DrawnCheck({
    super.key,
    this.size = 72,
    this.color = AppColors.success,
  });

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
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
      HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _CheckPainter(_c.value, widget.color),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double t;
  final Color color;
  _CheckPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final ring = Curves.easeOutCubic.transform((t / 0.55).clamp(0, 1));
    final fill = Paint()..color = color.withValues(alpha: 0.12 * ring);
    canvas.drawCircle(center, radius * ring, fill);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - stroke.strokeWidth),
      -math.pi / 2,
      2 * math.pi * ring,
      false,
      stroke,
    );
    final tick = Curves.easeOutCubic.transform(((t - 0.45) / 0.55).clamp(0, 1));
    if (tick > 0) {
      final a = Offset(size.width * 0.30, size.height * 0.52);
      final b = Offset(size.width * 0.44, size.height * 0.66);
      final c = Offset(size.width * 0.72, size.height * 0.36);
      final path = Path()..moveTo(a.dx, a.dy);
      final firstLen = (b - a).distance;
      final secondLen = (c - b).distance;
      final drawn = (firstLen + secondLen) * tick;
      if (drawn <= firstLen) {
        final p = Offset.lerp(a, b, drawn / firstLen)!;
        path.lineTo(p.dx, p.dy);
      } else {
        path.lineTo(b.dx, b.dy);
        final p = Offset.lerp(b, c, (drawn - firstLen) / secondLen)!;
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, stroke..strokeWidth = size.width * 0.085);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.color != color;
}
