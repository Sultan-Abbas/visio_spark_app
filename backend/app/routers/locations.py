from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import require_admin
from app.database import get_db
from app.models import Location
from app.schemas import LocationIn, LocationOut

router = APIRouter(tags=["locations"])

# Reading stays open for the User App; writing is the admin's.
admin_only = [Depends(require_admin)]


@router.get("/locations", response_model=list[LocationOut])
async def list_locations(
    section_id: int | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
):
    """Every location, or just one section's. Matches `getLocations({sectionId})`."""
    statement = select(Location).order_by(Location.name)
    if section_id is not None:
        statement = statement.where(Location.section_id == section_id)
    result = await db.execute(statement)
    return result.scalars().all()


@router.get("/sections/{section_id}/locations", response_model=list[LocationOut])
async def list_locations_in_section(section_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Location).where(Location.section_id == section_id).order_by(Location.name)
    )
    return result.scalars().all()


@router.get("/locations/search", response_model=list[LocationOut])
async def search_locations(q: str, db: AsyncSession = Depends(get_db)):
    """Server-side search. The apps also search on the phone, so this is a convenience."""
    pattern = f"%{q}%"
    result = await db.execute(
        select(Location).where(
            or_(
                Location.name.ilike(pattern),
                Location.room_number.ilike(pattern),
                Location.teacher_name.ilike(pattern),
            )
        )
    )
    return result.scalars().all()


@router.get("/locations/{location_id}", response_model=LocationOut)
async def get_location(location_id: int, db: AsyncSession = Depends(get_db)):
    location = await db.get(Location, location_id)
    if location is None:
        raise HTTPException(status_code=404, detail="Location not found")
    return location


@router.post("/locations", response_model=LocationOut, status_code=201, dependencies=admin_only)
async def create_location(payload: LocationIn, db: AsyncSession = Depends(get_db)):
    location = Location(**payload.model_dump())
    db.add(location)
    await db.commit()
    await db.refresh(location)
    return location


@router.put("/locations/{location_id}", response_model=LocationOut, dependencies=admin_only)
async def update_location(location_id: int, payload: LocationIn, db: AsyncSession = Depends(get_db)):
    location = await db.get(Location, location_id)
    if location is None:
        raise HTTPException(status_code=404, detail="Location not found")
    for field, value in payload.model_dump().items():
        setattr(location, field, value)
    await db.commit()
    await db.refresh(location)
    return location


@router.delete("/locations/{location_id}", status_code=204, dependencies=admin_only)
async def delete_location(location_id: int, db: AsyncSession = Depends(get_db)):
    location = await db.get(Location, location_id)
    if location is None:
        raise HTTPException(status_code=404, detail="Location not found")
    await db.delete(location)
    await db.commit()
