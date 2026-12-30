import 'dart:math' as math;

import '../core/utils/text_intent.dart';
import '../models/hostel.dart';
import 'agent_models.dart';

/// Something that can find hostels for a student by working in steps.
///
/// [LocalHostelAgent] does it on the phone with the hostels it is given. A
/// backend version (an LLM agent that calls the same tools on a server) can
/// replace it without changing any screen, because the screens only read
/// [AgentEvent]s.
abstract class HostelAgent {
  Stream<AgentEvent> run(
    String prompt, {
    required List<Hostel> catalog,
    AgentRun? previous,
  });
}

/// The words the agent understands, kept in one place so they are easy to read
/// and to test.
class AgentParser {
  AgentParser._();

  static const Map<String, String> _facilityWords = {
    'Wi-Fi': r'wi-?fi|internet',
    'Air Conditioning': r'\bac\b|a/c|air con',
    'Laundry': r'laundry|washing',
    'Mess': r'\bmess\b|\bfood\b|\bmeals?\b|khana',
    'Study room': r'study',
    'CCTV security': r'cctv|security|camera',
    'Hot water': r'hot water|geyser',
    'Generator backup': r'generator|backup|\bups\b|load.?shedding',
  };

  /// Facilities from most to least important. When nothing fits, the agent
  /// drops the least important one first.
  static const List<String> facilityImportance = [
    'Wi-Fi',
    'Mess',
    'Air Conditioning',
    'Hot water',
    'Generator backup',
    'Laundry',
    'CCTV security',
    'Study room',
  ];

  static const List<String> roomTypes = [
    'Single',
    'Double',
    'Triple',
    'Shared',
    'Family',
  ];

  static final RegExp _comparing =
      RegExp(r'\b(compare|comparison|versus|vs)\b');
  static final RegExp _reset =
      RegExp(r'\b(start over|new search|reset|from scratch)\b');
  static final RegExp _refining = RegExp(
    r'\b(also|too|add|instead|but|only|more|cheaper|closer|nearer|again|same|raise|lower)\b',
  );

  /// Lower-cases and joins "h 13" or "h-13" into "h13" so sector names match
  /// however the student types them.
  static String normalize(String text) => text
      .toLowerCase()
      .replaceAllMapped(
        RegExp(r'([a-z])[- ](\d)'),
        (m) => '${m[1]}${m[2]}',
      )
      .trim();

  static int? _budget(String lower) {
    final plain = RegExp(r'(\d{1,3}(?:,\d{3})+|\d{4,6})').firstMatch(lower);
    if (plain != null) {
      return int.tryParse(plain.group(1)!.replaceAll(',', ''));
    }
    final thousands = RegExp(r'\b(\d{1,3})\s?k\b').firstMatch(lower);
    if (thousands != null) {
      final value = int.tryParse(thousands.group(1)!);
      if (value != null) return value * 1000;
    }
    return null;
  }

  /// True for "cheaper" without a number: the student wants something that
  /// costs less than the last top pick, not a bigger budget.
  static bool asksForCheaper(String prompt) {
    final lower = prompt.toLowerCase();
    return RegExp(r'\bcheaper\b').hasMatch(lower) && _budget(lower) == null;
  }

  /// The place names that appear in the listings, e.g. "H-13" and
  /// "Islamabad", used to recognise an area in the student's words.
  static List<String> areaTerms(List<Hostel> catalog) {
    final terms = <String>{};
    for (final hostel in catalog) {
      for (final part in hostel.area.split(',')) {
        final cleaned = part.trim();
        if (cleaned.length >= 3) terms.add(cleaned);
      }
    }
    return terms.toList();
  }

  static String? _area(String lower, List<Hostel> catalog) {
    final text = normalize(lower);
    String? best;
    for (final term in areaTerms(catalog)) {
      final key = normalize(term);
      final found = RegExp(
        '(^|[^a-z0-9])${RegExp.escape(key)}(\$|[^a-z0-9])',
      ).hasMatch(text);
      if (found && (best == null || term.length > best.length)) best = term;
    }
    return best;
  }

