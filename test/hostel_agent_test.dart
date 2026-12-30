import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/agent/agent_models.dart';
import 'package:staynest/agent/hostel_agent.dart';
import 'package:staynest/models/dummy_hostels.dart';
import 'package:staynest/models/hostel.dart';

/// The agent runs on plain data, so every behaviour here is tested without a
/// screen: what it understands, which tools it calls, and how it recovers.
void main() {
  const agent = LocalHostelAgent(stepDelay: Duration.zero);
  final catalog = DummyHostels.all;

  Future<List<AgentEvent>> events(String prompt, {AgentRun? previous}) {
    return agent.run(prompt, catalog: catalog, previous: previous).toList();
  }

  Future<AgentRun> ask(String prompt, {AgentRun? previous}) async {
    final all = await events(prompt, previous: previous);
    expect(all.last.type, AgentEventType.finished);
    return all.last.run!;
  }

  List<String> names(AgentRun run) =>
      [for (final match in run.matches) match.hostel.name];

  group('AgentParser', () {
    test('reads budget, area and facilities from one sentence', () {
      final request = AgentParser.parse(
        'Hostel with Wi-Fi and AC under 20000 in Islamabad',
        catalog,
      );
      expect(request.maxBudget, 20000);
      expect(request.area, 'Islamabad');
      expect(request.facilities, {'Wi-Fi', 'Air Conditioning'});
      expect(request.roomType, isNull);
      expect(request.priority, AgentPriority.balanced);
    });

    test('understands 25k and comma numbers as a budget', () {
      expect(AgentParser.parse('single room under 25k', catalog).maxBudget,
          25000);
      expect(AgentParser.parse('below 18,500 please', catalog).maxBudget,
          18500);
    });

    test('matches a sector typed with or without a dash', () {
      expect(AgentParser.parse('hostel near h 13', catalog).area, 'H-13');
      expect(AgentParser.parse('hostel near H13', catalog).area, 'H-13');
    });

    test('reads priority words', () {
      expect(AgentParser.parse('cheapest hostel with mess', catalog).priority,
          AgentPriority.price);
      expect(AgentParser.parse('closest hostel with AC', catalog).priority,
          AgentPriority.distance);
      expect(
          AgentParser.parse('best rated hostel in Islamabad', catalog)
              .priority,
          AgentPriority.rating);
    });

    test('girls and boys set the hostel type', () {
      expect(AgentParser.parse('girls hostel in G-10', catalog).girlsOnly,
          isTrue);
      expect(AgentParser.parse('boys hostel in Islamabad', catalog).girlsOnly,
          isFalse);
    });

    test('a short follow-up builds on the last request', () {
      final first = AgentParser.parse(
        'Single room with Wi-Fi under 30000 in Islamabad',
        catalog,
      );
      final next = AgentParser.parse('add AC', catalog, previous: first);
      expect(next.maxBudget, 30000);
      expect(next.area, 'Islamabad');
      expect(next.roomType, 'Single');
      expect(next.facilities, {'Wi-Fi', 'Air Conditioning'});
    });

    test('a new detailed request starts clean', () {
      final first = AgentParser.parse(
        'Single room with Wi-Fi under 30000 in Islamabad',
        catalog,
      );
      final next = AgentParser.parse(
        'Shared room with mess under 12000 in Rawalpindi',
        catalog,
        previous: first,
      );
      expect(next.roomType, 'Shared');
      expect(next.area, 'Rawalpindi');
      expect(next.maxBudget, 12000);
      expect(next.facilities, {'Mess'});
    });

    test('"any area" clears the area but keeps the rest', () {
      final first = AgentParser.parse('Wi-Fi under 20000 in Islamabad', catalog);
      final next = AgentParser.parse('any area', catalog, previous: first);
      expect(next.area, isNull);
      expect(next.maxBudget, 20000);
      expect(next.facilities, {'Wi-Fi'});
    });

    test('"start over" forgets the earlier request', () {
      final first = AgentParser.parse('Wi-Fi under 20000 in Islamabad', catalog);
      final next = AgentParser.parse('start over', catalog, previous: first);
      expect(next.hasConstraints, isFalse);
      expect(next.priority, AgentPriority.balanced);
    });

    test('asksForCheaper ignores requests that give a number', () {
      expect(AgentParser.asksForCheaper('Cheaper options'), isTrue);
      expect(AgentParser.asksForCheaper('cheaper than 15000'), isFalse);
      expect(AgentParser.asksForCheaper('closest first'), isFalse);
    });
  });

  group('HostelTools', () {
    test('search keeps only hostels that meet every requirement', () {
      final found = HostelTools.search(
        catalog,
        const AgentRequest(
          maxBudget: 20000,
          area: 'Islamabad',
          facilities: {'Wi-Fi', 'Air Conditioning'},
        ),
      );
      expect(found.map((h) => h.name).toSet(),
          {'University Living Hostel', 'Green Valley Girls Hostel'});
    });

    test('search never offers a hostel that has no free bed', () {
      const full = Hostel(
        name: 'Full House Hostel',
        area: 'H-13, Islamabad',
        monthlyRent: 9000,
        distanceKm: 0.5,
        rating: 4.9,
        roomTypes: {'Single'},
        facilities: {'Wi-Fi'},
        availableBeds: 0,
        roomPrices: {'Single': 9000},
        roomAvailability: {'Single': 0},
      );
      final found = HostelTools.search(
        [...catalog, full],
        const AgentRequest(maxBudget: 20000, area: 'Islamabad'),
      );
      expect(found.map((h) => h.name), isNot(contains('Full House Hostel')));
      expect(found, isNotEmpty);
    });

    test('search uses the price of the room type asked for', () {
      final cheapSingle = HostelTools.search(
        catalog,
        const AgentRequest(roomType: 'Single', maxBudget: 20000),
      );
      expect(cheapSingle, isEmpty);
      final single = HostelTools.search(
        catalog,
        const AgentRequest(roomType: 'Single', maxBudget: 24000),
      );
      expect(single.map((h) => h.name), ['University Living Hostel']);
    });

    test('girls only returns only girls hostels', () {
      final found = HostelTools.search(
        catalog,
        const AgentRequest(girlsOnly: true),
      );
      expect(found.map((h) => h.name), ['Green Valley Girls Hostel']);
    });

    test('rank orders best first and scores stay between 0 and 100', () {
      final ranked = HostelTools.rank(
        catalog,
        const AgentRequest(priority: AgentPriority.price),
      );
      expect(ranked.first.hostel.name, 'Scholars Inn');
      for (final match in ranked) {
        expect(match.score, inInclusiveRange(0, 100));
      }
      final scores = [for (final match in ranked) match.score];
      expect(scores, [...scores]..sort((a, b) => b.compareTo(a)));
    });

    test('every match explains itself', () {
      final ranked = HostelTools.rank(catalog, AgentRequest.empty);
      for (final match in ranked) {
        expect(match.reasons, isNotEmpty);
        expect(match.reasons.length, lessThanOrEqualTo(4));
      }
    });

    test('relax loosens one requirement at a time, budget first', () {
      const request = AgentRequest(
        maxBudget: 20000,
        roomType: 'Single',
        facilities: {'Wi-Fi', 'Study room'},
        area: 'Islamabad',
      );
      final first = HostelTools.relax(request)!;
      expect(first.$1.maxBudget, 24000);
      expect(first.$2, contains('PKR 20,000'));

      final noBudget = request.copyWith(clearBudget: true);
      final second = HostelTools.relax(noBudget)!;
      expect(second.$1.facilities, {'Wi-Fi'});

      final noFacilities = noBudget.copyWith(facilities: const {});
      final third = HostelTools.relax(noFacilities)!;
      expect(third.$1.roomType, isNull);

      final area = third.$1;
      final fourth = HostelTools.relax(area)!;
      expect(fourth.$1.area, isNull);
      expect(HostelTools.relax(fourth.$1), isNull);
    });
  });

  group('LocalHostelAgent', () {
    test('calls its tools in order and reports every step', () async {
      final all = await events('Hostel with Wi-Fi and AC under 20000 in Islamabad');
      final tools = [
        for (final event in all)
          if (event.type == AgentEventType.stepFinished) event.step!.tool,
      ];
      expect(tools, [
        'understand_request',
        'search_hostels',
        'check_availability',
        'rank_hostels',
      ]);
      // Each step is announced before it finishes.
      final started = all.where((e) => e.type == AgentEventType.stepStarted);
      expect(started.length, tools.length);
      final run = all.last.run!;
      expect(run.steps.length, tools.length);
      expect(run.steps.every((s) => s.status == AgentStepStatus.done), isTrue);
    });

    test('finds the hostels that fit and ranks them', () async {
      final run = await ask('Hostel with Wi-Fi and AC under 20000 in Islamabad');
      expect(names(run).toSet(),
          {'University Living Hostel', 'Green Valley Girls Hostel'});
      expect(run.matches.first.score,
          greaterThanOrEqualTo(run.matches.last.score));
      expect(run.relaxed, isEmpty);
      expect(run.followUps, contains('Compare top 2'));
    });

    test('cheapest in Rawalpindi puts the lowest rent first', () async {
      final run = await ask('Cheapest hostel with mess in Rawalpindi');
      expect(run.matches.first.hostel.name, 'Scholars Inn');
      expect(run.request.priority, AgentPriority.price);
      expect(run.followUps, isNot(contains('Cheaper options')));
    });

    test('a girls only hostel is labelled when the student did not ask', () async {
      final run = await ask('Hostel with Wi-Fi and AC under 20000 in Islamabad');
      final girls =
          run.matches.firstWhere((m) => m.hostel.name.contains('Girls'));
      expect(girls.tradeoff, 'Girls only hostel');
      final asked = await ask('Best rated girls hostel in Islamabad');
      expect(asked.matches.single.tradeoff, isNot('Girls only hostel'));
    });

    test('girls hostel request finds the only girls hostel', () async {
      final run = await ask('Best rated girls hostel in Islamabad');
      expect(names(run), ['Green Valley Girls Hostel']);
      expect(run.summary, contains('only hostel'));
    });

    test('asks a question when the request is too vague', () async {
      final run = await ask('hello');
      expect(run.matches, isEmpty);
      expect(run.question, isNotNull);
      expect(run.steps.length, 1);
      expect(run.summary, startsWith('Hi!'));
      expect(run.followUps, isNotEmpty);
    });

    test('loosens the budget when nothing matches, and says so', () async {
      final run = await ask('Single room under 20000 in Islamabad');
      final tools = [for (final step in run.steps) step.tool];
      expect(tools, contains('relax_constraints'));
      expect(tools.where((t) => t == 'search_hostels').length, 2);
      expect(run.relaxed, hasLength(1));
      expect(run.relaxed.first, contains('PKR 24,000'));
      expect(names(run), ['University Living Hostel']);
      expect(run.summary, contains('adjusted'));
    });

    test('stops loosening after three tries and offers a way forward',
        () async {
      final run = await ask('Single room under 10000 in Islamabad');
      expect(run.matches, isEmpty);
      expect(run.relaxed, hasLength(3));
      expect(run.followUps, contains('Raise budget to PKR 30000'));
      expect(run.summary, contains('could not find'));
    });

    test('"Raise budget to PKR 30000" recovers from an empty result', () async {
      final empty = await ask('Single room under 10000 in Islamabad');
      final run = await ask('Raise budget to PKR 30000', previous: empty);
      expect(run.request.maxBudget, 30000);
      expect(run.request.roomType, 'Single');
      expect(names(run).toSet(),
          {'University Living Hostel', 'Green Valley Girls Hostel'});
    });
  });

  group('follow-ups', () {
    test('"Cheaper options" only returns hostels cheaper than the top pick',
        () async {
      final first = await ask('Best rated hostel with Wi-Fi');
      final topRent = first.matches.first.rent;
      final run = await ask('Cheaper options', previous: first);
      expect(run.matches, isNotEmpty);
      expect(run.matches.every((m) => m.rent < topRent), isTrue);
      expect(run.request.priority, AgentPriority.price);
      expect(run.relaxed, isEmpty);
    });

    test('"Cheaper options" never raises the budget when nothing is cheaper',
        () async {
      final first = await ask('Cheapest hostel with mess in Rawalpindi');
      final run = await ask('Cheaper options', previous: first);
      expect(run.matches, isEmpty);
      expect(run.relaxed, isEmpty);
      expect(run.summary, contains('costs less than Scholars Inn'));
      // The conversation keeps the earlier request, not a squeezed budget.
      expect(run.request.maxBudget, first.request.maxBudget);
    });

    test('"Closest first" keeps the filters and changes the order', () async {
      final first = await ask('Hostel with Wi-Fi under 20000');
      final run = await ask('Closest first', previous: first);
      expect(run.request.maxBudget, 20000);
      expect(run.request.facilities, {'Wi-Fi'});
      expect(run.request.priority, AgentPriority.distance);
      expect(run.matches.first.hostel.name, 'University Living Hostel');
    });

    test('"Compare top 2" adds a compare step and a comparison sentence',
        () async {
      final first = await ask('Hostel with Wi-Fi and AC under 20000 in Islamabad');
      final run = await ask('Compare top 2', previous: first);
      final tools = [for (final step in run.steps) step.tool];
      expect(tools.last, 'compare_hostels');
      expect(run.request.compare, isTrue);
      expect(run.summary, contains('cheaper'));
      expect(run.followUps, isNot(contains('Compare top 2')));
    });

    test('"Any area" widens an Islamabad search to every city', () async {
      final first = await ask('Hostel with Mess in Rawalpindi under 11000');
      expect(names(first), ['Scholars Inn']);
      final run = await ask('Any area', previous: first);
      expect(run.request.area, isNull);
      expect(run.request.maxBudget, 11000);
      expect(names(run), ['Scholars Inn']);
    });

    test('"Start over" returns to a clarifying question', () async {
      final first = await ask('Hostel with Wi-Fi under 20000');
      final run = await ask('Start over', previous: first);
      expect(run.matches, isEmpty);
      expect(run.question, isNotNull);
      expect(run.request.hasConstraints, isFalse);
    });
  });

  group('AgentRequest', () {
    test('tags and summary describe what was understood', () {
      const request = AgentRequest(
        maxBudget: 15000,
        area: 'Islamabad',
        facilities: {'Wi-Fi'},
        priority: AgentPriority.price,
      );
      expect(request.tags, [
        'Up to PKR 15,000',
        'Islamabad',
        'Wi-Fi',
        'Lowest rent first',
      ]);
      expect(request.summary,
          'Up to PKR 15,000 · Islamabad · Wi-Fi · Lowest rent first');
      expect(AgentRequest.empty.summary, 'no filters yet');
    });

    test('formatPkr groups thousands', () {
      expect(formatPkr(950), 'PKR 950');
      expect(formatPkr(18000), 'PKR 18,000');
      expect(formatPkr(1250000), 'PKR 1,250,000');
    });
  });
}
