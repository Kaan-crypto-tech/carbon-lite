"""Which questions are asked, and whether the answers fit them (REQ-DATA-001).

The app uses the same rules to decide what to show; the server has the last word.
"""

from dataclasses import dataclass

from app.modules.onboarding.schemas import Answer, Question, QuestionType, SurveyContent


@dataclass(frozen=True)
class Slot:
    """One question as asked: repeated questions have one slot per chosen item."""

    question: Question
    item: str | None = None

    @property
    def path(self) -> tuple[str, str | None]:
        return (self.question.key, self.item)


@dataclass(frozen=True)
class Problem:
    question_key: str
    item: str | None
    code: str


def _selected(answer: Answer | None) -> list[str]:
    """The options an answer chose. "I don't know" chooses nothing."""
    if answer is None or answer.unknown:
        return []
    if answer.choices is not None:
        return answer.choices
    return [answer.choice] if answer.choice is not None else []


def asked(survey: SurveyContent, answers: list[Answer]) -> list[Slot]:
    """The questions to ask, in order, given the answers so far."""
    by_path = {(a.question_key, a.item): a for a in answers}
    slots: list[Slot] = []

    def selected(key: str) -> set[str]:
        # Only an asked question's answer counts: an answer to a hidden
        # question must not open the questions that depend on it.
        if not any(slot.path == (key, None) for slot in slots):
            return set()
        return set(_selected(by_path.get((key, None))))

    for question in survey.questions():
        if question.show_if and not selected(question.show_if.question) & set(
            question.show_if.any_of
        ):
            continue
        if question.for_each:
            source = next(q for q in survey.questions() if q.key == question.for_each)
            chosen = selected(question.for_each)
            # Options order, not answer order, so the sequence is stable.
            slots += [Slot(question, o.key) for o in source.options or [] if o.key in chosen]
        else:
            slots.append(Slot(question))
    return slots


def _check(question: Question, answer: Answer) -> str | None:
    if answer.unknown:
        return None
    options = {o.key for o in question.options or []}
    match question.type:
        case QuestionType.SINGLE_CHOICE:
            if answer.choice is None:
                return "invalid_type"
            return None if answer.choice in options else "invalid_choice"
        case QuestionType.MULTI_CHOICE:
            if answer.choices is None:
                return "invalid_type"
            if len(set(answer.choices)) != len(answer.choices):
                return "duplicate_choice"
            return None if set(answer.choices) <= options else "invalid_choice"
        case QuestionType.COUNT | QuestionType.NUMBER:
            number = answer.number
            if number is None:
                return "invalid_type"
            if question.type is QuestionType.COUNT and not number.is_integer():
                return "not_whole_number"
            low, high = question.minimum, question.maximum
            assert low is not None and high is not None  # noqa: S101 - checked by the schema
            return None if low <= number <= high else "out_of_range"


def problems(survey: SurveyContent, answers: list[Answer]) -> list[Problem]:
    """Everything wrong with a complete submission. Empty means valid.

    Every asked question needs an answer, which may be "I don't know"; an
    answer to a question that was not asked is refused rather than ignored.
    """
    found: list[Problem] = []
    by_path: dict[tuple[str, str | None], Answer] = {}
    for answer in answers:
        path = (answer.question_key, answer.item)
        if path in by_path:
            found.append(Problem(*path, "duplicate_answer"))
        by_path[path] = answer
    slots = asked(survey, answers)
    for slot in slots:
        answer = by_path.get(slot.path)
        if answer is None:
            found.append(Problem(*slot.path, "missing"))
        elif code := _check(slot.question, answer):
            found.append(Problem(*slot.path, code))
    expected = {slot.path for slot in slots}
    found += [Problem(*path, "not_asked") for path in by_path if path not in expected]
    return found