  /// Reads [prompt] and merges it with what was asked earlier in the same
  /// conversation. [previousTop] is the hostel the agent recommended last
  /// time, so "cheaper" can mean "cheaper than that one".
  static AgentRequest parse(
    String prompt,
    List<Hostel> catalog, {
    AgentRequest? previous,
    AgentMatch? previousTop,
  }) {
    final lower = prompt.toLowerCase();
    final wantsReset = _reset.hasMatch(lower);

    final budget = _budget(lower);
    final area = _area(lower, catalog);
    String? room;
    for (final type in roomTypes) {
      if (RegExp('\\b${type.toLowerCase()}\\b').hasMatch(lower)) {
        room = type;
        break;
      }
    }
    final facilities = <String>{
      for (final entry in _facilityWords.entries)
        if (RegExp(entry.value).hasMatch(lower)) entry.key,
    };
    final compare = _comparing.hasMatch(lower);
    final cheaper = RegExp(r'\bcheaper\b').hasMatch(lower);
    final cheap =
        RegExp(r'\b(cheapest|cheap|sasta|sasti|affordable|lowest)\b')
            .hasMatch(lower);
    final close = RegExp(
      r'\b(near|nearest|closest|close|qareeb|walking distance)\b',
    ).hasMatch(lower);
    final best = !compare &&
        RegExp(r'\b(best|top[- ]rated|highest rated|rated|behtareen)\b')
            .hasMatch(lower);
    final girls =
        RegExp(r'\b(girls?|ladies|female|women)\b').hasMatch(lower);
    final boys = RegExp(r'\b(boys?|male|men)\b').hasMatch(lower);
    final anyArea = RegExp(r'\b(any area|anywhere|any city)\b').hasMatch(lower);
    final anyRoom = RegExp(r'\bany room\b').hasMatch(lower);

    final groups = [
      budget != null,
      area != null,
      room != null,
      facilities.isNotEmpty,
      girls || boys,
    ].where((changed) => changed).length;

    // A short follow-up ("cheaper", "add Wi-Fi") builds on the last search. A
    // fresh, detailed request starts clean so old filters do not leak in.
    final refinement = previous != null &&
        !wantsReset &&
        (groups <= 1 || _refining.hasMatch(lower) || compare);
    final base =
        refinement ? (previous ?? AgentRequest.empty) : AgentRequest.empty;

    var maxBudget = budget ?? base.maxBudget;
    if (budget == null && cheaper && previousTop != null) {
      maxBudget = previousTop.rent - 1;
    }

    var priority = base.priority;
    if (cheap || cheaper) priority = AgentPriority.price;
    if (close) priority = AgentPriority.distance;
    if (best) priority = AgentPriority.rating;
    if (wantsReset && !cheap && !close && !best) {
      priority = AgentPriority.balanced;
    }

    return AgentRequest(
      maxBudget: maxBudget,
      area: anyArea ? null : (area ?? base.area),
      roomType: anyRoom ? null : (room ?? base.roomType),
      facilities: {...base.facilities, ...facilities},
      priority: priority,
      girlsOnly: girls
          ? true
          : boys
              ? false
              : base.girlsOnly,
      compare: compare,
    );
  }
}

/// The tools the agent calls. Each one takes plain data and returns plain
/// data, so each can be tested on its own.
class HostelTools {
  HostelTools._();

  static bool isGirlsHostel(Hostel hostel) =>
      '${hostel.name} ${hostel.description ?? ''}'
          .toLowerCase()
          .contains('girls');

  static bool hasFacility(Hostel hostel, String facility) => hostel.facilities
      .any((item) => item.toLowerCase() == facility.toLowerCase());

  static int rentFor(Hostel hostel, String? roomType) =>
      roomType == null ? hostel.monthlyRent : hostel.rentFor(roomType);

