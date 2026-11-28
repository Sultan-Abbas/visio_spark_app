from typing import Annotated

from pydantic import BaseModel, BeforeValidator, ConfigDict

# The apps model every id as a Dart String, so ids go over the wire as strings.
# Ids coming in may be "3" or 3; both become an int for the database.
Id = Annotated[int, BeforeValidator(lambda v: int(v))]


class Out(BaseModel):
    """Reads ORM objects and renders their integer ids as strings."""

    model_config = ConfigDict(from_attributes=True, coerce_numbers_to_str=True)


class LoginIn(BaseModel):
    username: str
    password: str


class TokenOut(BaseModel):
    """Send this back as `Authorization: Bearer <access_token>`."""

    access_token: str
    token_type: str = "bearer"
    username: str


class AdminOut(Out):
    id: str
    username: str


class SectionIn(BaseModel):
    name: str
    color: str = "#1E88E5"
    icon: str = "place"
    sort_order: int = 0


class SectionOut(Out):
    id: str
    name: str
    color: str
    icon: str
    sort_order: int


class LocationIn(BaseModel):
    section_id: Id
    name: str
    building: str = ""
    floor: str = ""
    room_number: str = ""
    teacher_name: str = ""
    description: str = ""
    lat: float
    lng: float
    indoor_steps: list[str] = []
    linked_node_id: Id | None = None


class LocationOut(Out):
    id: str
    section_id: str
    name: str
    building: str
    floor: str
    room_number: str
    teacher_name: str
    description: str
    lat: float
    lng: float
    indoor_steps: list[str]
    linked_node_id: str | None


class PathNodeIn(BaseModel):
    lat: float
    lng: float
    label: str = ""


class PathNodeOut(Out):
    id: str
    lat: float
    lng: float
    label: str


class PathEdgeIn(BaseModel):
    from_node_id: Id
    to_node_id: Id


class PathEdgeOut(Out):
    id: str
    from_node_id: str
    to_node_id: str


class PathNetworkOut(BaseModel):
    """Every waypoint and walkway in one call, as `getPathNetwork()` expects."""

    nodes: list[PathNodeOut]
    edges: list[PathEdgeOut]
