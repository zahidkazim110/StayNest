import 'dart:async';

import 'package:flutter/material.dart';

import '../../agent/agent_models.dart';
import '../../agent/hostel_agent.dart';
import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/hostel.dart';
import '../hostel_comparison/hostel_comparison_screen.dart';
import '../hostel_details/hostel_details_screen.dart';
import 'agent_widgets.dart';
import '../../core/theme/app_text.dart';
import '../../core/events/app_event.dart';
import '../../core/events/app_events.dart';

/// One question from the student and everything the agent did about it.
class _Turn {
  _Turn(this.prompt);

  final String prompt;
  final List<AgentStep> steps = [];
  AgentRun? run;
  bool running = true;
  bool stopped = false;
  bool expanded = true;
}

/// Ask for a hostel in your own words. The agent reads the request, searches
/// the listings, checks beds, ranks the results and explains each pick, and
/// the screen shows every step as it happens.
class HostelAgentScreen extends StatefulWidget {
  final List<Hostel> hostels;

  /// Sent automatically when the screen opens (used by the guided search).
  final String? initialPrompt;
  final HostelAgent agent;

  const HostelAgentScreen({
    super.key,
    required this.hostels,
    this.initialPrompt,
    this.agent = const LocalHostelAgent(),
  });

  @override
  State<HostelAgentScreen> createState() => _HostelAgentScreenState();
}

class _HostelAgentScreenState extends State<HostelAgentScreen> {
  final List<_Turn> _turns = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  StreamSubscription<AgentEvent>? _subscription;
  AgentRun? _lastRun;

  bool get _busy => _subscription != null;

  @override
  void initState() {
    super.initState();
    final first = widget.initialPrompt;
    if (first != null && first.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(first);
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ask(String text) {
    final prompt = text.trim();
    if (prompt.isEmpty || _busy) return;
    _controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();

    final turn = _Turn(prompt);
    setState(() {
      for (final earlier in _turns) {
        earlier.expanded = false;
      }
      _turns.add(turn);
    });
    _scrollToEnd();
    AppEvents.fire(AppEventName.agentAsked, {
      'prompt': prompt,
      'followUp': _lastRun != null,
    });

    _subscription = widget.agent
        .run(prompt, catalog: widget.hostels, previous: _lastRun)
        .listen(
      (event) {
        if (!mounted) return;
        setState(() {
          final step = event.step;
          switch (event.type) {
            case AgentEventType.stepStarted:
              if (step != null) turn.steps.add(step);
            case AgentEventType.stepFinished:
              if (step != null) {
                final index = turn.steps.indexWhere((s) => s.id == step.id);
                if (index >= 0) turn.steps[index] = step;
              }
            case AgentEventType.finished:
              turn.run = event.run;
              _lastRun = event.run;
              final run = event.run;
              if (run != null) {
                AppEvents.fire(AppEventName.agentAnswered, {
                  'matches': run.matches.length,
                  'loosened': run.relaxed.length,
                  'askedQuestion': run.question != null,
                });
              }
          }
        });
        _scrollToEnd();
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          turn.running = false;
          turn.stopped = true;
          _subscription = null;
        });
      },
      onDone: () {
        if (!mounted) return;
        setState(() {
          turn.running = false;
          _subscription = null;
        });
        _scrollToEnd();
      },
    );
  }

  void _stop() {
    final subscription = _subscription;
    if (subscription == null || _turns.isEmpty) return;
    subscription.cancel();
    setState(() {
      _subscription = null;
      _turns.last.running = false;
      _turns.last.stopped = true;
    });
  }

