"""Consent rules: off by default, independent per purpose, tied to a document version."""

from http import HTTPStatus
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.consent import repository
from app.modules.consent.schemas import ConsentDocument, ConsentPurpose, ConsentResponse
from app.modules.profiles.schemas import Language

# Research consent needs an approved protocol and the enrollment process of
# Phase 2 (RESEARCH.md). Do not unlock it here before those gates have passed.
LOCKED_PURPOSES = frozenset({ConsentPurpose.RESEARCH})


async def list_consents(connection: Connection, locale: Language) -> list[ConsentResponse]:
    states = await repository.find_states(connection)
    documents = await repository.find_current_documents(connection)
    return [
        _to_response(purpose, states.get(purpose), documents, locale) for purpose in ConsentPurpose
    ]


async def grant(
    connection: Connection, purpose: ConsentPurpose, document_id: UUID, locale: Language
) -> ConsentResponse:
    documents = {
        row["id"]: row
        for row in await repository.find_current_documents(connection)
        if row["purpose"] == purpose
    }
    if purpose in LOCKED_PURPOSES or not documents:
        raise AppError(
            HTTPStatus.CONFLICT, "CONSENT_NOT_AVAILABLE", "This consent cannot be given yet."
        )
    if document_id not in documents:
        raise AppError(
            HTTPStatus.CONFLICT, "CONSENT_DOCUMENT_OUTDATED", "The consent text has changed."
        )

    state = await repository.lock_state(connection, purpose)
    accepted = None
    if state["granted"]:
        document = await repository.find_event_document(connection, state["last_event_id"])
        accepted = document["version"]
    # A repeated request does not add a second event.
    if accepted != documents[document_id]["version"]:
        await repository.record_change(connection, purpose, document_id, granted=True)
    return await _read(connection, purpose, locale)


async def withdraw(
    connection: Connection, purpose: ConsentPurpose, locale: Language
) -> ConsentResponse:
    """Always allowed, including for purposes that cannot be granted now."""
    state = await repository.lock_state(connection, purpose)
    if state["granted"]:
        document = await repository.find_event_document(connection, state["last_event_id"])
        await repository.record_change(connection, purpose, document["id"], granted=False)
    return await _read(connection, purpose, locale)


async def _read(
    connection: Connection, purpose: ConsentPurpose, locale: Language
) -> ConsentResponse:
    consents = await list_consents(connection, locale)
    return next(consent for consent in consents if consent.purpose == purpose)


def _to_response(
    purpose: ConsentPurpose,
    state: dict[str, Any] | None,
    documents: list[dict[str, Any]],
    locale: Language,
) -> ConsentResponse:
    granted = state is not None and state["granted"]
    available = None
    if purpose not in LOCKED_PURPOSES:
        available = next(
            (row for row in documents if row["purpose"] == purpose and row["locale"] == locale),
            None,
        )
    return ConsentResponse(
        purpose=purpose,
        granted=granted,
        granted_version=state["version"] if state and granted else None,
        changed_at=state["occurred_at"] if state else None,
        available_document=ConsentDocument.model_validate(available) if available else None,
    )
