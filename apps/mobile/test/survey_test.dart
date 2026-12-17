import 'dart:convert';
import 'dart:io';

import 'package:carbonlite/app/failure_text.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/features/survey/survey_draft.dart';
import 'package:carbonlite/features/survey/survey_rules.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

// Synthetic answers only (CLAUDE.md, section 8).

void _phone(WidgetTester tester, {double textScale = 1}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

FakeAccount _account({api.Language language = api.Language.en}) =>
    FakeAccount()
      ..profile = api.ProfileResponse(
        ageBand: api.AgeBand.n18plus,
        city: null,
        countryCode: 'TR',
        language: language,
        revision: 1,
        timezone: 'Europe/Istanbul',
        updatedAt: DateTime.utc(2026, 12, 16),
      );

Future<void> _pump(
  WidgetTester tester, {
  required FakeOnboarding onboarding,
  FakeDraftStore? drafts,
  FakeAuth? auth,
  FakeAccount? account,
}) async {
  await tester.pumpWidget(
    testApp(
      await testOverrides(
        auth: auth ?? FakeAuth(session: FakeAuth.user),
        account: account ?? _account(),
        onboarding: onboarding,
        drafts: drafts,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) =>
    _reveal(tester, find.text(text), tap: true);

/// Scrolls the question until [target] is built and fully on screen. Lists
/// are built lazily, so at large text sizes the target may not exist yet.
Future<void> _reveal(
  WidgetTester tester,
  Finder target, {
  bool tap = false,
}) async {
  final list = find.descendant(
    of: find.byType(ListView),
    matching: find.byType(Scrollable),
  );
  if (list.evaluate().isNotEmpty && target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 200, scrollable: list.first);
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  if (!tap) return;
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text) async {
  await _reveal(tester, find.byType(TextField));
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _next(WidgetTester tester) => _tap(tester, 'Next');

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<FilledButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(FilledButton),
          ),
        )
        .onPressed !=
    null;

Map<String, Object?> _sent(FakeOnboarding onboarding) => {
  for (final answer in onboarding.submissions.single.answers)
    '${answer.questionKey}/${answer.item ?? ''}': {
      for (final entry in answer.toJson().entries)
        if (entry.value != null &&
            entry.key != 'question_key' &&
            entry.key != 'item' &&
            !(entry.key == 'unknown' && entry.value == false))
          entry.key: entry.value,
    },
};

void main() {
  group('askedSlots', () {
    final fixture = jsonDecode(
      File('../../backend/tests/onboarding/fixtures/asked_cases.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>;
    final survey = loadSurvey();
    for (final raw in fixture['cases'] as List) {
      final testCase = raw as Map<String, dynamic>;
      // The same cases run in backend/tests/onboarding/test_rules.py.
      test(testCase['name'], () {
        final answers = {
          for (final answer in testCase['answers'] as List)
            SurveyAnswer.fromJson(answer)!.$1: SurveyAnswer.fromJson(answer)!
                .$2,
        };
        expect([
          for (final slot in askedSlots(survey, answers))
            [slot.question.key, slot.item],
        ], testCase['asked']);
      });
    }
  });

  group('answers', () {
    final survey = loadSurvey();
    api.Question question(String key) => survey.sections
        .expand((section) => section.questions)
        .firstWhere((q) => q.key == key);

    test('zero, unknown and none of these stay distinct', () {
      expect(
        answerFits(question('flights.short'), const SurveyAnswer.number(0)),
        isTrue,
      );
      expect(
        answerFits(question('flights.short'), const SurveyAnswer.unknown()),
        isTrue,
      );
      expect(
        answerFits(question('transport.modes'), const SurveyAnswer.choices([])),
        isTrue,
      );
      expect(const SurveyAnswer.number(0), isNot(const SurveyAnswer.unknown()));
      final unknown = const SurveyAnswer.unknown().toApi((
        question: 'flights.long',
        item: null,
      ));
      expect(unknown.number, isNull);
      expect(unknown.unknown, isTrue);
      // The generated model defaults to an empty list, which would mean
      // "none of these"; the adapter must send null instead.
      expect(unknown.choices, isNull);
    });

    test('ranges, whole numbers and options are checked', () {
      final trips = question('transport.trips');
      expect(answerFits(trips, const SurveyAnswer.number(0)), isFalse);
      expect(answerFits(trips, const SurveyAnswer.number(71)), isFalse);
      expect(answerFits(trips, const SurveyAnswer.number(2.5)), isFalse);
      expect(answerFits(trips, const SurveyAnswer.number(70)), isTrue);
      expect(
        answerFits(
          question('transport.distance'),
          const SurveyAnswer.number(0.1),
        ),
        isTrue,
      );
      expect(answerFits(trips, const SurveyAnswer.choice('car')), isFalse);
      final fuel = question('car.fuel');
      expect(answerFits(fuel, const SurveyAnswer.choice('steam')), isFalse);
      final modes = question('transport.modes');
      expect(
        answerFits(modes, const SurveyAnswer.choices(['car', 'car'])),
        isFalse,
      );
    });

    test('typed numbers accept a decimal comma and refuse nonsense', () {
      expect(parseNumber('2,5'), 2.5);
      expect(parseNumber(' 12 '), 12);
      expect(parseNumber(''), isNull);
      expect(parseNumber('1,2,3'), isNull);
    });

    test('answers to questions that a change hid are dropped', () {
      final answers = {
        (question: 'transport.modes', item: null): const SurveyAnswer.choices(
          [],
        ),
        (question: 'car.fuel', item: null): const SurveyAnswer.choice('petrol'),
      };
      expect(askedAnswers(survey, answers).keys, [
        (question: 'transport.modes', item: null),
      ]);
    });

    test('the draft round-trips every kind of answer', () {
      const draft = SurveyDraft(
        userId: 'user-1',
        definitionId: 'survey-v1',
        answers: {
          (question: 'food.groups', item: null): SurveyAnswer.choices(['beef']),
          (question: 'food.frequency', item: 'beef'): SurveyAnswer.number(0.5),
          (question: 'food.portion', item: 'beef'): SurveyAnswer.choice(
            'small',
          ),
          (question: 'transport.modes', item: null): SurveyAnswer.choices([]),
          (question: 'flights.short', item: null): SurveyAnswer.unknown(),
        },
        position: (question: 'food.portion', item: 'beef'),
      );
      final copy = SurveyDraft.decode(draft.encode())!;
      expect(copy.userId, 'user-1');
      expect(copy.definitionId, 'survey-v1');
      expect(copy.answers, draft.answers);
      expect(copy.position, draft.position);
      expect(SurveyDraft.decode('{broken'), isNull);
      expect(SurveyDraft.decode('{"user_id": 1}'), isNull);
    });
  });

  group('survey page', () {
    testWidgets('a new user goes from setup straight into the survey', (
      tester,
    ) async {
      _phone(tester);
      await _pump(tester, onboarding: FakeOnboarding(submitted: false));
      expect(find.text('Your habits'), findsOneWidget);
      expect(find.text('Which of these do you usually eat?'), findsOneWidget);
      expect(find.text('Question 1 of 4'), findsOneWidget);
      expect(find.text('Food · part 1 of 2'), findsOneWidget);
      // Nothing chosen yet: the user cannot skip ahead.
      expect(_enabled(tester, 'Next'), isFalse);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets(
      'a complete pass submits what was answered, unknown as unknown',
      (tester) async {
        _phone(tester);
        final onboarding = FakeOnboarding(submitted: false);
        final drafts = FakeDraftStore();
        await _pump(tester, onboarding: onboarding, drafts: drafts);

        await _tap(tester, 'Chicken');
        expect(find.text('Question 1 of 6'), findsOneWidget);
        await _next(tester);
        expect(find.text('Chicken'), findsOneWidget);
        expect(
          find.text('How many times a week do you eat it?'),
          findsOneWidget,
        );
        await _type(tester, '3');
        await _next(tester);
        await _tap(tester, 'A medium amount');
        await _next(tester);
        expect(find.text('Transport · part 2 of 2'), findsOneWidget);
        await _tap(tester, 'None of these');
        await _next(tester);
        await _type(tester, '0');
        await _next(tester);
        await _tap(tester, "I don't know");
        expect(find.text('Question 6 of 6'), findsOneWidget);
        expect(drafts.draft, isNotNull);
        await _tap(tester, 'Submit');

        expect(onboarding.submissions.single.definitionId, 'survey-v1');
        expect(_sent(onboarding), {
          'food.groups/': {
            'choices': ['chicken'],
          },
          'food.frequency/chicken': {'number': 3},
          'food.portion/chicken': {'choice': 'medium'},
          'transport.modes/': {'choices': <String>[]},
          'flights.short/': {'number': 0},
          'flights.long/': {'unknown': true},
        });
        expect(drafts.draft, isNull);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets('a car asks for fuel; electric asks kWh, not litres', (
      tester,
    ) async {
      _phone(tester);
      await _pump(tester, onboarding: FakeOnboarding(submitted: false));
      await _tap(tester, "I don't know");
      await _next(tester);
      await _tap(tester, 'Car');
      await _next(tester);
      expect(find.text('How many trips a week?'), findsOneWidget);
      await _type(tester, '10');
      await _next(tester);
      await _type(tester, '12,5');
      await _next(tester);
      expect(find.text('What does the car run on?'), findsOneWidget);
      await _tap(tester, 'Electric');
      await _next(tester);
      expect(find.text('How many kWh per 100 km on average?'), findsOneWidget);
      expect(find.text('kWh per 100 km'), findsOneWidget);
    });

    testWidgets('out-of-range and fractional counts are refused with a hint', (
      tester,
    ) async {
      _phone(tester);
      await _pump(tester, onboarding: FakeOnboarding(submitted: false));
      await _tap(tester, 'Chicken');
      await _next(tester);
      await _type(tester, '36');
      expect(find.text('Enter a number from 1 to 35'), findsOneWidget);
      expect(_enabled(tester, 'Next'), isFalse);
      await _type(tester, '0');
      expect(_enabled(tester, 'Next'), isFalse);
      await _type(tester, '35');
      expect(find.text('Enter a number from 1 to 35'), findsNothing);
      expect(_enabled(tester, 'Next'), isTrue);
    });

    testWidgets('back keeps the answers already given', (tester) async {
      _phone(tester);
      await _pump(tester, onboarding: FakeOnboarding(submitted: false));
      await _tap(tester, 'Beef');
      await _next(tester);
      await _type(tester, '2');
      await _next(tester);
      await _tap(tester, 'Back');
      expect(find.widgetWithText(TextField, '2'), findsOneWidget);
      await _tap(tester, 'Back');
      final beef = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, 'Beef'),
      );
      expect(beef.value, isTrue);
    });

    testWidgets('an interrupted survey resumes where it stopped', (
      tester,
    ) async {
      _phone(tester);
      final onboarding = FakeOnboarding(submitted: false);
      final drafts = FakeDraftStore();
      await _pump(tester, onboarding: onboarding, drafts: drafts);
      await _tap(tester, 'Fish and seafood');
      await _next(tester);
      await _type(tester, '1');
      await _next(tester);
      expect(find.text('How much do you usually eat?'), findsOneWidget);

      // The app is closed and opened again.
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, onboarding: onboarding, drafts: drafts);
      expect(find.text('How much do you usually eat?'), findsOneWidget);
      expect(find.text('Question 3 of 6'), findsOneWidget);
      await _tap(tester, 'Back');
      expect(find.widgetWithText(TextField, '1'), findsOneWidget);
    });

    testWidgets('another account never sees the draft', (tester) async {
      _phone(tester);
      final drafts = FakeDraftStore()
        ..encoded = const SurveyDraft(
          userId: 'someone-else',
          definitionId: 'survey-v1',
          answers: {
            (question: 'food.groups', item: null): SurveyAnswer.choices([
              'beef',
            ]),
          },
        ).encode();
      await _pump(
        tester,
        onboarding: FakeOnboarding(submitted: false),
        drafts: drafts,
      );
      final beef = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, 'Beef'),
      );
      expect(beef.value, isFalse);
    });

    testWidgets('sign-out from the survey removes the draft', (tester) async {
      _phone(tester);
      final drafts = FakeDraftStore();
      final auth = FakeAuth(session: FakeAuth.user);
      await _pump(
        tester,
        onboarding: FakeOnboarding(submitted: false),
        drafts: drafts,
        auth: auth,
      );
      await _tap(tester, 'Beef');
      expect(drafts.draft, isNotNull);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(auth.currentSession, isNull);
      expect(drafts.draft, isNull);
    });

    testWidgets('a newer survey version keeps the answers that still fit', (
      tester,
    ) async {
      _phone(tester);
      final onboarding = FakeOnboarding(submitted: false);
      await _pump(tester, onboarding: onboarding);
      await _tap(tester, "I don't know");
      await _next(tester);
      await _tap(tester, 'None of these');
      await _next(tester);
      await _type(tester, '1');
      await _next(tester);
      await _type(tester, '2');
      onboarding
        ..submitFailure = const AppFailure(
          FailureKind.conflict,
          code: 'SURVEY_DEFINITION_OUTDATED',
          statusCode: 409,
        )
        ..survey = loadSurvey(id: 'survey-v2');
      await _tap(tester, 'Submit');
      expect(
        find.textContaining('The survey has been updated'),
        findsOneWidget,
      );
      expect(onboarding.submissions, isEmpty);
      await _tap(tester, 'Submit');
      expect(onboarding.submissions.single.definitionId, 'survey-v2');
      expect(_sent(onboarding)['flights.long/'], {'number': 2});
    });

    testWidgets('a server error keeps the answers and shows a message', (
      tester,
    ) async {
      _phone(tester);
      final onboarding = FakeOnboarding(submitted: false)
        ..submitFailure = AppFailure.network;
      await _pump(tester, onboarding: onboarding);
      await _tap(tester, "I don't know");
      await _next(tester);
      await _tap(tester, "I don't know");
      await _next(tester);
      await _tap(tester, "I don't know");
      await _next(tester);
      await _tap(tester, "I don't know");
      await _tap(tester, 'Submit');
      expect(find.byType(ErrorBanner), findsOneWidget);
      await _tap(tester, 'Submit');
      expect(onboarding.submissions, hasLength(1));
    });

    testWidgets('when the earlier submission cannot be checked, it retries', (
      tester,
    ) async {
      _phone(tester);
      final onboarding = FakeOnboarding()..statusFailure = AppFailure.network;
      await _pump(tester, onboarding: onboarding);
      expect(find.text('Try again'), findsOneWidget);
      await _tap(tester, 'Try again');
      // The account had submitted already, so the app opens.
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('habits can be updated from the Profile tab', (tester) async {
      _phone(tester);
      final onboarding = FakeOnboarding();
      await _pump(tester, onboarding: onboarding);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await _tap(tester, 'Update your habits');
      // Prefilled with the latest submission.
      final unknown = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, "I don't know"),
      );
      expect(unknown.value, isTrue);
      await _next(tester);
      await _tap(tester, 'Walking');
      await _next(tester);
      await _type(tester, '5');
      await _next(tester);
      await _type(tester, '1,5');
      await _next(tester);
      await _type(tester, '0');
      await _next(tester);
      await _type(tester, '0');
      await _tap(tester, 'Submit');
      expect(find.text('Your habits were saved.'), findsOneWidget);
      expect(_sent(onboarding)['transport.distance/walking'], {'number': 1.5});
      expect(find.text('Update your habits'), findsOneWidget);
    });

    testWidgets('a renewed token keeps the open survey and its answers', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      await _pump(tester, onboarding: FakeOnboarding(), auth: auth);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await _tap(tester, 'Update your habits');
      await _next(tester);
      await _tap(tester, 'Bus');
      await _next(tester);
      await _type(tester, '4');
      auth.renewToken();
      await tester.pumpAndSettle();
      expect(find.text('How many trips a week?'), findsOneWidget);
      expect(find.widgetWithText(TextField, '4'), findsOneWidget);
    });

    for (final language in api.Language.values) {
      testWidgets('every question type fits in $language at 2x text', (
        tester,
      ) async {
        _phone(tester, textScale: 2);
        final turkish = language == api.Language.tr;
        await _pump(
          tester,
          onboarding: FakeOnboarding(submitted: false),
          account: _account(language: language),
        );
        final next = turkish ? 'İleri' : 'Next';
        await _tap(tester, turkish ? 'Sığır eti' : 'Beef');
        await _tap(tester, next);
        // The longest hint: a number out of range.
        await _type(tester, '99');
        expect(tester.takeException(), isNull);
        await _type(tester, '2');
        await _tap(tester, next);
        await _tap(tester, turkish ? 'Orta' : 'A medium amount');
        await _tap(tester, next);
        await _tap(tester, turkish ? 'Otomobil' : 'Car');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
