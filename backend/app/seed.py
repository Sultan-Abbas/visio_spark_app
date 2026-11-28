"""Sample data for the demo: 3 sections x 2 locations on one path network.

Run with: python -m app.seed
Safe to run twice; it stops if sections already exist.
"""

import asyncio

from sqlalchemy import select

from app.database import Base, async_session, engine
from app.models import Location, PathEdge, PathNode, Section

# COMSATS University Islamabad, Wah Campus. Centre: 33.744049, 72.786442.
# Waypoints run from the Main Gate along the campus road, then branch to each block.
NODES = [
    ("gate", 33.743100, 72.785600, "Main Gate"),
    ("road1", 33.743600, 72.786000, "Road junction"),
    ("road2", 33.744049, 72.786442, "Campus centre"),
    ("blockA", 33.744500, 72.786900, "Academic Block A entrance"),
    ("blockB", 33.744300, 72.787300, "Academic Block B entrance"),
    ("faculty", 33.743800, 72.787000, "Faculty Block entrance"),
]

EDGES = [
    ("gate", "road1"),
    ("road1", "road2"),
    ("road2", "blockA"),
    ("road2", "blockB"),
    ("road2", "faculty"),
]

SECTIONS = [
    {
        "name": "Lecture Rooms",
        "color": "#1E88E5",
        "icon": "school",
        "sort_order": 1,
        "locations": [
            {
                "name": "Lecture Room 204",
                "building": "Academic Block A",
                "floor": "2nd floor",
                "room_number": "A-204",
                "description": "Next to the CS department office",
                "lat": 33.744520,
                "lng": 72.786950,
                "indoor_steps": [
                    "Enter Block A",
                    "Take the stairs to the 2nd floor",
                    "Turn left; Room A-204 is the third door",
                ],
                "node": "blockA",
            },
            {
                "name": "Lecture Room 110",
                "building": "Academic Block A",
                "floor": "1st floor",
                "room_number": "A-110",
                "description": "First room on the right past the main entrance",
                "lat": 33.744480,
                "lng": 72.786880,
                "indoor_steps": [
                    "Enter Block A",
                    "Room A-110 is the first door on the right",
                ],
                "node": "blockA",
            },
        ],
    },
    {
        "name": "Labs",
        "color": "#43A047",
        "icon": "science",
        "sort_order": 2,
        "locations": [
            {
                "name": "Networks Lab",
                "building": "Academic Block B",
                "floor": "Ground floor",
                "room_number": "B-G03",
                "description": "Networking and systems lab",
                "lat": 33.744320,
                "lng": 72.787340,
                "indoor_steps": [
                    "Enter Block B",
                    "Room B-G03 is at the end of the ground floor corridor",
                ],
                "node": "blockB",
            },
            {
                "name": "Software Engineering Lab",
                "building": "Academic Block B",
                "floor": "1st floor",
                "room_number": "B-105",
                "description": "Software engineering and database lab",
                "lat": 33.744280,
                "lng": 72.787280,
                "indoor_steps": [
                    "Enter Block B",
                    "Take the stairs to the 1st floor",
                    "Room B-105 is the second door on the left",
                ],
                "node": "blockB",
            },
        ],
    },
    {
        "name": "Teachers' Offices",
        "color": "#FB8C00",
        "icon": "person",
        "sort_order": 3,
        "locations": [
            {
                "name": "Dr. Ahmed's Office",
                "building": "Faculty Block",
                "floor": "2nd floor",
                "room_number": "F-201",
                "teacher_name": "Dr. Ahmed",
                "lat": 33.743820,
                "lng": 72.787030,
                "indoor_steps": [
                    "Enter the Faculty Block",
                    "Take the stairs to the 2nd floor",
                    "Room F-201 is directly ahead",
                ],
                "node": "faculty",
            },
            {
                "name": "Dr. Khan's Office",
                "building": "Faculty Block",
                "floor": "2nd floor",
                "room_number": "F-205",
                "teacher_name": "Dr. Khan",
                "lat": 33.743780,
                "lng": 72.786980,
                "indoor_steps": [
                    "Enter the Faculty Block",
                    "Take the stairs to the 2nd floor",
                    "Room F-205 is the last door on the right",
                ],
                "node": "faculty",
            },
        ],
    },
]


async def seed() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    async with async_session() as db:
        if (await db.execute(select(Section))).scalars().first() is not None:
            print("Sections already exist, skipping seed.")
            return

        node_ids: dict[str, int] = {}
        for key, lat, lng, label in NODES:
            node = PathNode(lat=lat, lng=lng, label=label)
            db.add(node)
            await db.flush()
            node_ids[key] = node.id

        for from_key, to_key in EDGES:
            db.add(PathEdge(from_node_id=node_ids[from_key], to_node_id=node_ids[to_key]))

        for section_data in SECTIONS:
            locations = section_data.pop("locations")
            section = Section(**section_data)
            db.add(section)
            await db.flush()

            for location_data in locations:
                node_key = location_data.pop("node")
                db.add(
                    Location(
                        section_id=section.id,
                        linked_node_id=node_ids[node_key],
                        **location_data,
                    )
                )

        await db.commit()
        print(
            f"Seeded {len(SECTIONS)} sections x 2 locations, "
            f"{len(NODES)} waypoints and {len(EDGES)} walkways."
        )


if __name__ == "__main__":
    asyncio.run(seed())
