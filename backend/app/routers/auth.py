from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import check_password, create_token, current_admin
from app.config import settings
from app.database import get_db
from app.models import AdminUser
from app.schemas import AdminOut, LoginIn, TokenOut

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/login", response_model=TokenOut)
async def login(payload: LoginIn, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(AdminUser).where(AdminUser.username == payload.username)
    )
    admin = result.scalar_one_or_none()

    # The same message either way, so the reply can't be used to work out
    # which usernames exist.
    if admin is None or not check_password(payload.password, admin.password_hash):
        raise HTTPException(status_code=401, detail="Wrong username or password")

    return TokenOut(access_token=create_token(admin.username), username=admin.username)


@router.get("/me", response_model=AdminOut)
async def me(admin: AdminUser = Depends(current_admin)):
    """Checks the saved token is still good, so the app can skip its login screen."""
    return admin


@router.get("/status")
async def status():
    """Lets the Admin App know whether signing in is currently enforced."""
    return {"require_auth": settings.require_auth}
