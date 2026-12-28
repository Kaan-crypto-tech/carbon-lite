import 'dart:async';

import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_actions.dart';
import 'survey_draft.dart';
import 'survey_providers.dart';
import 'survey_rules.dart';

/// The onboarding survey, one question per screen (DES-006, REQ-CORE-001).
///
/// The first time it is required: the router keeps the user here until it is
/// submitted. With [update] it is opened from the Profile tab, prefilled with
/// the latest submission, and a new submission supersedes it (REQ-LOG-003).
/// Unsent answers are kept on the device so the survey can be resumed.
class SurveyPage extends ConsumerStatefulWidget {
  const SurveyPage({super.key, this.update = false});

  final bool update;

  @override
  ConsumerState<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends ConsumerState<SurveyPage> {
  api.SurveyDefinition? _survey;
  String? _userId;
  var _answers = <AnswerPath, SurveyAnswer>{};
  var _index = 0;
  AppFailure? _loadFailure;

  /// Whether the load failure is the check for an earlier submission, which
  /// the router owns, rather than the survey itself.
  var _statusFailed = false;
  AppFailure? _failure;
  var _outdated = false;
  var _busy = false;

  /// Draft writes run one after another, so an older one never wins.
  Future<void> _saving = Future.value();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool keepAnswers = false}) async {
    setState(() {
      _loadFailure = null;
      _statusFailed = false;
      if (!keepAnswers) _survey = null;
    });
    final status = ref.read(surveyStatusProvider);
    if (status.hasError) {
      // Without knowing whether the survey was already submitted, it must not
      // be asked again. Retrying reloads the status; the router does the rest.
      final error = status.error;
      setState(() {
        _statusFailed = true;
        _loadFailure = error is AppFailure ? error : AppFailure.unknown;
      });
      return;
    }
    try {
      final repository = ref.read(onboardingRepositoryProvider);
      final userId = ref.read(sessionProvider).value?.userId;
      final survey = await repository.getDefinition();
      var answers = keepAnswers ? _answers : <AnswerPath, SurveyAnswer>{};
      AnswerPath? position;
      if (!keepAnswers) {
        final draft = await ref.read(surveyDraftStoreProvider).read();
        if (draft != null && draft.userId == userId) {
          answers = draft.answers;
          position = draft.position;
        } else if (widget.update) {
          final current = (await ref.read(surveyStatusProvider.future))
              ?.current;
          if (current != null) {
            answers = {
              for (final answer in current.answers)
                (question: answer.questionKey, item: answer.item):
                    SurveyAnswer.fromApi(answer),
            };
          }
        }
      }
      // Answers from another survey version are kept only where they still
      // fit; anything else is asked again.
      answers = _fitting(survey, answers);
      final slots = askedSlots(survey, answers);
      var index = position == null
          ? 0
          : slots.indexWhere((slot) => slot.path == position);
      if (keepAnswers) {
        // Continue at the first question that still needs an answer.
        index = slots.indexWhere((slot) => !answers.containsKey(slot.path));
        if (index < 0) index = slots.length - 1;
      }
      if (!mounted) return;
      setState(() {
        _survey = survey;
        _userId = userId;
        _answers = answers;
        _index = index < 0 ? 0 : index;
      });
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _loadFailure = failure);
    }
  }

  static Map<AnswerPath, SurveyAnswer> _fitting(
    api.SurveyDefinition survey,
    Map<AnswerPath, SurveyAnswer> answers,
  ) {
    final questions = {
      for (final section in survey.sections)
        for (final question in section.questions) question.key: question,
    };
    final valid = {
      for (final entry in answers.entries)
        if (questions[entry.key.question] case final question?
            when answerFits(question, entry.value))
          entry.key: entry.value,
    };
    return askedAnswers(survey, valid);
  }

  List<SurveySlot> get _slots => askedSlots(_survey!, _answers);

  void _saveDraft() {
    final survey = _survey, userId = _userId;
    if (survey == null || userId == null) return;
    final slots = _slots;
    final draft = SurveyDraft(
      userId: userId,
      definitionId: survey.id,
      answers: Map.of(_answers),
      position: _index < slots.length ? slots[_index].path : null,
    );
    final store = ref.read(surveyDraftStoreProvider);
    _saving = _saving.then((_) => store.write(draft)).catchError((Object _) {
      // The draft is a convenience; failing to keep it must not stop the user.
    });
  }

  void _setAnswer(AnswerPath path, SurveyAnswer? answer) {
    setState(() {
      _failure = null;
      final next = Map.of(_answers);
      if (answer == null) {
        next.remove(path);
      } else {
        next[path] = answer;
      }
      // A changed choice can hide later questions; their answers go too.
      _answers = askedAnswers(_survey!, next);
    });
    _saveDraft();
  }

  void _move(int delta) {
    setState(() {
      _failure = null;
      _index = (_index + delta).clamp(0, _slots.length - 1);
    });
    _saveDraft();
  }

  Future<void> _submit() async {
    final survey = _survey!;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final answers = askedAnswers(survey, _answers);
      final response = await ref.read(onboardingRepositoryProvider).submit(
        survey.id,
        [for (final entry in answers.entries) entry.value.toApi(entry.key)],
      );
      await _saving;
      await ref.read(surveyDraftStoreProvider).clear();
      final status = ref.read(surveyStatusProvider.notifier);
      if (!mounted) return;
      if (widget.update) {
        // Leave first: the status change below makes the router rebuild.
        final messenger = ScaffoldMessenger.of(context);
        final text = AppLocalizations.of(context).surveySaved;
        context.pop();
        messenger.showSnackBar(SnackBar(content: Text(text)));
      }
      // The first time, this makes the router open the app.
      status.submitted(response);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      if (failure.code == 'SURVEY_DEFINITION_OUTDATED') {
        setState(() => _outdated = true);
        await _load(keepAnswers: true);
      } else {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await _saving;
    if (!mounted) return;
    await signOutAndClear(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final survey = _survey;
    final Widget body;
    if (_loadFailure != null) {
      body = _Centered(
        children: [
          ErrorBanner(_loadFailure!),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _statusFailed
                ? () => ref.invalidate(surveyStatusProvider)
                : _load,
            child: Text(l10n.retry),
          ),
          if (!widget.update)
            TextButton(onPressed: _signOut, child: Text(l10n.signOut)),
        ],
      );
    } else if (survey == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _question(context, survey);
    }
    return PopScope(
      // System back goes to the previous question before leaving the page.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _move(-1);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.surveyTitle),
          automaticallyImplyLeading: false,
          leading: widget.update
              ? IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.surveyClose,
                  // The draft stays, so the user can continue later.
                  onPressed: () => context.pop(),
                )
              : null,
          actions: [
            if (!widget.update && _loadFailure == null)
              TextButton(onPressed: _signOut, child: Text(l10n.signOut)),
          ],
        ),
        body: SafeArea(child: body),
      ),
    );
  }

  Widget _question(BuildContext context, api.SurveyDefinition survey) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final turkish = Localizations.localeOf(context).languageCode == 'tr';
    String text(api.LocalizedText value) => turkish ? value.tr : value.en;

    final slots = _slots;
    final index = _index.clamp(0, slots.length - 1);
    final slot = slots[index];
    final question = slot.question;
    final answer = _answers[slot.path];
    final complete = answer != null && answerFits(question, answer);
    final last = index == slots.length - 1;
    final sectionIndex = survey.sections.indexOf(slot.section);
    final itemLabel = slot.item == null ? null : _optionLabel(survey, slot);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.surveySection(
                      text(slot.section.title),
                      sectionIndex + 1,
                      survey.sections.length,
                    ),
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    label: l10n.surveyProgress(index + 1, slots.length),
                    child: LinearProgressIndicator(
                      value: (index + 1) / slots.length,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ExcludeSemantics(
                    child: Text(
                      l10n.surveyProgress(index + 1, slots.length),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                key: ValueKey(slot.path),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                children: [
                  if (_outdated) ...[
                    _Notice(l10n.surveyOutdated),
                    const SizedBox(height: 16),
                  ] else if (index == 0) ...[
                    Text(l10n.surveyIntro, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 16),
                  ],
                  if (itemLabel != null)
                    Text(
                      text(itemLabel),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      text(question.label),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  if (question.help != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      text(question.help!),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 16),
                  switch (question.type) {
                    api.QuestionType.singleChoice => _SingleChoice(
                      question: question,
                      answer: answer,
                      text: text,
                      onChanged: (value) => _setAnswer(slot.path, value),
                    ),
                    api.QuestionType.multiChoice => _MultiChoice(
                      question: question,
                      answer: answer,
                      text: text,
                      onChanged: (value) => _setAnswer(slot.path, value),
                    ),
                    _ => _NumberInput(
                      question: question,
                      answer: answer,
                      onChanged: (value) => _setAnswer(slot.path, value),
                    ),
                  },
                  if (_failure != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(_failure!),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  if (index > 0)
                    OutlinedButton(
                      onPressed: _busy ? null : () => _move(-1),
                      child: Text(l10n.surveyBack),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: !complete || _busy
                        ? null
                        : last
                        ? _submit
                        : () => _move(1),
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(last ? l10n.surveySubmit : l10n.surveyNext),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static api.LocalizedText? _optionLabel(
    api.SurveyDefinition survey,
    SurveySlot slot,
  ) {
    for (final section in survey.sections) {
      for (final question in section.questions) {
        if (question.key != slot.question.forEach) continue;
        for (final option in question.options ?? const <api.Option>[]) {
          if (option.key == slot.item) return option.label;
        }
      }
    }
    return null;
  }
}

typedef _Text = String Function(api.LocalizedText value);

/// Sentinel for the "I don't know" radio; option keys never contain '!'.
const _unknownKey = '!unknown';

class _SingleChoice extends StatelessWidget {
  const _SingleChoice({
    required this.question,
    required this.answer,
    required this.text,
    required this.onChanged,
  });

  final api.Question question;
  final SurveyAnswer? answer;
  final _Text text;
  final ValueChanged<SurveyAnswer?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = answer?.unknown == true ? _unknownKey : answer?.choice;
    return RadioGroup<String>(
      groupValue: current,
      onChanged: (value) => onChanged(
        value == null
            ? null
            : value == _unknownKey
            ? const SurveyAnswer.unknown()
            : SurveyAnswer.choice(value),
      ),
      child: Column(
        children: [
          for (final option in question.options ?? const <api.Option>[])
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: option.key,
              title: Text(text(option.label)),
            ),
          const Divider(),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            value: _unknownKey,
            title: Text(l10n.surveyUnknown),
          ),
        ],
      ),
    );
  }
}

class _MultiChoice extends StatelessWidget {
  const _MultiChoice({
    required this.question,
    required this.answer,
    required this.text,
    required this.onChanged,
  });

  final api.Question question;
  final SurveyAnswer? answer;
  final _Text text;
  final ValueChanged<SurveyAnswer?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = answer?.choices ?? const <String>[];
    final none = answer?.choices?.isEmpty ?? false;
    final unknown = answer?.unknown ?? false;
    final options = question.options ?? const <api.Option>[];

    void toggle(String key, bool on) {
      final next = [
        for (final option in options)
          if (option.key == key ? on : chosen.contains(option.key)) option.key,
      ];
      // Unticking the last option clears the answer; "none of these" is only
      // ever an explicit choice.
      onChanged(next.isEmpty ? null : SurveyAnswer.choices(next));
    }

    return Column(
      children: [
        for (final option in options)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: chosen.contains(option.key),
            title: Text(text(option.label)),
            onChanged: (on) => toggle(option.key, on ?? false),
          ),
        const Divider(),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: none,
          title: Text(l10n.surveyNone),
          onChanged: (on) =>
              onChanged(on == true ? const SurveyAnswer.choices([]) : null),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: unknown,
          title: Text(l10n.surveyUnknown),
          onChanged: (on) =>
              onChanged(on == true ? const SurveyAnswer.unknown() : null),
        ),
      ],
    );
  }
}

