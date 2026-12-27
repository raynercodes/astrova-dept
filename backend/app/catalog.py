"""Catalog routes: anyone can browse, only the admin can change."""
import logging
from collections.abc import Callable

from fastapi import APIRouter, Depends, Request
from fastapi.responses import FileResponse
from pydantic import ValidationError
from starlette.concurrency import run_in_threadpool
from starlette.datastructures import UploadFile

from app.errors import InvalidInputError, NotFoundError, ServiceUnavailableError
from app.images import MAX_BYTES, MAX_IMAGES, ImageStore, process_image
from app.products import (
    Category,
    CollectionChoice,
    CollectionName,
    CollectionRename,
    Department,
    Product,
    ProductInput,
    ProductStore,
    ProductUpdate,
    match_color,
    new_product,
    updated_product,
)

logger = logging.getLogger("astrova")
MAX_REQUEST = MAX_IMAGES * MAX_BYTES + 64 * 1024  # all photos plus the text fields


def catalog_router(
    products: ProductStore | None,
    images: ImageStore | None,
    require_admin: Callable[..., None],
) -> APIRouter:
    router = APIRouter()

    def stores() -> tuple[ProductStore, ImageStore]:
        if products is None or images is None:
            raise ServiceUnavailableError("The catalog isn't open yet.")
        return products, images

    @router.get("/products")
    def list_products(
        department: Department | None = None,
        category: Category | None = None,
        q: str = "",
    ) -> list[Product]:
        found = stores()[0].all()
        needle = q.strip().lower()[:100]
        return [
            p for p in found
            # unisex pieces belong in both the men's and women's sections
            if (department is None or p.department in (department, "unisex"))
            and (category is None or p.category == category)
            and (not needle or needle in " ".join([p.name, p.category, p.collection, *p.colors]).lower())
        ]

    @router.get("/products/images/{name}")
    def product_image(name: str) -> FileResponse:
        file = stores()[1].path(name)
        if file is None:
            raise NotFoundError("No such image.")
        headers = {"Cache-Control": "public, max-age=31536000, immutable", "X-Content-Type-Options": "nosniff"}
        return FileResponse(file, media_type="image/webp", headers=headers)

    # The upload form is read by hand so the password is checked BEFORE any file is accepted
    @router.post("/admin/products", status_code=201, dependencies=[Depends(require_admin)])
    async def create_product(request: Request) -> Product:
        store, photos = stores()
        length = request.headers.get("content-length", "")
        if not length.isdigit() or int(length) > MAX_REQUEST:
            raise InvalidInputError("That upload is too large.")
        async with request.form(max_files=MAX_IMAGES, max_fields=90) as form:
            try:
                data = ProductInput(
                    name=form.get("name", ""),
                    department=form.get("department", ""),
                    category=form.get("category", ""),
                    price=form.get("price", ""),
                    sizes=form.getlist("sizes"),
                    colors=form.getlist("colors"),
                    collection=form.get("collection", ""),
                    stock=form.get("stock") or 0,
                )
            except ValidationError as exc:
                field = str(exc.errors()[0]["loc"][0])
                raise InvalidInputError(f"Check the {field} field.") from exc
            uploads = [f for f in form.getlist("images") if isinstance(f, UploadFile)]
            if not uploads:
                raise InvalidInputError("Add at least one photo.")
            raw = [await f.read(MAX_BYTES + 1) for f in uploads]
            # one "image_colors" entry per photo, in the same order
            picked = [str(c) for c in form.getlist("image_colors")]
            if picked and len(picked) != len(uploads):
                raise InvalidInputError("Check the photo colors.")
            image_colors = [match_color(c, data.colors) for c in picked]

        # Check every photo before saving any, so a bad one leaves nothing behind
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [photos.save(item) for item in clean]
        try:
            if data.collection:  # reuse the existing spelling, or start the collection
                name = await run_in_threadpool(store.add_collection, data.collection)
                data = data.model_copy(update={"collection": name})
        except Exception:
            for name in names:
                photos.delete(name)
            raise
        product = new_product(data, names, image_colors)
        try:
            await run_in_threadpool(store.add, product)
        except Exception:
            for name in names:
                photos.delete(name)
            raise
        logger.info("product added: %s", product.id)
        return product

    @router.patch("/admin/products/{product_id}", dependencies=[Depends(require_admin)])
    def edit_product(product_id: str, changes: ProductUpdate) -> Product:
        store = stores()[0]
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        saved = updated_product(product, changes)
        store.replace(saved)
        logger.info("product updated: %s", product_id)
        return saved

    def find(store: ProductStore, product_id: str) -> Product:
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        return product

    def with_photos(store: ProductStore, product: Product, photos: list[tuple[str, str]]) -> Product:
        saved = product.model_copy(update={"images": [n for n, _ in photos], "image_colors": [c for _, c in photos]})
        store.replace(saved)
        return saved

    # Photos of a product that is already saved
    @router.post("/admin/products/{product_id}/images", status_code=201, dependencies=[Depends(require_admin)])
    async def add_photos(product_id: str, request: Request) -> Product:
        store, files = stores()
        length = request.headers.get("content-length", "")
        if not length.isdigit() or int(length) > MAX_REQUEST:
            raise InvalidInputError("That upload is too large.")
        async with request.form(max_files=MAX_IMAGES, max_fields=5) as form:
            uploads = [f for f in form.getlist("images") if isinstance(f, UploadFile)]
            color = str(form.get("color", ""))
            raw = [await f.read(MAX_BYTES + 1) for f in uploads]
        if not raw:
            raise InvalidInputError("Add at least one photo.")
        product = await run_in_threadpool(find, store, product_id)
        color = match_color(color, product.colors)
        if len(product.images) + len(raw) > MAX_IMAGES:
            raise InvalidInputError(f"Up to {MAX_IMAGES} photos per product.")
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [files.save(item) for item in clean]
        try:
            return await run_in_threadpool(
                with_photos, store, product,
                [*zip(product.images, product.image_colors), *((n, color) for n in names)],
            )
        except Exception:
            for name in names:
                files.delete(name)
            raise

    @router.put("/admin/products/{product_id}/images/{name}/main", dependencies=[Depends(require_admin)])
    def make_main_photo(product_id: str, name: str) -> Product:
        """Move a photo to the front, so it is the first one shown for its color."""
        store = stores()[0]
        product = find(store, product_id)
        photos = list(zip(product.images, product.image_colors))
        if name not in product.images:
            raise NotFoundError("No such image.")
        return with_photos(store, product, sorted(photos, key=lambda photo: photo[0] != name))

    @router.delete("/admin/products/{product_id}/images/{name}", dependencies=[Depends(require_admin)])
    def delete_photo(product_id: str, name: str) -> Product:
        store, files = stores()
        product = find(store, product_id)
        if name not in product.images:
            raise NotFoundError("No such image.")
        if len(product.images) == 1:
            raise InvalidInputError("A product needs at least one photo. Add another first.")
        saved = with_photos(store, product, [p for p in zip(product.images, product.image_colors) if p[0] != name])
        files.delete(name)
        return saved

    def existing_collection(store: ProductStore, name: str) -> str:
        found = next((n for n in store.collections() if n.casefold() == name.casefold()), None)
        if found is None:
            raise NotFoundError("That collection doesn't exist.")
        return found

    @router.get("/collections")
    def list_collections() -> list[str]:
        return stores()[0].collections()

    @router.post("/admin/collections", status_code=201, dependencies=[Depends(require_admin)])
    def create_collection(body: CollectionName) -> CollectionName:
        store = stores()[0]
        if any(n.casefold() == body.name.casefold() for n in store.collections()):
            raise InvalidInputError("You already have a collection with that name.")
        store.add_collection(body.name)
        logger.info("collection created")
        return body

    # Names travel in the body or query, not the path, so a "/" in a name can't break the address
    @router.patch("/admin/collections", dependencies=[Depends(require_admin)])
    def rename_collection(body: CollectionRename) -> CollectionName:
        store = stores()[0]
        old = existing_collection(store, body.name)
        taken = any(n.casefold() == body.new_name.casefold() and n != old for n in store.collections())
        if taken:
            raise InvalidInputError("You already have a collection with that name.")
        store.rename_collection(old, body.new_name)
        logger.info("collection renamed")
        return CollectionName(name=body.new_name)

    @router.delete("/admin/collections", status_code=204, dependencies=[Depends(require_admin)])
    def delete_collection(name: str) -> None:
        store = stores()[0]
        store.delete_collection(existing_collection(store, name))
        logger.info("collection deleted")

    @router.put("/admin/products/{product_id}/collection", dependencies=[Depends(require_admin)])
    def set_collection(product_id: str, body: CollectionChoice) -> Product:
        store = stores()[0]
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        name = existing_collection(store, body.collection) if body.collection else ""
        saved = product.model_copy(update={"collection": name})
        store.replace(saved)
        return saved

    @router.delete("/admin/products/{product_id}", status_code=204, dependencies=[Depends(require_admin)])
    def delete_product(product_id: str) -> None:
        store, photos = stores()
        product = store.delete(product_id)
        if product is None:
            raise NotFoundError("That product is already gone.")
        for name in product.images:
            photos.delete(name)
        logger.info("product deleted: %s", product_id)

    return router
