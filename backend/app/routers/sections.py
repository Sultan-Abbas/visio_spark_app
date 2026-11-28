from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import require_admin
from app.database import get_db
from app.models import Section
from app.schemas import SectionIn, SectionOut

router = APIRouter(tags=["sections"])

# Reading stays open for the User App; writing is the admin's.
admin_only = [Depends(require_admin)]


@router.get("/sections", response_model=list[SectionOut])
async def list_sections(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Section).order_by(Section.sort_order))
    return result.scalars().all()


@router.post("/sections", response_model=SectionOut, status_code=201, dependencies=admin_only)
async def create_section(payload: SectionIn, db: AsyncSession = Depends(get_db)):
    section = Section(**payload.model_dump())
    db.add(section)
    await db.commit()
    await db.refresh(section)
    return section


@router.put("/sections/{section_id}", response_model=SectionOut, dependencies=admin_only)
async def update_section(section_id: int, payload: SectionIn, db: AsyncSession = Depends(get_db)):
    section = await db.get(Section, section_id)
    if section is None:
        raise HTTPException(status_code=404, detail="Section not found")
    for field, value in payload.model_dump().items():
        setattr(section, field, value)
    await db.commit()
    await db.refresh(section)
    return section


@router.delete("/sections/{section_id}", status_code=204, dependencies=admin_only)
async def delete_section(section_id: int, db: AsyncSession = Depends(get_db)):
    """Deletes the section and, through the foreign key, its locations."""
    section = await db.get(Section, section_id)
    if section is None:
        raise HTTPException(status_code=404, detail="Section not found")
    await db.delete(section)
    await db.commit()
