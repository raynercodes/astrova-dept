"""The product catalog: what a product is, and where the list is kept."""
import json
import sqlite3
import uuid
from contextlib import closing
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path
from typing import Literal, Protocol

from pydantic import BaseModel, ConfigDict, Field, field_validator

Department = Literal["men", "women", "unisex"]
Category = Literal["t-shirts", "hoodies-jackets", "pants", "shorts"]


class ProductInput(BaseModel):
    """What the admin types in. Anything outside these limits is rejected."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    name: str = Field(min_length=1, max_length=120)
    department: Department
    category: Category
    # Decimal, never float: money must not pick up rounding errors
    price: Decimal = Field(gt=0, le=100_000, decimal_places=2)
    sizes: list[str] = Field(min_length=1, max_length=20)
    colors: list[str] = Field(min_length=1, max_length=20)
    collection: str = Field(default="", max_length=80)

    @field_validator("sizes", "colors")
    @classmethod
    def tidy(cls, values: list[str]) -> list[str]:
        """Drop blanks and repeats, keeping the order they were typed in."""
        cleaned = list(dict.fromkeys(v.strip() for v in values if v.strip()))
        if not cleaned or any(len(v) > 30 for v in cleaned):
            raise ValueError("Each entry needs 1 to 30 characters.")
        return cleaned


class Product(BaseModel):
    id: str
    name: str
    department: Department
    category: Category
    price_cents: int
    sizes: list[str]
    colors: list[str]
    collection: str
    images: list[str]  # file names; the API serves them at /products/images/{name}
    created_at: str


def new_product(data: ProductInput, images: list[str]) -> Product:
    return Product(
        id=uuid.uuid4().hex,
        price_cents=int(data.price * 100),
        images=images,
        created_at=datetime.now(timezone.utc).isoformat(),
        **data.model_dump(exclude={"price"}),
    )


class ProductStore(Protocol):
    def add(self, product: Product) -> None: ...

    def all(self) -> list[Product]:
        """Newest first."""
        ...

    def delete(self, product_id: str) -> Product | None:
        """Remove a product and return it, or None if it wasn't there."""
        ...


class SqliteProductStore:
    """Local development store. DynamoDB will implement the same three methods."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def add(self, product: Product) -> None:
        with closing(self._connect()) as db, db:
            db.execute(
                "INSERT INTO products (id, created_at, data) VALUES (?, ?, ?)",
                (product.id, product.created_at, product.model_dump_json()),
            )

    def all(self) -> list[Product]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT data FROM products ORDER BY created_at DESC").fetchall()
        return [Product(**json.loads(row[0])) for row in rows]

    def delete(self, product_id: str) -> Product | None:
        with closing(self._connect()) as db, db:
            row = db.execute("SELECT data FROM products WHERE id = ?", (product_id,)).fetchone()
            if row is None:
                return None
            db.execute("DELETE FROM products WHERE id = ?", (product_id,))
        return Product(**json.loads(row[0]))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS products ("
            "id TEXT PRIMARY KEY, created_at TEXT NOT NULL, data TEXT NOT NULL)"
        )
        return db
