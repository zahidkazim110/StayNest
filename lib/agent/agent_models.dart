import '../models/hostel.dart';

/// What the student cares about most. The agent uses it to weigh the ranking.
enum AgentPriority { balanced, price, rating, distance }

/// Formats a rent such as 18000 as "PKR 18,000".
String formatPkr(int value) {
  final digits = value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
  return 'PKR $digits';
}

/// What the agent understood from the student's message (and the earlier
/// messages of the same conversation).
class AgentRequest {
  final int? maxBudget;
  final String? area;
  final String? roomType;
  final Set<String> facilities;
  final AgentPriority priority;

  /// true: girls hostels only, false: not a girls hostel, null: no preference.
  final bool? girlsOnly;

  /// The student asked to compare the best two hostels.
  final bool compare;

  const AgentRequest({
    this.maxBudget,
    this.area,
    this.roomType,
    this.facilities = const {},
    this.priority = AgentPriority.balanced,
    this.girlsOnly,
    this.compare = false,
  });

  static const AgentRequest empty = AgentRequest();

  bool get hasConstraints =>
      maxBudget != null ||
      area != null ||
      roomType != null ||
      facilities.isNotEmpty ||
      girlsOnly != null;

  AgentRequest copyWith({
    int? maxBudget,
    String? area,
    String? roomType,
    Set<String>? facilities,
    AgentPriority? priority,
    bool? girlsOnly,
    bool? compare,
    bool clearBudget = false,
    bool clearArea = false,
    bool clearRoomType = false,
  }) {
    return AgentRequest(
      maxBudget: clearBudget ? null : (maxBudget ?? this.maxBudget),
      area: clearArea ? null : (area ?? this.area),
      roomType: clearRoomType ? null : (roomType ?? this.roomType),
      facilities: facilities ?? this.facilities,
      priority: priority ?? this.priority,
      girlsOnly: girlsOnly ?? this.girlsOnly,
      compare: compare ?? this.compare,
    );
  }

  /// Short labels shown as chips: "Up to PKR 15,000", "Islamabad", "Wi-Fi".
  List<String> get tags => [
        if (maxBudget != null) 'Up to ${formatPkr(maxBudget!)}',
        if (area != null) area!,
        if (roomType != null) '$roomType room',
        ...facilities,
        if (girlsOnly == true) 'Girls hostel',
        if (girlsOnly == false) 'Not a girls hostel',
        if (priority == AgentPriority.price) 'Lowest rent first',
        if (priority == AgentPriority.rating) 'Best rated first',
        if (priority == AgentPriority.distance) 'Closest first',
      ];

  /// One line for the step log, e.g. "Up to PKR 15,000 · Islamabad · Wi-Fi".
  String get summary {
    final all = tags;
    return all.isEmpty ? 'no filters yet' : all.join(' · ');
  }
}

enum AgentStepStatus { running, done }

/// One tool call in the agent's work log.
class AgentStep {
  final int id;

  /// Name of the tool, such as `search_hostels`.
  final String tool;

  /// Plain-language title, such as "Searching hostels".
  final String title;

  /// What the tool was called with.
  final String? input;

  /// What the tool found (the observation the agent reads next).
  final String? result;

  /// Chips shown under the result (for example what was understood).
  final List<String> tags;
  final AgentStepStatus status;

  const AgentStep({
    required this.id,
    required this.tool,
    required this.title,
    this.input,
    this.result,
    this.tags = const [],
    this.status = AgentStepStatus.running,
  });

  AgentStep finished(String result, {List<String> tags = const []}) {
    return AgentStep(
      id: id,
      tool: tool,
      title: title,
      input: input,
      result: result,
      tags: tags,
      status: AgentStepStatus.done,
    );
  }
}

/// A hostel the agent recommends, with the reasons it gives for it.
class AgentMatch {
  final Hostel hostel;

  /// How well the hostel fits, 0 to 100.
  final int score;

  /// Monthly rent for the room type asked for (or the lowest rent).
  final int rent;
  final List<String> reasons;

  /// The one honest downside worth knowing about, when there is one.
  final String? tradeoff;

  const AgentMatch({
    required this.hostel,
    required this.score,
    required this.rent,
    required this.reasons,
    this.tradeoff,
  });
}

/// The finished answer of one agent turn.
class AgentRun {
  final String prompt;
  final AgentRequest request;
  final List<AgentStep> steps;
  final List<AgentMatch> matches;
  final String summary;

  /// What the agent loosened to find any match, in plain words.
  final List<String> relaxed;

  /// Set when the agent needs more information before it can search.
  final String? question;
  final List<String> followUps;

  const AgentRun({
    required this.prompt,
    required this.request,
    required this.steps,
    required this.matches,
    required this.summary,
    this.relaxed = const [],
    this.question,
    this.followUps = const [],
  });
}

enum AgentEventType { stepStarted, stepFinished, finished }

/// What the agent reports while it works, one event at a time.
class AgentEvent {
  final AgentEventType type;
  final AgentStep? step;
  final AgentRun? run;

  const AgentEvent.started(AgentStep this.step)
      : type = AgentEventType.stepStarted,
        run = null;

  const AgentEvent.stepDone(AgentStep this.step)
      : type = AgentEventType.stepFinished,
        run = null;

  const AgentEvent.finished(AgentRun this.run)
      : type = AgentEventType.finished,
        step = null;
}
