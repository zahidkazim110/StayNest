import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../agent/agent_models.dart';
import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/hostel.dart';
import '../../core/theme/app_text.dart';

/// The round sparkle mark that stands for the agent.
class AgentAvatar extends StatelessWidget {
  final double size;

  const AgentAvatar({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12A395), AppColors.primaryDark],
        ),
      ),
      child: AppIcon(
        AppIcons.autoAwesomeRounded,
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }
}

/// The agent's work log: one row per tool call, drawn as a vertical timeline.
class AgentTimeline extends StatelessWidget {
  final List<AgentStep> steps;

  /// The student pressed stop: unfinished steps are shown as stopped.
  final bool stopped;

  const AgentTimeline({super.key, required this.steps, this.stopped = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          _StepRow(
            key: ValueKey(steps[i].id),
            step: steps[i],
            isLast: i == steps.length - 1,
            stopped: stopped,
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  final AgentStep step;
  final bool isLast;
  final bool stopped;

  const _StepRow({
    super.key,
    required this.step,
    required this.isLast,
    required this.stopped,
  });

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 380),
      curve: kSettle,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: child,
        ),
      ),
      child: Stack(
        children: [
          if (!isLast)
            const Positioned(
              left: 11,
              top: 28,
              bottom: 0,
              width: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.border),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: _StepNode(step: step, stopped: stopped),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          step.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: AppText.body,
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _ToolChip(step.tool),
                      if (step.input != null && step.input!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            step.input!,
                            style: const TextStyle(
                              fontSize: AppText.small,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      if (step.result != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            step.result!,
                            style: const TextStyle(
                              fontSize: AppText.small,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      if (step.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final tag in step.tags) _TagPill(tag),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepNode extends StatelessWidget {
  final AgentStep step;
  final bool stopped;

  const _StepNode({required this.step, required this.stopped});

  @override
  Widget build(BuildContext context) {
    if (step.status == AgentStepStatus.done) {
      return const _StepCheck();
    }
    if (stopped) {
      return Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceSecondary,
        ),
        alignment: Alignment.center,
        child: const AppIcon(
          AppIcons.closeRounded,
          size: AppIconSize.xs,
          color: AppColors.textSecondary,
        ),
      );
    }
    if (reduceMotion(context)) {
      return Container(
        margin: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(1),
      child: CircularProgressIndicator(
        strokeWidth: 2.4,
        color: AppColors.primary,
        backgroundColor: AppColors.primaryLight,
      ),
    );
  }
}

/// A filled circle whose tick draws itself when the step finishes.
class _StepCheck extends StatefulWidget {
  const _StepCheck();

  @override
  State<_StepCheck> createState() => _StepCheckState();
}

class _StepCheckState extends State<_StepCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _TickPainter(_controller.value),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  final double t;

  _TickPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final grow = Curves.easeOutCubic.transform(math.min(1.0, t * 2.2));
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 * grow,
      Paint()..color = AppColors.primary,
    );
    final progress = ((t - 0.3) / 0.7).clamp(0.0, 1.0);
    if (progress <= 0) return;
    final a = Offset(size.width * 0.28, size.height * 0.52);
    final b = Offset(size.width * 0.43, size.height * 0.66);
    final c = Offset(size.width * 0.72, size.height * 0.36);
    final first = (b - a).distance;
    final second = (c - b).distance;
    final drawn = (first + second) * Curves.easeOutCubic.transform(progress);
    final path = Path()..moveTo(a.dx, a.dy);
    if (drawn <= first) {
      final p = Offset.lerp(a, b, drawn / first)!;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(b.dx, b.dy);
      final p = Offset.lerp(b, c, (drawn - first) / second)!;
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t;
}

class _ToolChip extends StatelessWidget {
  final String tool;

  const _ToolChip(this.tool);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(7),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          tool,
          style: const TextStyle(
            fontSize: AppText.caption,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;

  const _TagPill(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: AppText.small,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDark,
          height: 1.2,
        ),
      ),
    );
  }
}

/// The agent's answer: a short summary, the picks with their reasons, and
/// suggestions for what to ask next.
class AgentResultView extends StatelessWidget {
  final AgentRun run;
  final bool isLatest;
  final ValueChanged<String> onFollowUp;
  final ValueChanged<AgentMatch> onOpen;
  final VoidCallback onCompare;

  const AgentResultView({
    super.key,
    required this.run,
    required this.isLatest,
    required this.onFollowUp,
    required this.onOpen,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          run.summary,
          style: const TextStyle(
            fontSize: AppText.body,
            height: 1.45,
            color: AppColors.textPrimary,
          ),
        ),
        if (run.question != null) ...[
          const SizedBox(height: 8),
          Text(
            run.question!,
            style: const TextStyle(
              fontSize: AppText.body,
              height: 1.45,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
        if (run.relaxed.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Notice(lines: run.relaxed),
        ],
        for (var i = 0; i < run.matches.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Reveal(
              index: i,
              child: AgentMatchCard(
                match: run.matches[i],
                rank: i + 1,
                onOpen: () => onOpen(run.matches[i]),
              ),
            ),
          ),
        if (run.request.compare && run.matches.length >= 2) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCompare,
              icon: const AppIcon(
                AppIcons.compareArrowsRounded,
                size: AppIconSize.sm,
                color: AppColors.primary,
              ),
              label: const Text('Open side-by-side comparison'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
        if (isLatest && run.followUps.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in run.followUps)
                _FollowUpChip(label: label, onTap: () => onFollowUp(label)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final List<String> lines;

  const _Notice({required this.lines});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: AppIcon(
              AppIcons.infoOutlineRounded,
              size: AppIconSize.sm,
              color: Color(0xFFB07A1F),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'I had to adjust your request',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppText.small,
                    color: Color(0xFF7A5A1E),
                  ),
                ),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: AppText.small,
                        height: 1.35,
                        color: Color(0xFF7A5A1E),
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

class _FollowUpChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FollowUpChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: AppText.small,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

/// One recommended hostel with the reasons the agent gives for it.
class AgentMatchCard extends StatelessWidget {
  final AgentMatch match;
  final int rank;
  final VoidCallback onOpen;

  const AgentMatchCard({
    super.key,
    required this.match,
    required this.rank,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final hostel = match.hostel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HostelThumb(hostel: hostel, size: 68),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _SmallBadge(
                          label: rank == 1 ? 'Top pick' : 'Pick $rank',
                          background: rank == 1
                              ? AppColors.primary
                              : AppColors.surfaceSecondary,
                          foreground:
                              rank == 1 ? Colors.white : AppColors.textPrimary,
                        ),
                        _SmallBadge(
                          label: '${match.score}% fit',
                          background: AppColors.primaryLight,
                          foreground: AppColors.primaryDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hostel.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppText.body,
                        height: 1.25,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hostel.area,
                      style: const TextStyle(
                        fontSize: AppText.small,
                        height: 1.3,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: formatPkr(match.rent),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppText.subtitle,
                    color: AppColors.primary,
                  ),
                ),
                const TextSpan(
                  text: ' / month',
                  style: TextStyle(
                    fontSize: AppText.small,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _FitBar(score: match.score),
          const SizedBox(height: 10),
          for (final reason in match.reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: AppIcon(
                      AppIcons.checkCircleRounded,
                      size: AppIconSize.xs,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reason,
                      style: const TextStyle(
                        fontSize: AppText.small,
                        height: 1.35,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (match.tradeoff != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: AppIcon(
                      AppIcons.infoOutlineRounded,
                      size: AppIconSize.xs,
                      color: Color(0xFFB07A1F),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      match.tradeoff!,
                      style: const TextStyle(
                        fontSize: AppText.small,
                        height: 1.35,
                        color: Color(0xFF7A5A1E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('View hostel'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _SmallBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppText.caption,
          fontWeight: FontWeight.w700,
          color: foreground,
          height: 1.2,
        ),
      ),
    );
  }
}

/// A thin bar that fills to the fit score.
class _FitBar extends StatelessWidget {
  final int score;

  const _FitBar({required this.score});

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotion(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: score / 100),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 800),
        curve: kSettle,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 6,
          color: AppColors.primary,
          backgroundColor: AppColors.surfaceSecondary,
        ),
      ),
    );
  }
}

class _HostelThumb extends StatelessWidget {
  final Hostel hostel;
  final double size;

  const _HostelThumb({required this.hostel, required this.size});

  Widget _placeholder() {
    return ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: AppIcon(
          AppIcons.apartmentRounded,
          size: size * 0.42,
          color: AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (hostel.coverAsset != null) {
      image = Image.asset(
        hostel.coverAsset!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    } else if (hostel.imagePaths.isNotEmpty) {
      image = Image.file(
        File(hostel.imagePaths.first),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    } else {
      image = _placeholder();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: size, height: size, child: image),
    );
  }
}
