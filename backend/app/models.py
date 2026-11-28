from sqlalchemy import JSON, ForeignKey, Index, Numeric, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Section(Base):
    __tablename__ = "sections"

    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(120), unique=True, nullable=False)
    color: Mapped[str] = mapped_column(String(10), default="#1E88E5", nullable=False)
    icon: Mapped[str] = mapped_column(String(40), default="place", nullable=False)
    sort_order: Mapped[int] = mapped_column(default=0, nullable=False)

    locations: Mapped[list["Location"]] = relationship(
        back_populates="section", cascade="all, delete-orphan"
    )


class AdminUser(Base):
    __tablename__ = "admin_users"

    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(60), unique=True, nullable=False)
    # bcrypt hash; the plain password is never stored.
    password_hash: Mapped[str] = mapped_column(String(100), nullable=False)


class PathNode(Base):
    __tablename__ = "path_nodes"

    id: Mapped[int] = mapped_column(primary_key=True)
    lat: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    lng: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    label: Mapped[str] = mapped_column(String(120), default="", nullable=False)


class PathEdge(Base):
    __tablename__ = "path_edges"
    __table_args__ = (
        UniqueConstraint("from_node_id", "to_node_id", name="uq_path_edges_pair"),
        Index("ix_path_edges_from_node_id", "from_node_id"),
        Index("ix_path_edges_to_node_id", "to_node_id"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    from_node_id: Mapped[int] = mapped_column(
        ForeignKey("path_nodes.id", ondelete="CASCADE"), nullable=False
    )
    to_node_id: Mapped[int] = mapped_column(
        ForeignKey("path_nodes.id", ondelete="CASCADE"), nullable=False
    )


class Location(Base):
    __tablename__ = "locations"
    __table_args__ = (
        Index("ix_locations_section_id", "section_id"),
        Index("ix_locations_linked_node_id", "linked_node_id"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    section_id: Mapped[int] = mapped_column(
        ForeignKey("sections.id", ondelete="CASCADE"), nullable=False
    )
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    building: Mapped[str] = mapped_column(String(120), default="", nullable=False)
    floor: Mapped[str] = mapped_column(String(60), default="", nullable=False)
    room_number: Mapped[str] = mapped_column(String(60), default="", nullable=False)
    teacher_name: Mapped[str] = mapped_column(String(120), default="", nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    lat: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    lng: Mapped[float] = mapped_column(Numeric(9, 6), nullable=False)
    indoor_steps: Mapped[list[str]] = mapped_column(JSON, default=list, nullable=False)
    linked_node_id: Mapped[int | None] = mapped_column(
        ForeignKey("path_nodes.id", ondelete="SET NULL")
    )

    section: Mapped["Section"] = relationship(back_populates="locations")
