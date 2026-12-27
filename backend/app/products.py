"""The product catalog: what a product is, and where the list is kept."""
import json
import sqlite3
import uuid
from contextlib import closing
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path
from typing import Literal, Protocol

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.errors import InvalidInputError

Department = Literal["men", "women", "unisex"]
Category = Literal["t-shirts", "hoodies-jackets", "pants", "shorts"]


MAX_STOCK = 100_000


class Variant(BaseModel):
    """How many of one size and color are on the shelf."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    size: str
    color: str
    quantity: int = Field(ge=0, le=MAX_STOCK)


class ProductDetails(BaseModel):
    """What the admin types in. Anything outside these limits is rejected."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    name: str = Field(min_length=1, max_length=120)
    # Decimal, never float: money must not pick up rounding errors
    price: Decimal = Field(gt=0, le=100_000, decimal_places=2)
    sizes: list[str] = Field(min_length=1, max_length=20)
    colors: list[str] = Field(min_length=1, max_length=20)

    @field_validator("sizes", "colors")
    @classmethod
    def tidy(cls, values: list[str]) -> list[str]:
        """Drop blanks and repeats, keeping the order they were typed in."""
        cleaned = list(dict.fromkeys(v.strip() for v in values if v.strip()))
        if not cleaned or any(len(v) > 30 for v in cleaned):
            raise ValueError("Each entry needs 1 to 30 characters.")
        return cleaned


class ProductInput(ProductDetails):
    """A brand new product."""

    department: Department
    category: Category
    collection: str = Field(default="", max_length=80)
    stock: int = Field(default=0, ge=0, le=MAX_STOCK)  # starting count for every size and color


class ProductUpdate(ProductDetails):
    """What can be edited later. Anything left out of `inventory` counts as zero."""

    inventory: list[Variant] = Field(max_length=400)


class CollectionName(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    name: str = Field(min_length=1, max_length=80)


class CollectionRename(CollectionName):
    new_name: str = Field(min_length=1, max_length=80)


class CollectionChoice(BaseModel):
    """Which collection a product is in. Empty takes it out of its collection."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    collection: str = Field(max_length=80)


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
    image_colors: list[str] = []  # same order as images; "" is a photo for any color

    @model_validator(mode="after")
    def one_color_per_image(self) -> "Product":
        # Products saved before photos had colors get "" for each one
        self.image_colors = (self.image_colors + [""] * len(self.images))[: len(self.images)]
        return self
    created_at: str
    inventory: list[Variant] = []

    def stock_of(self, size: str, color: str) -> int:
        return next((v.quantity for v in self.inventory if v.size == size and v.color == color), 0)


def stock_grid(sizes: list[str], colors: list[str], counts: dict[tuple[str, str], int]) -> list[Variant]:
    """Exactly one entry for every size and color the product comes in."""
    return [Variant(size=s, color=c, quantity=counts.get((s, c), 0)) for s in sizes for c in colors]


def match_color(color: str, colors: list[str]) -> str:
    """The product's own spelling of a color, "" for any color, or an error."""
    if not color.strip():
        return ""
    found = next((c for c in colors if c.casefold() == color.strip().casefold()), None)
    if found is None:
        raise InvalidInputError(f"{color.strip()[:40]} isn't one of this product's colors.")
    return found


def updated_product(product: Product, data: ProductUpdate) -> Product:
    counts = {(v.size, v.color): v.quantity for v in data.inventory}
    return product.model_copy(update={
        # a removed color's photos are kept, as photos for any color
        "image_colors": [c if c in data.colors else "" for c in product.image_colors],
        "name": data.name,
        "price_cents": int(data.price * 100),
        "sizes": data.sizes,
        "colors": data.colors,
        "inventory": stock_grid(data.sizes, data.colors, counts),
    })


def new_product(data: ProductInput, images: list[str], image_colors: list[str] | None = None) -> Product:
    return Product(
        id=uuid.uuid4().hex,
        price_cents=int(data.price * 100),
        images=images,
        image_colors=image_colors or [],
        created_at=datetime.now(timezone.utc).isoformat(),
        inventory=stock_grid(data.sizes, data.colors, {(s, c): data.stock for s in data.sizes for c in data.colors}),
        **data.model_dump(exclude={"price", "stock"}),
    )


class ProductStore(Protocol):
    def add(self, product: Product) -> None: ...

    def all(self) -> list[Product]:
        """Newest first."""
        ...

    def replace(self, product: Product) -> None:
        """Save changes to an existing product."""
        ...

    def delete(self, product_id: str) -> Product | None:
        """Remove a product and return it, or None if it wasn't there."""
        ...

    def collections(self) -> list[str]:
        """Every collection name, A to Z, including ones with no products yet."""
        ...

    def add_collection(self, name: str) -> str:
        """Create it if new. Returns the stored spelling, so "orbit" can't duplicate "Orbit"."""
        ...

    def rename_collection(self, old: str, new: str) -> None:
        """Rename it and move its products along."""
        ...

    def delete_collection(self, name: str) -> None:
        """Remove the collection. Its products stay in the catalog."""
        ...


class SqliteProductStore:
    """Local development store. DynamoDB will implement the same four methods."""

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

    def replace(self, product: Product) -> None:
        with closing(self._connect()) as db, db:
            db.execute("UPDATE products SET data = ? WHERE id = ?", (product.model_dump_json(), product.id))

    def delete(self, product_id: str) -> Product | None:
        with closing(self._connect()) as db, db:
            row = db.execute("SELECT data FROM products WHERE id = ?", (product_id,)).fetchone()
            if row is None:
                return None
            db.execute("DELETE FROM products WHERE id = ?", (product_id,))
        return Product(**json.loads(row[0]))

    def collections(self) -> list[str]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT name FROM collections").fetchall()
        names = {row[0].casefold(): row[0] for row in rows}
        for product in self.all():  # catalogs made before collections had their own table
            if product.collection:
                names.setdefault(product.collection.casefold(), product.collection)
        return sorted(names.values(), key=str.casefold)

    def add_collection(self, name: str) -> str:
        existing = next((n for n in self.collections() if n.casefold() == name.casefold()), None)
        if existing is not None:
            return existing
        with closing(self._connect()) as db, db:
            db.execute("INSERT OR IGNORE INTO collections (name) VALUES (?)", (name,))
        return name

    def rename_collection(self, old: str, new: str) -> None:
        moved = [p for p in self.all() if p.collection.casefold() == old.casefold()]
        with closing(self._connect()) as db, db:  # one transaction: all of it or none
            db.execute("DELETE FROM collections WHERE name = ?", (old,))
            db.execute("INSERT OR IGNORE INTO collections (name) VALUES (?)", (new,))
            for product in moved:
                changed = product.model_copy(update={"collection": new})
                db.execute("UPDATE products SET data = ? WHERE id = ?", (changed.model_dump_json(), product.id))

    def delete_collection(self, name: str) -> None:
        members = [p for p in self.all() if p.collection.casefold() == name.casefold()]
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM collections WHERE name = ?", (name,))
            for product in members:
                changed = product.model_copy(update={"collection": ""})
                db.execute("UPDATE products SET data = ? WHERE id = ?", (changed.model_dump_json(), product.id))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS products ("
            "id TEXT PRIMARY KEY, created_at TEXT NOT NULL, data TEXT NOT NULL)"
        )
        db.execute("CREATE TABLE IF NOT EXISTS collections (name TEXT PRIMARY KEY)")
        return db