  /// Hard filters: a hostel is kept only if it meets every requirement and
  /// still has a free bed.
  static List<Hostel> search(List<Hostel> catalog, AgentRequest request) {
    return catalog.where((hostel) {
      final area = request.area;
      if (area != null &&
          !AgentParser.normalize(hostel.area)
              .contains(AgentParser.normalize(area))) {
        return false;
      }
      final room = request.roomType;
      if (room != null &&
          !hostel.roomTypes.any((t) => t.toLowerCase() == room.toLowerCase())) {
        return false;
      }
      final budget = request.maxBudget;
      if (budget != null && rentFor(hostel, room) > budget) return false;
      // A hostel with no free bed cannot be booked, so it is never offered.
      final beds = bedsFree(hostel, room);
      if (beds != null && beds <= 0) return false;
      for (final facility in request.facilities) {
        if (!hasFacility(hostel, facility)) return false;
      }
      final girls = isGirlsHostel(hostel);
      if (request.girlsOnly == true && !girls) return false;
      if (request.girlsOnly == false && girls) return false;
      return true;
    }).toList();
  }

  /// Beds free for [roomType] (or in total). Null when the listing does not say.
  static int? bedsFree(Hostel hostel, String? roomType) {
    if (roomType != null && hostel.roomAvailability != null) {
      return hostel.roomAvailability![roomType] ?? hostel.availableBeds;
    }
    return hostel.availableBeds;
  }

  static double _spread(double value, double low, double high,
      {required bool lowerIsBetter}) {
    if (high - low < 0.0001) return 1;
    final t = (value - low) / (high - low);
    return lowerIsBetter ? 1 - t : t;
  }

