from datetime import datetime
from enum import StrEnum
from uuid import UUID

from pydantic import BaseModel

from app.core.schemas import RequestModel
from app.modules.profiles.schemas import Language


class ConsentPurpose(StrEnum):
    RESEARCH = "research"
    SHARED_TRAINING = "shared_training"
    TELEMETRY = "telemetry"


class ConsentDocument(BaseModel):
    id: UUID
    version: int
    locale: Language
    body: str


class ConsentResponse(BaseModel):
    purpose: ConsentPurpose
    granted: bool
    granted_version: int | None
    """The document version that the current permission refers to."""
    changed_at: datetime | None
    available_document: ConsentDocument | None
    """The text that can be accepted now. Null while consent cannot be given."""


class ConsentListResponse(BaseModel):
    items: list[ConsentResponse]


class ConsentGrant(RequestModel):
    document_id: UUID
