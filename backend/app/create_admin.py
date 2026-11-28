"""Create an admin, or change an existing admin's password.

    python -m app.create_admin <username> <password>

Passwords are never stored, only their bcrypt hash.
"""

import asyncio
import sys

from sqlalchemy import select

from app.auth import hash_password
from app.database import Base, async_session, engine
from app.models import AdminUser


async def create_admin(username: str, password: str) -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    async with async_session() as db:
        result = await db.execute(
            select(AdminUser).where(AdminUser.username == username)
        )
        admin = result.scalar_one_or_none()

        if admin is None:
            db.add(AdminUser(username=username, password_hash=hash_password(password)))
            action = "Created"
        else:
            admin.password_hash = hash_password(password)
            action = "Updated the password for"

        await db.commit()
        print(f"{action} admin '{username}'.")


def main() -> None:
    if len(sys.argv) != 3:
        print(__doc__)
        raise SystemExit(1)

    username, password = sys.argv[1], sys.argv[2]
    if len(password) < 6:
        print("Use a password of at least 6 characters.")
        raise SystemExit(1)

    asyncio.run(create_admin(username, password))


if __name__ == "__main__":
    main()
