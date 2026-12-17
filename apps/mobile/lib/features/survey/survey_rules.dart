import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter/foundation.dart';

/// Which question an answer belongs to. Repeated (for_each) questions have one
/// path per chosen item.
typedef AnswerPath = ({String question, String? item});

/// One answer as the user gave it. Exactly one kind of value is set.
///
/// "I don't know" is [SurveyAnswer.unknown] and is never turned into zero.
/// An empty list from [SurveyAnswer.choices] means "none of these", which is
/// a real answer (REQ-DATA-002).
@immutable
class SurveyAnswer {
  const SurveyAnswer.choice(String this.choice)
    : choices = null,
      number = null,
      unknown = false;

  const SurveyAnswer.choices(List<String> this.choices)
    : choice = null,
      number = null,
      unknown = false;

  const SurveyAnswer.number(num this.number)
    : choice = null,
      choices = null,
      unknown = false;

  const SurveyAnswer.unknown()
    : choice = null,
      choices = null,
      number = null,
      unknown = true;

  final String? choice;
  final List<String>? choices;
  final num? number;
  final bool unknown;

  /// The options this answer chose. "I don't know" chooses nothing.
  List<String> get selected =>
      choices ?? (choice != null ? [choice!] : const []);

  /// Reads the API's answer shape (also used for the device draft).
  static (AnswerPath, SurveyAnswer)? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['question_key'];
    final item = json['item'];
    if (key is! String || (item != null && item is! String)) return null;
    final path = (question: key, item: item as String?);
    final choice = json['choice'];
    final choices = json['choices'];
    final number = json['number'];
    final answer = switch ((choice, choices, number, json['unknown'])) {
      (String c, null, null, false || null) => SurveyAnswer.choice(c),
      (null, List l, null, false || null) when l.every((e) => e is String) =>
        SurveyAnswer.choices(List.unmodifiable(l.cast<String>())),
      (null, null, num n, false || null) => SurveyAnswer.number(n),
      (null, null, null, true) => const SurveyAnswer.unknown(),
      _ => null,
    };
    return answer == null ? null : (path, answer);
  }

  Map<String, Object?> toJson(AnswerPath path) => {
    'question_key': path.question,
    if (path.item != null) 'item': path.item,
    if (choice != null) 'choice': choice,
    if (choices != null) 'choices': choices,
    if (number != null) 'number': number,
    if (unknown) 'unknown': true,
  };

  /// The generated model sends every field; the unused ones must be null.
  api.Answer toApi(AnswerPath path) => api.Answer(
    questionKey: path.question,
    item: path.item,
    choice: choice,
    choices: choices == null ? null : List.of(choices!),
    number: number,
    unknown: unknown,
  );

  static SurveyAnswer fromApi(api.Answer answer) {
    if (answer.unknown) return const SurveyAnswer.unknown();
    if (answer.choice != null) return SurveyAnswer.choice(answer.choice!);
    if (answer.number != null) return SurveyAnswer.number(answer.number!);
    return SurveyAnswer.choices(List.unmodifiable(answer.choices ?? []));
  }

  @override
  bool operator ==(Object other) =>
      other is SurveyAnswer &&
      other.choice == choice &&
      listEquals(other.choices, choices) &&
      other.number == number &&
      other.unknown == unknown;

  @override
  int get hashCode => Object.hash(
    choice,
    choices == null ? null : Object.hashAll(choices!),
    number,
    unknown,
  );
}

/// One question as asked.
@immutable
class SurveySlot {
  const SurveySlot(this.section, this.question, [this.item]);

  final api.Section section;
  final api.Question question;
  final String? item;

  AnswerPath get path => (question: question.key, item: item);
}

/// The questions to ask, in order, given the answers so far. Mirrors
/// `asked()` in backend/app/modules/onboarding/rules.py; the server checks the
/// submission again and has the last word.
List<SurveySlot> askedSlots(
  api.SurveyDefinition survey,
  Map<AnswerPath, SurveyAnswer> answers,
) {
  final questions = {
    for (final section in survey.sections)
      for (final question in section.questions) question.key: question,
  };
  final slots = <SurveySlot>[];
  // Only an asked question's answer counts: an answer to a hidden question
  // must not open the questions that depend on it.
  List<String> selected(String key) =>
      slots.any((slot) => slot.path == (question: key, item: null))
      ? answers[(question: key, item: null)]?.selected ?? const []
      : const [];

  for (final section in survey.sections) {
    for (final question in section.questions) {
      final condition = question.showIf;
      if (condition != null &&
          !selected(condition.question).any(condition.anyOf.contains)) {
        continue;
      }
      final source = question.forEach;
      if (source == null) {
        slots.add(SurveySlot(section, question));
        continue;
      }
      final chosen = selected(source).toSet();
      // Options order, not answer order, so the sequence is stable.
      for (final option in questions[source]?.options ?? const <api.Option>[]) {
        if (chosen.contains(option.key)) {
          slots.add(SurveySlot(section, question, option.key));
        }
      }
    }
  }
  return slots;
}

/// Whether an answer fits its question. Mirrors `_check()` on the server.
bool answerFits(api.Question question, SurveyAnswer answer) {
  if (answer.unknown) return true;
  final options = {for (final o in question.options ?? <api.Option>[]) o.key};
  switch (question.type) {
    case api.QuestionType.singleChoice:
      return answer.choice != null && options.contains(answer.choice);
    case api.QuestionType.multiChoice:
      final choices = answer.choices;
      return choices != null &&
          choices.toSet().length == choices.length &&
          options.containsAll(choices);
    case api.QuestionType.count:
    case api.QuestionType.number:
      final number = answer.number;
      if (number == null || !number.isFinite) return false;
      if (question.type == api.QuestionType.count && number != number.round()) {
        return false;
      }
      final low = question.minimum, high = question.maximum;
      return low != null && high != null && number >= low && number <= high;
  }
}

/// Only the answers to questions still asked, in the order they are asked.
/// Answers to questions that a later change hid are dropped, as the server
/// refuses them.
Map<AnswerPath, SurveyAnswer> askedAnswers(
  api.SurveyDefinition survey,
  Map<AnswerPath, SurveyAnswer> answers,
) => {
  for (final slot in askedSlots(survey, answers))
    slot.path: ?answers[slot.path],
};

/// Reads a number typed by the user. Accepts a decimal comma, as in Turkish.
num? parseNumber(String text) {
  final normalized = text.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final value = num.tryParse(normalized);
  return value != null && value.isFinite ? value : null;
}
