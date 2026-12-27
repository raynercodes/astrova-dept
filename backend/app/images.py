"""Uploaded product photos.

A file is never trusted because of its name or type header. Pillow has to decode
it, and we save a fresh copy, which also strips hidden data such as GPS location.
"""
import re
import uuid
from io import BytesIO
from pathlib import Path
from typing import Protocol

from PIL import Image, ImageOps, UnidentifiedImageError

from app.errors import InvalidInputError

MAX_IMAGES = 24  # per product, across all its colors
MAX_BYTES = 5 * 1024 * 1024
MAX_PIXELS = 40_000_000  # a tiny file can unpack into a huge image
_NAME = re.compile(r"[0-9a-f]{32}\.webp")


def process_image(raw: bytes) -> bytes:
    """Check an upload and return it as a clean WebP, at most 1600px on a side."""
    if len(raw) > MAX_BYTES:
        raise InvalidInputError("Each photo must be 5 MB or smaller.")
    try:
        with Image.open(BytesIO(raw)) as source:
            if source.format not in {"JPEG", "PNG", "WEBP"}:
                raise InvalidInputError("Photos must be JPG, PNG or WebP.")
            if source.width * source.height > MAX_PIXELS:
                raise InvalidInputError("That photo's dimensions are too large.")
            image = ImageOps.exif_transpose(source)  # keep phone photos upright
            image = image.convert("RGBA" if image.has_transparency_data else "RGB")
    except (UnidentifiedImageError, OSError) as exc:
        raise InvalidInputError("One of those files isn't a readable photo.") from exc
    image.thumbnail((1600, 1600))
    out = BytesIO()
    image.save(out, "WEBP", quality=85)
    return out.getvalue()


class ImageStore(Protocol):
    """S3 will implement these three methods when we move to AWS."""

    def save(self, data: bytes) -> str: ...

    def path(self, name: str) -> Path | None: ...

    def delete(self, name: str) -> None: ...


class LocalImageStore:
    def __init__(self, folder: Path) -> None:
        self._folder = folder

    def save(self, data: bytes) -> str:
        self._folder.mkdir(parents=True, exist_ok=True)
        name = f"{uuid.uuid4().hex}.webp"  # our name, never the uploader's
        (self._folder / name).write_bytes(data)
        return name

    def path(self, name: str) -> Path | None:
        # Only names we could have generated, so "../" tricks can't reach other files
        if not _NAME.fullmatch(name):
            return None
        file = self._folder / name
        return file if file.is_file() else None

    def delete(self, name: str) -> None:
        file = self.path(name)
        if file:
            file.unlink(missing_ok=True)
