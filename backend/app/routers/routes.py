from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import Location, Route
from app.schemas import RouteIn, RouteOut

router = APIRouter(tags=["routes"])


async def _get_route_or_404(location_id: int, db: AsyncSession) -> Route:
    result = await db.execute(select(Route).where(Route.location_id == location_id))
    route = result.scalar_one_or_none()
    if route is None:
        raise HTTPException(status_code=404, detail="Route not found")
    return route


@router.get("/locations/{location_id}/route", response_model=RouteOut)
async def get_route(location_id: int, db: AsyncSession = Depends(get_db)):
    return await _get_route_or_404(location_id, db)


@router.post("/locations/{location_id}/route", response_model=RouteOut, status_code=201)
async def create_route(location_id: int, payload: RouteIn, db: AsyncSession = Depends(get_db)):
    location = await db.get(Location, location_id)
    if location is None:
        raise HTTPException(status_code=404, detail="Location not found")

    existing = await db.execute(select(Route).where(Route.location_id == location_id))
    if existing.scalar_one_or_none() is not None:
        raise HTTPException(status_code=409, detail="Route already exists; use PUT to replace it")

    route = Route(
        location_id=location_id,
        start_name=payload.start_name,
        points=[p.model_dump() for p in payload.points],
        source=payload.source,
    )
    db.add(route)
    await db.commit()
    await db.refresh(route)
    return route


@router.put("/locations/{location_id}/route", response_model=RouteOut)
async def replace_route(location_id: int, payload: RouteIn, db: AsyncSession = Depends(get_db)):
    route = await _get_route_or_404(location_id, db)
    route.start_name = payload.start_name
    route.points = [p.model_dump() for p in payload.points]
    route.source = payload.source
    await db.commit()
    await db.refresh(route)
    return route


@router.delete("/locations/{location_id}/route", status_code=204)
async def delete_route(location_id: int, db: AsyncSession = Depends(get_db)):
    route = await _get_route_or_404(location_id, db)
    await db.delete(route)
    await db.commit()
