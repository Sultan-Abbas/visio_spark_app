"""Idempotent sample data for the demo: 3 sections x 2 locations.

Run with: python -m app.seed
"""

import asyncio

from sqlalchemy import select

from app.database import Base, async_session, engine
from app.models import Location, Section

# Approximate COMSATS University Islamabad, Wah Campus coordinates, nudged per building.
SAMPLE_SECTIONS = [
    {
        "name": "Lecture Rooms",
        "sort_order": 1,
        "locations": [
            {
                "name": "Lecture Room 204",
                "building": "Academic Block A",
                "floor": "2nd floor",
                "room_number": "A-204",
                "description": "Next to the CS department office",
                "latitude": 33.7154,
                "longitude": 72.7571,
                "indoor_steps": [
                    "Enter Block A",
                    "Take the stairs to the 2nd floor",
                    "Turn left; Room A-204 is the third door",
                ],
            },
            {
                "name": "Lecture Room 110",
                "building": "Academic Block A",
                "floor": "1st floor",
                "room_number": "A-110",
                "description": "First room on the right past the main entrance",
                "latitude": 33.7153,
                "longitude": 72.7570,
                "indoor_steps": [
                    "Enter Block A",
                    "Room A-110 is the first door on the right",
                ],
            },
        ],
    },
    {
        "name": "Labs",
        "sort_order": 2,
        "locations": [
            {
                "name": "Networks Lab",
                "building": "Academic Block B",
                "floor": "Ground floor",
                "room_number": "B-G03",
                "description": "Networking and systems lab",
                "latitude": 33.7157,
                "longitude": 72.7574,
                "indoor_steps": [
                    "Enter Block B",
                    "Room B-G03 is at the end of the ground floor corridor",
                ],
            },
            {
                "name": "Software Engineering Lab",
                "building": "Academic Block B",
                "floor": "1st floor",
                "room_number": "B-105",
                "description": "SE and database lab",
                "latitude": 33.7158,
                "longitude": 72.7575,
                "indoor_steps": [
                    "Enter Block B",
                    "Take the stairs to the 1st floor",
                    "Room B-105 is the second door on the left",
                ],
            },
        ],
    },
    {
        "name": "Teachers' Offices",
        "sort_order": 3,
        "locations": [
            {
                "name": "Dr. Ahmed's Office",
                "building": "Faculty Block",
                "floor": "2nd floor",
                "room_number": "F-201",
                "teacher_name": "Dr. Ahmed",
                "latitude": 33.7150,
                "longitude": 72.7567,
                "indoor_steps": [
                    "Enter the Faculty Block",
                    "Take the stairs to the 2nd floor",
                    "Room F-201 is directly ahead",
                ],
            },
            {
                "name": "Dr. Khan's Office",
                "building": "Faculty Block",
                "floor": "2nd floor",
                "room_number": "F-205",
                "teacher_name": "Dr. Khan",
                "latitude": 33.7150,
                "longitude": 72.7568,
                "indoor_steps": [
                    "Enter the Faculty Block",
                    "Take the stairs to the 2nd floor",
                    "Room F-205 is the last door on the right",
                ],
            },
        ],
    },
]


async def seed() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    async with async_session() as db:
        existing = await db.execute(select(Section))
        if existing.scalars().first() is not None:
            print("Sections already exist, skipping seed.")
            return

        for section_data in SAMPLE_SECTIONS:
            locations_data = section_data.pop("locations")
            section = Section(**section_data)
            db.add(section)
            await db.flush()  # get section.id

            for location_data in locations_data:
                db.add(Location(section_id=section.id, **location_data))

        await db.commit()
        print("Seeded 3 sections x 2 locations.")


if __name__ == "__main__":
    asyncio.run(seed())
