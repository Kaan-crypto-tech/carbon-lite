import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'survey_rules.dart';

/// Unsent survey answers kept on this device so an interrupted survey can be
/// resumed (DES-006). Encrypted by the platform, tied to one account and one
/// survey version, and removed on submit and on sign-out.
class SurveyDraft {
  const SurveyDraft({
    required this.userId,
    required this.definitionId,
    required this.answers,
    this.position,
  });

  final String userId;
  final String definitionId;
  final Map<AnswerPath, SurveyAnswer> answers;

  /// The question that was on screen.
  final AnswerPath? position;

  String encode() => jsonEncode({
    'user_id': userId,
    'definition_id': definitionId,
    'answers': [
      for (final entry in answers.entries) entry.value.toJson(entry.key),
    ],
    if (position != null)
      'position': {'question_key': position!.question, 'item': position!.item},
  });

  /// Null for anything unreadable: a broken draft is dropped, not guessed at.
  static SurveyDraft? decode(String text) {
    try {
      final json = jsonDecode(text);
      if (json is! Map) return null;
      final userId = json['user_id'], definitionId = json['definition_id'];
      final rawAnswers = json['answers'];
      if (userId is! String || definitionId is! String || rawAnswers is! List) {
        return null;
      }
      final answers = <AnswerPath, SurveyAnswer>{};
      for (final raw in rawAnswers) {
        final parsed = SurveyAnswer.fromJson(raw);
        if (parsed == null) return null;
        answers[parsed.$1] = parsed.$2;
      }
      AnswerPath? position;
      final rawPosition = json['position'];
      if (rawPosition is Map &&
          rawPosition['question_key'] is String &&
          (rawPosition['item'] == null || rawPosition['item'] is String)) {
        position = (
          question: rawPosition['question_key'] as String,
          item: rawPosition['item'] as String?,
        );
      }
      return SurveyDraft(
        userId: userId,
        definitionId: definitionId,
        answers: answers,
        position: position,
      );
    } on FormatException {
      return null;
    }
  }
}

abstract class SurveyDraftStore {
  Future<SurveyDraft?> read();

  Future<void> write(SurveyDraft draft);

  Future<void> clear();
}

class SecureSurveyDraftStore implements SurveyDraftStore {
  SecureSurveyDraftStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'carbonlite.survey_draft';

  final FlutterSecureStorage _storage;

  @override
  Future<SurveyDraft?> read() async {
    final text = await _storage.read(key: _key);
    return text == null ? null : SurveyDraft.decode(text);
  }

  @override
  Future<void> write(SurveyDraft draft) =>
      _storage.write(key: _key, value: draft.encode());

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
