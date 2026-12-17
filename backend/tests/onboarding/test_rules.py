"""Conditional questions and answer validation (REQ-DATA-001, REQ-CORE-001)."""

import json
from pathlib import Path
from typing import Any

import pytest
from pydantic import ValidationError

from app.modules.onboarding.rules import asked, problems
from app.modules.onboarding.schemas import Answer, SurveyContent

DEFINITION = Path(__file__).parents[2] / "app/modules/onboarding/definitions/onboarding_v1.json"
SURVEY = SurveyContent.model_validate_json(DEFINITION.read_text(encoding="utf-8"))
CASES = json.loads((Path(__file__).parent / "fixtures/asked_cases.json").read_text())["cases"]


def answer(key: str, item: str | None = None, **value: Any) -> Answer:  # noqa: ANN401
    return Answer(question_key=key, item=item, **value)


@pytest.mark.parametrize("case", CASES, ids=lambda c: c["name"])
def test_asks_the_shared_cases(case: dict[str, Any]) -> None:
    answers = [Answer(**a) for a in case["answers"]]
    assert [list(s.path) for s in asked(SURVEY, answers)] == case["asked"]


def complete() -> list[Answer]:
    """A full, valid set of answers."""
    return [
        answer("food.groups", choices=["chicken", "legumes"]),
        answer("food.frequency", "chicken", number=3),
        answer("food.frequency", "legumes", unknown=True),
        answer("food.portion", "chicken", choice="medium"),
        answer("food.portion", "legumes", choice="large"),
        answer("transport.modes", choices=["car", "walking"]),
        answer("transport.trips", "car", number=4),
        answer("transport.trips", "walking", number=10),
        answer("transport.distance", "car", number=12.5),
        answer("transport.distance", "walking", unknown=True),
        answer("car.fuel", choice="diesel"),
        answer("car.consumption_litres", unknown=True),
        answer("car.occupancy", number=2),
        answer("flights.short", number=0),
        answer("flights.long", unknown=True),
    ]


def test_complete_answers_with_unknowns_are_valid() -> None:
    assert problems(SURVEY, complete()) == []


def codes(answers: list[Answer]) -> list[tuple[str, str | None, str]]:
    return [(p.question_key, p.item, p.code) for p in problems(SURVEY, answers)]


def test_every_asked_question_needs_an_answer() -> None:
    missing = [a for a in complete() if a.question_key != "car.occupancy"]
    assert codes(missing) == [("car.occupancy", None, "missing")]


def test_refuses_answers_to_questions_that_were_not_asked() -> None:
    extra = [*complete(), answer("car.consumption_kwh", number=15)]
    assert codes(extra) == [("car.consumption_kwh", None, "not_asked")]
    unchosen = [*complete(), answer("food.frequency", "beef", number=1)]
    assert codes(unchosen) == [("food.frequency", "beef", "not_asked")]
    assert codes([*complete(), answer("no.such", number=1)]) == [("no.such", None, "not_asked")]


@pytest.mark.parametrize(
    ("changed", "code"),
    [
        (answer("car.occupancy", number=0), "out_of_range"),
        (answer("car.occupancy", number=10), "out_of_range"),
        (answer("car.occupancy", number=1.5), "not_whole_number"),
        (answer("car.occupancy", choice="two"), "invalid_type"),
        (answer("car.fuel", choice="steam"), "invalid_choice"),
        (answer("car.fuel", choices=["diesel"]), "invalid_type"),
    ],
)
def test_refuses_values_that_do_not_fit(changed: Answer, code: str) -> None:
    answers = [a for a in complete() if a.question_key != changed.question_key] + [changed]
    assert codes(answers)[0] == (changed.question_key, None, code)


def test_refuses_repeated_and_unknown_choices() -> None:
    def with_groups(*groups: str) -> list[Answer]:
        rest = [a for a in complete() if not a.question_key.startswith("food.")]
        return [answer("food.groups", choices=list(groups)), *rest]

    assert codes(with_groups("eggs", "eggs"))[0] == ("food.groups", None, "duplicate_choice")
    assert codes(with_groups("cake"))[0] == ("food.groups", None, "invalid_choice")


def test_refuses_two_answers_to_one_question() -> None:
    twice = [*complete(), answer("flights.short", number=1)]
    assert ("flights.short", None, "duplicate_answer") in codes(twice)


def test_zero_is_a_real_answer_and_differs_from_unknown() -> None:
    zero = answer("flights.short", number=0)
    unknown = answer("flights.short", unknown=True)
    assert (zero.number, zero.unknown) == (0, False)
    assert (unknown.number, unknown.unknown) == (None, True)


@pytest.mark.parametrize(
    "value",
    [{}, {"number": 1, "unknown": True}, {"choice": "a", "choices": ["a"]}, {"unknown": False}],
)
def test_an_answer_holds_exactly_one_value(value: dict[str, Any]) -> None:
    with pytest.raises(ValidationError, match="exactly one"):
        answer("flights.short", **value)


def test_an_answer_refuses_infinite_numbers() -> None:
    with pytest.raises(ValidationError):
        answer("flights.short", number=float("inf"))


def survey(*questions: dict[str, Any]) -> dict[str, Any]:
    text = {"tr": "x", "en": "x"}
    for question in questions:
        question.setdefault("label", text)
    return {
        "survey_key": "test",
        "version": 1,
        "sections": [{"key": "s", "title": text, "questions": list(questions)}],
    }


CHOICE = {
    "key": "pick",
    "type": "multi_choice",
    "options": [{"key": "a", "label": {"tr": "a", "en": "a"}}],
}
COUNT = {"key": "count", "type": "count", "minimum": 0, "maximum": 5, "unit": "per_week"}


@pytest.mark.parametrize(
    ("questions", "message"),
    [
        ([COUNT, COUNT], "appears twice"),
        ([COUNT | {"key": "x", "for_each": "count"}, COUNT], "later or unknown"),
        ([COUNT, COUNT | {"key": "x", "for_each": "count"}], "not multi-choice"),
        ([CHOICE, COUNT | {"show_if": {"question": "pick", "any_of": ["b"]}}], "unknown options"),
        ([COUNT | {"minimum": 5}], "invalid range"),
        ([COUNT | {"unit": None}], "minimum, maximum and unit"),
        ([CHOICE | {"options": None}], "options belong"),
        ([COUNT | {"options": CHOICE["options"]}], "options belong"),
    ],
)
def test_definition_errors_are_caught(questions: list[dict[str, Any]], message: str) -> None:
    with pytest.raises(ValidationError, match=message):
        SurveyContent.model_validate(survey(*[dict(q) for q in questions]))


def test_a_minimal_definition_is_accepted() -> None:
    content = survey(dict(CHOICE), COUNT | {"key": "x", "for_each": "pick"})
    assert len(SurveyContent.model_validate(content).questions()) == 2


def test_every_text_exists_in_both_languages() -> None:
    texts = [s.title for s in SURVEY.sections]
    for question in SURVEY.questions():
        texts += [question.label, *([question.help] if question.help else [])]
        texts += [o.label for o in question.options or []]
    assert all(text.tr.strip() and text.en.strip() for text in texts)