class _NumberInput extends StatefulWidget {
  const _NumberInput({
    required this.question,
    required this.answer,
    required this.onChanged,
  });

  final api.Question question;
  final SurveyAnswer? answer;
  final ValueChanged<SurveyAnswer?> onChanged;

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final number = widget.answer?.number;
    if (number != null && _controller.text.isEmpty) {
      _controller.text = _format(context, number);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _whole => widget.question.type == api.QuestionType.count;

  static String _format(BuildContext context, num value) => NumberFormat(
    '0.###',
    Localizations.localeOf(context).toString(),
  ).format(value);

  void _changed(String text) {
    final value = parseNumber(text);
    widget.onChanged(value == null ? null : SurveyAnswer.number(value));
  }

  String? _error(AppLocalizations l10n) {
    final answer = widget.answer;
    if (_controller.text.trim().isEmpty || answer?.unknown == true) {
      return null;
    }
    final value = parseNumber(_controller.text);
    final question = widget.question;
    if (value != null && _whole && value != value.round()) {
      return l10n.surveyWholeNumber;
    }
    if (value == null || answer == null || !answerFits(question, answer)) {
      return l10n.surveyRange(
        _format(context, question.minimum ?? 0),
        _format(context, question.maximum ?? 0),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unknown = widget.answer?.unknown ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: !unknown,
          keyboardType: TextInputType.numberWithOptions(decimal: !_whole),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(_whole ? r'[0-9]' : r'[0-9.,]'),
            ),
          ],
          decoration: InputDecoration(
            labelText: l10n.surveyNumberLabel,
            suffixText: _unitText(l10n, widget.question.unit),
            errorText: _error(l10n),
            errorMaxLines: 3,
          ),
          onChanged: _changed,
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: unknown,
          title: Text(l10n.surveyUnknown),
          onChanged: (on) {
            if (on == true) {
              widget.onChanged(const SurveyAnswer.unknown());
            } else {
              // Back to whatever is typed in the field, if anything.
              _changed(_controller.text);
            }
          },
        ),
      ],
    );
  }
}

String? _unitText(AppLocalizations l10n, String? unit) => switch (unit) {
  null => null,
  'per_week' => l10n.unitPerWeek,
  'km' => l10n.unitKm,
  'L_per_100km' => l10n.unitLPer100km,
  'kWh_per_100km' => l10n.unitKwhPer100km,
  'people' => l10n.unitPeople,
  'per_year' => l10n.unitPerYear,
  // A unit added in a later survey version still shows something sensible.
  _ => unit,
};

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer)),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