  /// Scores the hostels that passed the filters and orders them best first.
  static List<AgentMatch> rank(List<Hostel> found, AgentRequest request) {
    if (found.isEmpty) return const [];
    final room = request.roomType;
    final rents = [for (final h in found) rentFor(h, room).toDouble()];
    final minRent = rents.reduce(math.min);
    final maxRent = rents.reduce(math.max);
    final distances = [
      for (final h in found)
        if (h.distanceKm > 0) h.distanceKm,
    ];
    final minDist = distances.isEmpty ? 0.0 : distances.reduce(math.min);
    final maxDist = distances.isEmpty ? 0.0 : distances.reduce(math.max);

    final (wPrice, wRating, wDistance) = switch (request.priority) {
      AgentPriority.price => (0.55, 0.15, 0.10),
      AgentPriority.rating => (0.15, 0.55, 0.10),
      AgentPriority.distance => (0.15, 0.15, 0.55),
      AgentPriority.balanced => (0.30, 0.30, 0.20),
    };

    final matches = <AgentMatch>[];
    for (final hostel in found) {
      final rent = rentFor(hostel, room);
      final price = _spread(rent.toDouble(), minRent, maxRent,
          lowerIsBetter: true);
      final rating = math.max(0.0, math.min(1.0, hostel.rating / 5));
      final distance = hostel.distanceKm > 0
          ? _spread(hostel.distanceKm, minDist, maxDist, lowerIsBetter: true)
          : 0.5;
      final extras = math.min(hostel.facilities.length, 8) / 8;
      final beds = bedsFree(hostel, room);
      final available = beds == null || beds > 0 ? 1.0 : 0.0;

      final weighted = price * wPrice +
          rating * wRating +
          distance * wDistance +
          extras * 0.10 +
          available * 0.10;
      final score = math.max(0, math.min(100, (40 + 60 * weighted).round()));

      matches.add(
        AgentMatch(
          hostel: hostel,
          score: score,
          rent: rent,
          reasons: _reasons(hostel, request, rent, beds),
          tradeoff: _tradeoff(hostel, request, rent, beds, minRent.round()),
        ),
      );
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  static String _join(List<String> items) {
    if (items.length <= 1) return items.join();
    return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
  }

  static List<String> _reasons(
    Hostel hostel,
    AgentRequest request,
    int rent,
    int? beds,
  ) {
    final reasons = <String>[];
    final budget = request.maxBudget;
    if (budget != null && budget >= rent) {
      final saved = budget - rent;
      reasons.add(saved > 0
          ? '${formatPkr(rent)} a month, ${formatPkr(saved)} under your budget'
          : '${formatPkr(rent)} a month, exactly your budget');
    } else {
      reasons.add('${formatPkr(rent)} a month');
    }
    if (request.facilities.isNotEmpty) {
      reasons.add('Has ${_join(request.facilities.toList())}');
    } else if (hostel.facilities.isNotEmpty) {
      reasons.add('Includes ${_join(hostel.facilities.take(3).toList())}');
    }
    if (request.area != null) reasons.add('In ${hostel.area}');
    if (hostel.distanceKm > 0) {
      reasons.add('${hostel.distanceKm.toStringAsFixed(1)} km away');
    }
    if (hostel.rating >= 4.5) {
      reasons.add('Rated ${hostel.rating.toStringAsFixed(1)} by students');
    }
    if (beds != null && beds > 0) {
      reasons.add('$beds bed${beds == 1 ? '' : 's'} free');
    }
    return reasons.take(4).toList();
  }

  static String? _tradeoff(
    Hostel hostel,
    AgentRequest request,
    int rent,
    int? beds,
    int cheapest,
  ) {
    // The agent does not know who is asking, so it says when a hostel is
    // for girls only and the student did not ask for one.
    if (isGirlsHostel(hostel) && request.girlsOnly != true) {
      return 'Girls only hostel';
    }
    if (beds != null && beds <= 0) return 'No bed is free right now';
    if (beds != null && beds <= 2) {
      return 'Only $beds bed${beds == 1 ? '' : 's'} left';
    }
    if (hostel.distanceKm >= 2.5) {
      return 'Farther away: ${hostel.distanceKm.toStringAsFixed(1)} km';
    }
    if (rent - cheapest >= 3000) {
      return 'Costs ${formatPkr(rent - cheapest)} more than the cheapest match';
    }
    return null;
  }

  /// One sentence on how the first two picks differ.
  static String compare(AgentMatch a, AgentMatch b) {
    final parts = <String>[];
    final diff = (a.rent - b.rent).abs();
    if (diff > 0) {
      final cheaper = a.rent < b.rent ? a : b;
      parts.add('${cheaper.hostel.name} is ${formatPkr(diff)} cheaper');
    }
    if (a.hostel.distanceKm > 0 && b.hostel.distanceKm > 0) {
      final gap = (a.hostel.distanceKm - b.hostel.distanceKm).abs();
      if (gap >= 0.1) {
        final closer =
            a.hostel.distanceKm < b.hostel.distanceKm ? a : b;
        parts.add(
          '${closer.hostel.name} is ${gap.toStringAsFixed(1)} km closer',
        );
      }
    }
    final ratingGap = (a.hostel.rating - b.hostel.rating).abs();
    if (ratingGap >= 0.1) {
      final better = a.hostel.rating > b.hostel.rating ? a : b;
      parts.add('${better.hostel.name} is rated higher');
    }
    return parts.isEmpty
        ? 'They are close on price, distance and rating.'
        : '${parts.join('; ')}.';
  }

  /// Loosens one requirement so a search that found nothing can be tried
  /// again. Returns the new request and a plain-language note, or null when
  /// there is nothing left to loosen.
  static (AgentRequest, String)? relax(AgentRequest request) {
    final budget = request.maxBudget;
    if (budget != null) {
      // 20% more, rounded up to the next PKR 500 (integer maths, no rounding drift).
      final raised = ((budget * 6 + 2499) ~/ 2500) * 500;
      return (
        request.copyWith(maxBudget: raised),
        'Raised your budget from ${formatPkr(budget)} to ${formatPkr(raised)}',
      );
    }
    if (request.facilities.isNotEmpty) {
      String? drop;
      var worst = -1;
      for (final facility in request.facilities) {
        final rank = AgentParser.facilityImportance.indexOf(facility);
        if (rank > worst) {
          worst = rank;
          drop = facility;
        }
      }
      if (drop != null) {
        return (
          request.copyWith(
            facilities: {...request.facilities}..remove(drop),
          ),
          'Dropped "$drop" from the must-haves',
        );
      }
    }
    if (request.roomType != null) {
      return (
        request.copyWith(clearRoomType: true),
        'Allowed any room type instead of ${request.roomType}',
      );
    }
    if (request.area != null) {
      return (
        request.copyWith(clearArea: true),
        'Widened the search beyond ${request.area}',
      );
    }
    return null;
  }
}

/// Finds hostels the way an agent does: it reads the request, calls tools one
/// after another, looks at what each tool returned and changes its plan when
/// the result is not good enough (for example, nothing matched).
///
/// It runs on the hostels it is given, so it works offline and with the demo
/// hostels. [stepDelay] is the pause between steps that lets the screen show
/// the work as it happens; tests set it to zero.
class LocalHostelAgent implements HostelAgent {
  final Duration stepDelay;

  const LocalHostelAgent({this.stepDelay = const Duration(milliseconds: 750)});

  Future<void> _pause() => stepDelay == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(stepDelay);

  static const List<String> _clarifyChips = [
    'Single room with Wi-Fi under 25000',
    'Cheapest hostel with mess in Rawalpindi',
    'Best rated girls hostel in Islamabad',
  ];

  @override
  Stream<AgentEvent> run(
    String prompt, {
    required List<Hostel> catalog,
    AgentRun? previous,
  }) async* {
    final steps = <AgentStep>[];
    var nextId = 0;

    // Step 1: understand the request.
    var step = AgentStep(
      id: nextId++,
      tool: 'understand_request',
      title: 'Reading your request',
      input: prompt.length > 70 ? '${prompt.substring(0, 70)}…' : prompt,
    );
    yield AgentEvent.started(step);
    await _pause();
    final previousTop = previous == null || previous.matches.isEmpty
        ? null
        : previous.matches.first;
    var request = AgentParser.parse(
      prompt,
      catalog,
      previous: previous?.request,
      previousTop: previousTop,
    );
    final lower = prompt.toLowerCase();
    final cheaperThanTop =
        previousTop != null && AgentParser.asksForCheaper(prompt);
    final needsMore = !request.hasConstraints &&
        request.priority == AgentPriority.balanced &&
        !request.compare;
    step = step.finished(
      needsMore
          ? 'I do not have enough to search yet.'
          : 'This is what I will look for.',
      tags: request.tags,
    );
    steps.add(step);
    yield AgentEvent.stepDone(step);

    if (needsMore) {
      final greeting = TextIntent.isGreeting(lower);
      yield AgentEvent.finished(
        AgentRun(
          prompt: prompt,
          request: request,
          steps: steps,
          matches: const [],
          summary: greeting
              ? 'Hi! I find hostels by checking the listings against what you need.'
              : 'I need a little more to search well.',
          question:
              'What is your monthly budget, and which area or room type do you prefer?',
          followUps: _clarifyChips,
        ),
      );
      return;
    }

    // Step 2: search, and loosen the request when nothing matches.
    final relaxed = <String>[];
    var found = <Hostel>[];
    var attempt = 0;
    while (true) {
      step = AgentStep(
        id: nextId++,
        tool: 'search_hostels',
        title: attempt == 0 ? 'Searching the listings' : 'Searching again',
        input: request.summary,
      );
      yield AgentEvent.started(step);
      await _pause();
      found = HostelTools.search(catalog, request);
      step = step.finished(
        found.isEmpty
            ? 'None of the ${catalog.length} hostels match.'
            : '${found.length} of ${catalog.length} hostels match.',
      );
      steps.add(step);
      yield AgentEvent.stepDone(step);

      if (found.isNotEmpty || attempt >= 3) break;
      // "Cheaper" must never be answered by raising the budget.
      if (cheaperThanTop) break;
      final relaxedStep = HostelTools.relax(request);
      if (relaxedStep == null) break;

      step = AgentStep(
        id: nextId++,
        tool: 'relax_constraints',
        title: 'Nothing fits everything',
        input: 'Loosen one requirement',
      );
      yield AgentEvent.started(step);
      await _pause();
      request = relaxedStep.$1;
      relaxed.add(relaxedStep.$2);
      step = step.finished(relaxedStep.$2, tags: request.tags);
      steps.add(step);
      yield AgentEvent.stepDone(step);
      attempt++;
    }

    var matches = <AgentMatch>[];
    if (found.isNotEmpty) {
      // Step 3: check the beds.
      step = AgentStep(
        id: nextId++,
        tool: 'check_availability',
        title: 'Checking free beds',
        input: request.roomType == null
            ? 'Any room type'
            : '${request.roomType} rooms',
      );
      yield AgentEvent.started(step);
      await _pause();
      final withBeds = found.where((h) {
        final beds = HostelTools.bedsFree(h, request.roomType);
        return beds == null || beds > 0;
      }).length;
      step = step.finished(
        withBeds == found.length
            ? 'All ${found.length} have beds free.'
            : '$withBeds of ${found.length} have beds free.',
      );
      steps.add(step);
      yield AgentEvent.stepDone(step);

      // Step 4: rank.
      step = AgentStep(
        id: nextId++,
        tool: 'rank_hostels',
        title: 'Ranking by fit',
        input: switch (request.priority) {
          AgentPriority.price => 'Lowest rent matters most',
          AgentPriority.rating => 'Student ratings matter most',
          AgentPriority.distance => 'Distance matters most',
          AgentPriority.balanced => 'Price, rating and distance together',
        },
      );
      yield AgentEvent.started(step);
      await _pause();
      matches = HostelTools.rank(found, request);
      step = step.finished(
        'Top pick: ${matches.first.hostel.name} (${matches.first.score}% fit).',
      );
      steps.add(step);
      yield AgentEvent.stepDone(step);

      // Step 5: compare the top two when asked.
      String? comparison;
      if (request.compare && matches.length >= 2) {
        step = AgentStep(
          id: nextId++,
          tool: 'compare_hostels',
          title: 'Comparing the top two',
          input: '${matches[0].hostel.name} and ${matches[1].hostel.name}',
        );
        yield AgentEvent.started(step);
        await _pause();
        comparison = HostelTools.compare(matches[0], matches[1]);
        step = step.finished(comparison);
        steps.add(step);
        yield AgentEvent.stepDone(step);
      }

      final top = matches.first;
      final lead = '${top.hostel.name} is my top pick: ${top.reasons.first}.';
      final more = matches.length > 1
          ? ' I found ${matches.length} hostels that fit.'
          : ' It is the only hostel that fits.';
      final note = relaxed.isEmpty
          ? ''
          : ' Nothing matched everything, so I adjusted: ${relaxed.join('; ')}.';
      yield AgentEvent.finished(
        AgentRun(
          prompt: prompt,
          request: request,
          steps: steps,
          matches: matches,
          summary: '${comparison ?? lead}$more$note',
          relaxed: relaxed,
          followUps: [
            if (request.priority != AgentPriority.price) 'Cheaper options',
            if (request.priority != AgentPriority.distance) 'Closest first',
            if (request.priority != AgentPriority.rating) 'Best rated',
            if (matches.length >= 2 && !request.compare) 'Compare top 2',
          ],
        ),
      );
      return;
    }

    if (cheaperThanTop) {
      yield AgentEvent.finished(
        AgentRun(
          prompt: prompt,
          request: previous?.request ?? request,
          steps: steps,
          matches: const [],
          summary:
              'No hostel that fits your other requirements costs less than ${previousTop!.hostel.name} (${formatPkr(previousTop.rent)} a month).',
          followUps: const ['Closest first', 'Best rated', 'Start over'],
        ),
      );
      return;
    }

    yield AgentEvent.finished(
      AgentRun(
        prompt: prompt,
        request: request,
        steps: steps,
        matches: const [],
        summary:
            'I could not find a hostel for that, even after loosening your filters. Try a higher budget or a different area.',
        relaxed: relaxed,
        followUps: const ['Raise budget to PKR 30000', 'Any area', 'Start over'],
      ),
    );
  }
}
