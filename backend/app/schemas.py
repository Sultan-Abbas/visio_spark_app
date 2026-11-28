from pydantic import BaseModel, ConfigDict


class SectionIn(BaseModel):
    name: str
    sort_order: int = 0


class SectionOut(SectionIn):
    model_config = ConfigDict(from_attributes=True)

    id: int


class LocationIn(BaseModel):
    section_id: int
    name: str
    building: str
    floor: str
    room_number: str | None = None
    teacher_name: str | None = None
    description: str | None = None
    latitude: float
    longitude: float
    indoor_steps: list[str] = []


class LocationOut(LocationIn):
    model_config = ConfigDict(from_attributes=True)

    id: int


class RoutePoint(BaseModel):
    lat: float
    lng: float


class RouteIn(BaseModel):
    start_name: str
    points: list[RoutePoint]
    source: str  # "gps" or "manual"


class RouteOut(RouteIn):
    model_config = ConfigDict(from_attributes=True)

    id: int
    location_id: int
