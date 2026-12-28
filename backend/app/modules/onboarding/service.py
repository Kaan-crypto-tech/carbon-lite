from http import HTTPStatus
from typing import Any

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.onboarding import repository
from app.modules.onboarding.rules import problems
from app.modules.onboarding.schemas import (
    Answer,
    ResponseSubmission,
    SurveyDefinition,
    SurveyResponse,
)

SURVEY_KEY = "onboarding"


def _definition(row: dict[str, Any]) -> SurveyDefinition:
    return SurveyDefinition(id=row["id"], published_at=row["published_at"], **row["definition"])


async def current_definition(connection: Connection) -> SurveyDefinition:
    row = await repository.latest_definition(connection, SURVEY_KEY)
    if row is None:
        raise AppError(HTTPStatus.NOT_FOUND, "NOT_FOUND", "No survey is published.")
    return _definition(row)


def _stored(answer: Answer) -> dict[str, Any]:
    value = answer.model_dump(exclude={"question_key", "item"}, exclude_none=True)
    if not answer.unknown:
        value.pop("unknown")
    return {"question_key": answer.question_key, "item": answer.item or "", "answer": value}


async def submit(connection: Connection, submission: ResponseSubmission) -> SurveyResponse:
    """Store complete, valid answers to the current version as the new current answers."""
    survey = await current_definition(connection)
    if submission.definition_id != survey.id:
        raise AppError(
            HTTPStatus.CONFLICT,
            "SURVEY_DEFINITION_OUTDATED",
            "A newer version of the survey is available.",
            details={"current_definition_id": str(survey.id)},
        )
    if found := problems(survey, submission.answers):
        raise AppError(
            HTTPStatus.UNPROCESSABLE_ENTITY,
            "VALIDATION_ERROR",
            "Some answers are invalid.",
            details={
                "fields": [
                    {"path": ["body", "answers", p.question_key, p.item or ""], "code": p.code}
                    for p in found
                ]
            },
        )
    row = await repository.insert_response(
        connection, survey.id, [_stored(a) for a in submission.answers]
    )
    return SurveyResponse(
        id=row["id"],
        definition_id=survey.id,
        survey_key=survey.survey_key,
        version=survey.version,
        submitted_at=row["submitted_at"],
        answers=submission.answers,
    )


async def current_response(connection: Connection) -> SurveyResponse:
    row = await repository.latest_response(connection, SURVEY_KEY)
    if row is None:
        raise AppError(HTTPStatus.NOT_FOUND, "NOT_FOUND", "No answers have been submitted.")
    stored = await repository.answers(connection, row["id"])
    return SurveyResponse(
        id=row["id"],
        definition_id=row["definition_id"],
        survey_key=SURVEY_KEY,
        version=row["version"],
        submitted_at=row["submitted_at"],
        answers=[
            Answer(question_key=a["question_key"], item=a["item"] or None, **a["answer"])
            for a in sorted(stored, key=lambda a: (a["question_key"], a["item"]))
        ],
    )
