"""What rotates on the right side of the home page."""
import json
import logging
import sqlite3
from collections.abc import Callable
from contextlib import closing
from pathlib import Path
from typing import Literal, Protocol

from fastapi import APIRouter, Depends, Request, Response
from fastapi.responses import FileResponse
from pydantic import BaseModel, ConfigDict, Field
from starlette.concurrency import run_in_threadpool
from starlette.datastructures import UploadFile

from app.errors import InvalidInputError, NotFoundError, ServiceUnavailableError
from app.images import MAX_BYTES, ImageStore, process_image
from app.products import ProductStore

logger = logging.getLogger("astrova")
MAX_HERO_IMAGES = 8
MAX_REQUEST = MAX_HERO_IMAGES * MAX_BYTES + 64 * 1024
Source = Literal["default", "collection", "custom"]


class HeroChoice(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    source: Source
    collection: str = Field(default="", max_length=80)


class HeroSettings(HeroChoice):
    images: list[str] = []  # custom uploads, kept even while another source is showing


class Slide(BaseModel):
    name: str  # image file name
    alt: str


class HeroStore(Protocol):
    def get(self) -> HeroSettings: ...

    def save(self, settings: HeroSettings) -> None: ...


class SqliteHeroStore:
    def __init__(self, path: Path) -> None:
        self._path = path

    def get(self) -> HeroSettings:
        with closing(self._connect()) as db:
            row = db.execute("SELECT data FROM hero WHERE id = 1").fetchone()
        return HeroSettings(**json.loads(row[0])) if row else HeroSettings(source="default")

    def save(self, settings: HeroSettings) -> None:
        with closing(self._connect()) as db, db:
            db.execute("INSERT OR REPLACE INTO hero (id, data) VALUES (1, ?)", (settings.model_dump_json(),))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute("CREATE TABLE IF NOT EXISTS hero (id INTEGER PRIMARY KEY, data TEXT NOT NULL)")
        return db


def hero_router(
    hero: HeroStore | None,
    products: ProductStore | None,
    images: ImageStore | None,
    require_admin: Callable[..., None],
) -> APIRouter:
    router = APIRouter()

    def stores() -> tuple[HeroStore, ProductStore, ImageStore]:
        if hero is None or products is None or images is None:
            raise ServiceUnavailableError("The catalog isn't open yet.")
        return hero, products, images

    @router.get("/hero")
    def slides() -> list[Slide]:
        """An empty list tells the site to show its built-in mock ups."""
        store, catalog, _ = stores()
        settings = store.get()
        if settings.source == "custom":
            return [Slide(name=n, alt=f"ASTROVA featured design {i}") for i, n in enumerate(settings.images, 1)]
        if settings.source == "collection":
            # The first photo of each product in it, newest first
            return [
                Slide(name=p.images[0], alt=p.name)
                for p in catalog.all() if p.collection == settings.collection and p.images
            ][:MAX_HERO_IMAGES]
        return []

    # Hero photos have their own address, so only files on the hero list are served here
    @router.get("/hero/images/{name}")
    def hero_image(name: str) -> FileResponse:
        store, _, files = stores()
        file = files.path(name) if name in store.get().images else None
        if file is None:
            raise NotFoundError("No such image.")
        return FileResponse(file, media_type="image/webp", headers={"X-Content-Type-Options": "nosniff"})

    @router.get("/admin/hero", dependencies=[Depends(require_admin)])
    def get_settings(response: Response) -> HeroSettings:
        response.headers["Cache-Control"] = "no-store"
        return stores()[0].get()

    @router.put("/admin/hero", dependencies=[Depends(require_admin)])
    def choose(choice: HeroChoice) -> HeroSettings:
        store, catalog, _ = stores()
        settings = store.get()
        if choice.source == "collection" and choice.collection not in catalog.collections():
            raise InvalidInputError("Pick one of your collections.")
        if choice.source == "custom" and not settings.images:
            raise InvalidInputError("Upload a mock up first.")
        saved = settings.model_copy(update=choice.model_dump())
        store.save(saved)
        logger.info("hero source: %s", saved.source)
        return saved

    @router.post("/admin/hero/images", status_code=201, dependencies=[Depends(require_admin)])
    async def upload(request: Request) -> HeroSettings:
        store, _, files = stores()
        length = request.headers.get("content-length", "")
        if not length.isdigit() or int(length) > MAX_REQUEST:
            raise InvalidInputError("That upload is too large.")
        async with request.form(max_files=MAX_HERO_IMAGES, max_fields=2) as form:
            uploads = [f for f in form.getlist("images") if isinstance(f, UploadFile)]
            raw = [await f.read(MAX_BYTES + 1) for f in uploads]
        if not raw:
            raise InvalidInputError("Add at least one photo.")
        settings = await run_in_threadpool(store.get)
        if len(settings.images) + len(raw) > MAX_HERO_IMAGES:
            raise InvalidInputError(f"Up to {MAX_HERO_IMAGES} mock ups.")
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [files.save(item) for item in clean]
        saved = settings.model_copy(update={"images": [*settings.images, *names]})
        try:
            await run_in_threadpool(store.save, saved)
        except Exception:
            for name in names:
                files.delete(name)
            raise
        return saved

    @router.delete("/admin/hero/images/{name}", dependencies=[Depends(require_admin)])
    def remove(name: str) -> HeroSettings:
        store, _, files = stores()
        settings = store.get()
        if name not in settings.images:
            raise NotFoundError("No such image.")
        remaining = [n for n in settings.images if n != name]
        update: dict[str, object] = {"images": remaining}
        if not remaining and settings.source == "custom":
            update["source"] = "default"  # never leave the home page with nothing to show
        saved = settings.model_copy(update=update)
        store.save(saved)
        files.delete(name)
        return saved

    return router
