from typing import List

from utils.typing import BaseModelConfigured, DocumentSettings
from pydantic import Field


class Symptoms(BaseModelConfigured):
    symptoms: List[str] = Field(default_factory=list, title="List of symptoms")
