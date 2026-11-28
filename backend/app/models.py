from sqlalchemy import JSON, ForeignKey, Index, Numeric, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Section(Base):
    __tablename__ = "sections"

    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(120), unique=True, nullable=False)
    sort_order: Mapped[int] = mapped_column(default=0, nullable=False)

    locations: Mapped[list["Location"]] = relationship(
        back_populates="section", cascade="all, delete-orphan"
    )


class Location(Base):
    __tablename__ = "locations"
    __table_args__ = (Index("ix_locations_section_id", "section_id"),)

    id: Mapped[int] = mapped_column(primary_key=True)
    section_id: Mapped[int] = mapped_column(ForeignKey("sections.id", ondelete="CASCADE"), nullable=False)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    building: Mapped[str] = mapped_column(String(120), nullable=False)
    floor: Mapped[str] = mapped_column(String(60), nullable=False)
    room_number: Mapped[str | None] = mapped_column(String(60))
    teacher_name: Mapped[str | None] = mapped_column(String(120))
    description: Mapped[str | None] = mapped_column(Text)
    latitude: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    longitude: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    indoor_steps: Mapped[list[str]] = mapped_column(JSON, default=list, nullable=False)

    section: Mapped["Section"] = relationship(back_populates="locations")
    route: Mapped["Route | None"] = relationship(
        back_populates="location", cascade="all, delete-orphan", uselist=False
    )


class Route(Base):
    __tablename__ = "routes"
    __table_args__ = (Index("ix_routes_location_id", "location_id"),)

    id: Mapped[int] = mapped_column(primary_key=True)
    location_id: Mapped[int] = mapped_column(
        ForeignKey("locations.id", ondelete="CASCADE"), unique=True, nullable=False
    )
    start_name: Mapped[str] = mapped_column(String(120), nullable=False)
    points: Mapped[list[dict]] = mapped_column(JSON, default=list, nullable=False)
    source: Mapped[str] = mapped_column(String(10), nullable=False)

    location: Mapped["Location"] = relationship(back_populates="route")
