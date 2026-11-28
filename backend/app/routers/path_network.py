from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import require_admin
from app.database import get_db
from app.models import PathEdge, PathNode
from app.schemas import PathEdgeIn, PathEdgeOut, PathNetworkOut, PathNodeIn, PathNodeOut

router = APIRouter(tags=["path network"])

# Reading stays open for the User App; writing is the admin's.
admin_only = [Depends(require_admin)]


@router.get("/path-network", response_model=PathNetworkOut)
async def get_path_network(db: AsyncSession = Depends(get_db)):
    """Every waypoint and walkway in one call; the apps find the route from this."""
    nodes = (await db.execute(select(PathNode))).scalars().all()
    edges = (await db.execute(select(PathEdge))).scalars().all()
    return PathNetworkOut(
        nodes=[PathNodeOut.model_validate(n) for n in nodes],
        edges=[PathEdgeOut.model_validate(e) for e in edges],
    )


@router.post("/path-nodes", response_model=PathNodeOut, status_code=201, dependencies=admin_only)
async def create_node(payload: PathNodeIn, db: AsyncSession = Depends(get_db)):
    node = PathNode(**payload.model_dump())
    db.add(node)
    await db.commit()
    await db.refresh(node)
    return node


@router.put("/path-nodes/{node_id}", response_model=PathNodeOut, dependencies=admin_only)
async def update_node(node_id: int, payload: PathNodeIn, db: AsyncSession = Depends(get_db)):
    node = await db.get(PathNode, node_id)
    if node is None:
        raise HTTPException(status_code=404, detail="Path node not found")
    for field, value in payload.model_dump().items():
        setattr(node, field, value)
    await db.commit()
    await db.refresh(node)
    return node


@router.delete("/path-nodes/{node_id}", status_code=204, dependencies=admin_only)
async def delete_node(node_id: int, db: AsyncSession = Depends(get_db)):
    """Also drops the walkways touching it and unlinks locations that ended here."""
    node = await db.get(PathNode, node_id)
    if node is None:
        raise HTTPException(status_code=404, detail="Path node not found")
    await db.delete(node)
    await db.commit()


@router.post("/path-edges", response_model=PathEdgeOut, status_code=201, dependencies=admin_only)
async def create_edge(payload: PathEdgeIn, db: AsyncSession = Depends(get_db)):
    """Walkways are two-way, so an already-connected pair returns the existing edge."""
    if payload.from_node_id == payload.to_node_id:
        raise HTTPException(status_code=400, detail="A walkway needs two different waypoints")

    for node_id in (payload.from_node_id, payload.to_node_id):
        if await db.get(PathNode, node_id) is None:
            raise HTTPException(status_code=404, detail=f"Path node {node_id} not found")

    existing = await db.execute(
        select(PathEdge).where(
            or_(
                (PathEdge.from_node_id == payload.from_node_id)
                & (PathEdge.to_node_id == payload.to_node_id),
                (PathEdge.from_node_id == payload.to_node_id)
                & (PathEdge.to_node_id == payload.from_node_id),
            )
        )
    )
    already_there = existing.scalar_one_or_none()
    if already_there is not None:
        return already_there

    edge = PathEdge(**payload.model_dump())
    db.add(edge)
    await db.commit()
    await db.refresh(edge)
    return edge


@router.delete("/path-edges/{edge_id}", status_code=204, dependencies=admin_only)
async def delete_edge(edge_id: int, db: AsyncSession = Depends(get_db)):
    edge = await db.get(PathEdge, edge_id)
    if edge is None:
        raise HTTPException(status_code=404, detail="Walkway not found")
    await db.delete(edge)
    await db.commit()
