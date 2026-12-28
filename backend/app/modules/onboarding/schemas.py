from datetime import datetime
from enum import StrEnum
from typing import Annotated, Self
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, StringConstraints, model_validator

from app.core.schemas import RequestModel

Key = Annotated[str, StringConstraints(pattern=r"^[a-z][a-z0-9_.]{0,63}$")]


class LocalizedText(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    tr: str = Field(min_length=1)
    en: str = Field(min_length=1)


class QuestionType(StrEnum):
    SINGLE_CHOICE = "single_choice"
    MULTI_CHOICE = "multi_choice"
    # A whole number, such as times per week.
    COUNT = "count"
    NUMBER = "number"


class Option(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    key: Key
    label: LocalizedText


class Condition(BaseModel):
    """Shown only if the earlier question's answer includes one of the options."""

    model_config = ConfigDict(extra="forbid", frozen=True)

    question: Key
    any_of: list[Key] = Field(min_length=1)


class Question(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    key: Key
    type: QuestionType
    label: LocalizedText
    help: LocalizedText | None = None
    options: list[Option] | None = None
    minimum: float | None = None
    maximum: float | None = None
    unit: str | None = None
    for_each: Key | None = Field(
        default=None,
        description="Asked once for every option chosen in this earlier multi-choice question.",
    )
    show_if: Condition | None = None

    @model_validator(mode="after")
    def _consistent(self) -> Self:
        choice = self.type in (QuestionType.SINGLE_CHOICE, QuestionType.MULTI_CHOICE)
        if choice != bool(self.options):
            raise ValueError(f"{self.key}: options belong to choice questions only")
        if self.options and len({o.key for o in self.options}) != len(self.options):
            raise ValueError(f"{self.key}: option keys repeat")
        if not choice and (self.minimum is None or self.maximum is None or not self.unit):
            raise ValueError(f"{self.key}: numbers need a minimum, maximum and unit")
        if self.minimum is not None and self.maximum is not None:
            if not 0 <= self.minimum < self.maximum:
                raise ValueError(f"{self.key}: invalid range")
        return self


class Section(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    key: Key
    title: LocalizedText
    questions: list[Question] = Field(min_length=1)


class SurveyContent(BaseModel):
    """The questions. Stored unchanged with each published version."""

    model_config = ConfigDict(extra="forbid", frozen=True)

    survey_key: Key
    version: int = Field(ge=1)
    sections: list[Section] = Field(min_length=1)

    @model_validator(mode="after")
    def _references(self) -> Self:
        seen: dict[str, Question] = {}
        for question in (q for s in self.sections for q in s.questions):
            if question.key in seen:
                raise ValueError(f"{question.key} appears twice")
            for reference in (question.for_each, question.show_if and question.show_if.question):
                if reference and reference not in seen:
                    raise ValueError(f"{question.key} refers to a later or unknown question")
            if question.for_each and seen[question.for_each].type != QuestionType.MULTI_CHOICE:
                raise ValueError(f"{question.key} repeats over a question that is not multi-choice")
            if question.show_if:
                target = seen[question.show_if.question]
                known = {o.key for o in target.options or []}
                if not target.options or not set(question.show_if.any_of) <= known:
                    raise ValueError(f"{question.key} depends on unknown options")
            seen[question.key] = question
        return self

    def questions(self) -> list[Question]:
        return [q for s in self.sections for q in s.questions]


class SurveyDefinition(SurveyContent):
    id: UUID
    published_at: datetime


class Answer(RequestModel):
    """One answer. Exactly one of choice, choices, number or unknown is given.

    `unknown` is "I don't know". It is never turned into zero, and an empty
    `choices` list ("none of these") is a real answer, unlike `unknown`.
    """

    question_key: Key
    item: Key | None = Field(
        default=None, description="The option a repeated (for_each) question is about."
    )
    choice: Key | None = None
    choices: list[Key] | None = None
    number: float | None = Field(default=None, allow_inf_nan=False)
    unknown: bool = False

    @model_validator(mode="after")
    def _one_value(self) -> Self:
        given = [self.choice is not None, self.choices is not None, self.number is not None]
        if sum(given) + self.unknown != 1:
            raise ValueError("give exactly one of choice, choices, number or unknown")
        return self


class ResponseSubmission(RequestModel):
    definition_id: UUID
    answers: list[Answer] = Field(max_length=500)


class SurveyResponse(BaseModel):
    id: UUID
    definition_id: UUID
    survey_key: str
    version: int
    submitted_at: datetime
    answers: list[Answer]