  void _newSearch() {
    _subscription?.cancel();
    setState(() {
      _subscription = null;
      _turns.clear();
      _lastRun = null;
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (reduceMotion(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 320),
          curve: kSettle,
        );
      }
    });
  }

  void _openHostel(AgentMatch match) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HostelDetailsScreen(hostel: match.hostel),
      ),
    );
  }

  void _openComparison(AgentRun run) {
    final top = run.matches.take(2).map((m) => m.hostel).toList();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HostelComparisonScreen(hostels: top)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'StayNest Agent',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_turns.isNotEmpty)
            IconButton(
              tooltip: 'Start a new search',
              onPressed: _newSearch,
              icon: const AppIcon(AppIcons.refreshRounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _turns.isEmpty
                ? _Welcome(onPick: _ask)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: _turns.length,
                    itemBuilder: (context, index) {
                      final turn = _turns[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _UserBubble(text: turn.prompt),
                            const SizedBox(height: 10),
                            _AgentCard(
                              turn: turn,
                              isLatest: index == _turns.length - 1,
                              onToggle: () => setState(
                                () => turn.expanded = !turn.expanded,
                              ),
                              onFollowUp: _ask,
                              onOpen: _openHostel,
                              onCompare: () {
                                final run = turn.run;
                                if (run != null) _openComparison(run);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          _Composer(
            controller: _controller,
            busy: _busy,
            onSend: () => _ask(_controller.text),
            onStop: _stop,
          ),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String text;

  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.84;
    return Reveal(
      offset: 10,
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(5),
              ),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppText.body,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  final _Turn turn;
  final bool isLatest;
  final VoidCallback onToggle;
  final ValueChanged<String> onFollowUp;
  final ValueChanged<AgentMatch> onOpen;
  final VoidCallback onCompare;

  const _AgentCard({
    required this.turn,
    required this.isLatest,
    required this.onToggle,
    required this.onFollowUp,
    required this.onOpen,
    required this.onCompare,
  });

  String get _status {
    if (turn.stopped) return 'Stopped';
    if (turn.running) {
      return turn.steps.isEmpty ? 'Starting…' : '${turn.steps.last.title}…';
    }
    final count = turn.steps.length;
    return count == 1 ? 'Answered in 1 step' : 'Worked through $count steps';
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotion(context);
    final canToggle = !turn.running && turn.steps.isNotEmpty;
    final showSteps = turn.running || turn.expanded;
    final run = turn.run;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: canToggle,
            label: canToggle
                ? (showSteps ? 'Hide the agent steps' : 'Show the agent steps')
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: canToggle ? onToggle : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const AgentAvatar(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'StayNest Agent',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: AppText.body,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _status,
                              style: const TextStyle(
                                fontSize: AppText.small,
                                color: AppColors.textSecondary,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canToggle)
                      AnimatedRotation(
                        turns: showSteps ? 0.5 : 0,
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        child: const AppIcon(
                          AppIcons.dropdown,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration:
                reduce ? Duration.zero : const Duration(milliseconds: 260),
            curve: kSettle,
            alignment: Alignment.topCenter,
            child: showSteps && turn.steps.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: AgentTimeline(
                      steps: turn.steps,
                      stopped: turn.stopped,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (run != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppColors.border),
            ),
            AgentResultView(
              run: run,
              isLatest: isLatest,
              onFollowUp: onFollowUp,
              onOpen: onOpen,
              onCompare: onCompare,
            ),
          ],
          if (turn.stopped)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'You stopped this search. Ask again whenever you are ready.',
                style: TextStyle(
                  fontSize: AppText.small,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What you see before the first question.
class _Welcome extends StatelessWidget {
  final ValueChanged<String> onPick;

  const _Welcome({required this.onPick});

  static const List<String> _prompts = [
    'Hostel with Wi-Fi and AC under 20000 in Islamabad',
    'Cheapest hostel with mess in Rawalpindi',
    'Best rated girls hostel in Islamabad',
    'Compare the closest hostels with AC',
  ];

  static const List<(IconData, String)> _how = [
    (AppIcons.chatBubbleOutlineRounded, 'Read'),
    (AppIcons.searchRounded, 'Search'),
    (AppIcons.bedOutlined, 'Check beds'),
    (AppIcons.starRounded, 'Rank'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Reveal(
          child: Column(
            children: [
              const AgentAvatar(size: 64),
              const SizedBox(height: 16),
              const Text(
                'What kind of hostel do you need?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppText.headline,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Describe it in your own words. I search the listings, check free beds, rank the options and explain every pick.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppText.body,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          index: 1,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 12,
            children: [
              for (final item in _how)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryLight,
                      ),
                      child: AppIcon(
                        item.$1,
                        size: AppIconSize.sm,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$2,
                      style: const TextStyle(
                        fontSize: AppText.small,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const Text(
          'Try asking',
          style: TextStyle(
            fontSize: AppText.body,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _prompts.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Reveal(
              index: i + 2,
              child: Pressable(
                onTap: () => onPick(_prompts[i]),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const AppIcon(
                        AppIcons.autoAwesomeRounded,
                        size: AppIconSize.sm,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _prompts[i],
                          style: const TextStyle(
                            fontSize: AppText.body,
                            height: 1.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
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
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onStop;

  const _Composer({
    required this.controller,
    required this.busy,
    required this.onSend,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Describe the hostel you need',
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: busy ? 'Stop the agent' : 'Send',
                onPressed: busy ? onStop : onSend,
                icon: AppIcon(
                  busy ? AppIcons.closeRounded : AppIcons.sendRounded,
                  color: Colors.white,
                ),
                style: IconButton.styleFrom(
                  backgroundColor:
                      busy ? AppColors.textSecondary : AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
