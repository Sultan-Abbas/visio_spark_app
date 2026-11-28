"""Admin login: password hashing, tokens, and the guard for write endpoints."""

from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import settings
from app.database import get_db
from app.models import AdminUser

ALGORITHM = "HS256"

# auto_error=False so that, with require_auth off, a missing header is fine.
_bearer = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()


def check_password(password: str, password_hash: str) -> bool:
    try:
        return bcrypt.checkpw(password.encode(), password_hash.encode())
    except ValueError:
        # A hash that isn't bcrypt (hand-edited row) must not crash the login.
        return False


def create_token(username: str) -> str:
    expires = datetime.now(timezone.utc) + timedelta(hours=settings.token_hours)
    return jwt.encode(
        {"sub": username, "exp": expires}, settings.jwt_secret, algorithm=ALGORITHM
    )


def read_token(token: str) -> str | None:
    """The username in a valid, unexpired token, or None."""
    try:
        payload = jwt.decode(token, settings.jwt_secret, algorithms=[ALGORITHM])
    except jwt.PyJWTError:
        return None
    subject = payload.get("sub")
    return subject if isinstance(subject, str) else None


async def current_admin(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: AsyncSession = Depends(get_db),
) -> AdminUser:
    """The signed-in admin. Always needs a valid token, whatever the flag says."""
    if credentials is None:
        raise HTTPException(status_code=401, detail="Sign in to continue")

    username = read_token(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Your session has expired")

    result = await db.execute(select(AdminUser).where(AdminUser.username == username))
    admin = result.scalar_one_or_none()
    if admin is None:
        raise HTTPException(status_code=401, detail="This account no longer exists")
    return admin


async def require_admin(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: AsyncSession = Depends(get_db),
) -> AdminUser | None:
    """Guards the admin's write endpoints.

    While `REQUIRE_AUTH` is off this lets every request through, so the Admin
    App works before its login screen exists. Turn it on to enforce login.
    """
    if not settings.require_auth:
        return None

    if credentials is None:
        raise HTTPException(status_code=401, detail="Sign in to make changes")

    username = read_token(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Your session has expired")

    result = await db.execute(select(AdminUser).where(AdminUser.username == username))
    admin = result.scalar_one_or_none()
    if admin is None:
        raise HTTPException(status_code=401, detail="This account no longer exists")
    return admin
