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
    Department,
    Product,
    ProductInput,
    ProductStore,
    ProductUpdate,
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
        async with request.form(max_files=MAX_IMAGES, max_fields=60) as form:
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

        # Check every photo before saving any, so a bad one leaves nothing behind
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [photos.save(item) for item in clean]
        product = new_product(data, names)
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
