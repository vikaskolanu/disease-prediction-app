"""Helper class for Pydantic models."""

from datetime import timedelta

from pydantic import AliasGenerator, BaseModel, ConfigDict
from pydantic.alias_generators import to_camel


class BaseModelConfigured(BaseModel):
    """Base class for all Pydantic models.

    This is a workaround until this issue is resolved in Pydantic:
    https://github.com/pydantic/pydantic/issues/8379
    """

    model_config = ConfigDict(
        alias_generator=AliasGenerator(alias=to_camel),
        populate_by_name=True,
        use_enum_values=True,
        extra="ignore",
    )

    def model_dump(self, **kwargs):
        kwargs.setdefault("by_alias", True)
        kwargs.setdefault("exclude_none", True)
        return super().model_dump(**kwargs)


class DocumentSettings:
    use_cache = True
    cache_expiration_time = timedelta(seconds=60)
