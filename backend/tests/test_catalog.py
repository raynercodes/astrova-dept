from io import BytesIO
from pathlib import Path
from typing import Any

from fastapi.testclient import TestClient
from PIL import Image

from app.config import Settings
from app.main import create_app

TOKEN = "t" * 40
AUTH = {"Authorization": f"Bearer {TOKEN}"}


def make_client(tmp_path: Path) -> TestClient:
    settings = Settings("dev", (), "INFO", "", TOKEN, str(tmp_path / "c.db"), str(tmp_path / "up"))
    return TestClient(create_app(settings))


def photo(fmt: str = "PNG") -> bytes:
    out = BytesIO()
    Image.new("RGB", (2000, 1000), "black").save(out, fmt)
    return out.getvalue()


def add(client: TestClient, files: list[bytes] | None = None, headers: dict[str, str] = AUTH, **changes: Any):
    data: dict[str, Any] = {
        "name": "Cosmic Soul Tee", "department": "unisex", "category": "t-shirts",
        "price": "48.50", "sizes": ["S", "M", "M"], "colors": ["Washed black"], "collection": "Orbit",
    }
    data.update(changes)
    uploads = [("images", (f"{i}.png", raw, "image/png")) for i, raw in enumerate(files if files is not None else [photo()])]
    return client.post("/admin/products", data=data, files=uploads, headers=headers)


def saved_files(tmp_path: Path) -> list[Path]:
    return list((tmp_path / "up").glob("*"))


def test_admin_adds_a_product_and_shoppers_see_it(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    created = add(client)
    assert created.status_code == 201
    assert created.json()["price_cents"] == 4850
    assert created.json()["sizes"] == ["S", "M"]
    listed = client.get("/products").json()
    assert [p["name"] for p in listed] == ["Cosmic Soul Tee"]
    image = client.get(f"/products/images/{listed[0]['images'][0]}")
    assert image.headers["content-type"] == "image/webp"
    assert Image.open(BytesIO(image.content)).size == (1600, 800)


def test_filters_and_search(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    add(client)  # unisex tee
    add(client, name="Orbit Pants", department="men", category="pants", collection="")

    def names(query: str) -> set[str]:
        return {p["name"] for p in client.get(f"/products?{query}").json()}

    assert names("department=women") == {"Cosmic Soul Tee"}
    assert names("department=men") == {"Cosmic Soul Tee", "Orbit Pants"}
    assert names("category=pants") == {"Orbit Pants"}
    assert names("q=SOUL") == {"Cosmic Soul Tee"}
    assert names("q=nothing") == set()


def test_only_the_admin_can_add_or_delete(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert add(client, headers={}).status_code == 401
    assert client.delete("/admin/products/abc").status_code == 401
    assert saved_files(tmp_path) == []


def test_bad_input_and_fake_photos_are_rejected(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for changes in ({"price": "-1"}, {"price": "1.999"}, {"category": "socks"}, {"sizes": [""]}, {"name": " "}):
        assert add(client, **changes).status_code == 422, changes
    assert add(client, files=[]).status_code == 422
    assert add(client, files=[photo(), b"<script>alert(1)</script>"]).status_code == 422
    assert add(client, files=[photo("GIF")]).status_code == 422
    assert add(client, files=[b"0" * (5 * 1024 * 1024 + 1)]).status_code == 422
    assert saved_files(tmp_path) == []  # nothing half-saved
    assert client.get("/products").json() == []


def test_deleting_a_product_removes_its_photos(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product_id = add(client).json()["id"]
    assert client.delete(f"/admin/products/{product_id}", headers=AUTH).status_code == 204
    assert client.get("/products").json() == []
    assert saved_files(tmp_path) == []
    assert client.delete(f"/admin/products/{product_id}", headers=AUTH).status_code == 404


def test_image_route_only_serves_our_files(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for name in ("..%2Fc.db", "c.db", "a" * 32 + ".webp"):
        assert client.get(f"/products/images/{name}").status_code == 404


def test_catalog_is_off_without_storage(tmp_path: Path) -> None:
    client = TestClient(create_app(Settings("prod", (), "INFO")))
    assert client.get("/products").status_code == 503


def test_admin_edits_sizes_colors_and_stock(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, stock="3").json()
    assert {v["quantity"] for v in product["inventory"]} == {3}
    changes = {
        "name": "Soul Tee", "price": "50", "sizes": ["M", "XL"], "colors": ["Black"],
        "inventory": [{"size": "M", "color": "Black", "quantity": 0}, {"size": "Z", "color": "Black", "quantity": 9}],
    }
    url = f"/admin/products/{product['id']}"
    assert client.patch(url, json=changes).status_code == 401
    assert client.patch(url, json=changes, headers=AUTH).status_code == 200
    saved = client.get("/products").json()[0]
    assert (saved["name"], saved["price_cents"], saved["images"]) == ("Soul Tee", 5000, product["images"])
    # one entry per size and color: the unknown size is dropped, the missing one is zero
    assert saved["inventory"] == [
        {"size": "M", "color": "Black", "quantity": 0},
        {"size": "XL", "color": "Black", "quantity": 0},
    ]
    changes["inventory"] = [{"size": "M", "color": "Black", "quantity": -1}]
    assert client.patch(url, json=changes, headers=AUTH).status_code == 422
    assert client.patch("/admin/products/nope", json={**changes, "inventory": []}, headers=AUTH).status_code == 404


def test_collections_can_be_created_renamed_filled_and_deleted(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/admin/collections", json={"name": "Nebula"}, headers=AUTH).status_code == 201
    assert client.post("/admin/collections", json={"name": "nebula"}, headers=AUTH).status_code == 422
    product_id = add(client, collection="").json()["id"]
    url = f"/admin/products/{product_id}/collection"

    assert client.put(url, json={"collection": "NEBULA"}, headers=AUTH).json()["collection"] == "Nebula"
    renamed = client.patch("/admin/collections", json={"name": "Nebula", "new_name": "Void / 01"}, headers=AUTH)
    assert renamed.status_code == 200
    assert client.get("/collections").json() == ["Void / 01"]
    assert client.get("/products").json()[0]["collection"] == "Void / 01"

    assert client.put(url, json={"collection": ""}, headers=AUTH).json()["collection"] == ""
    assert client.put(url, json={"collection": "Missing"}, headers=AUTH).status_code == 404
    client.put(url, json={"collection": "Void / 01"}, headers=AUTH)
    assert client.delete("/admin/collections", params={"name": "Void / 01"}, headers=AUTH).status_code == 204
    assert client.get("/collections").json() == []
    assert client.get("/products").json()[0]["collection"] == ""  # the product itself stays


def test_adding_a_product_reuses_the_collection_spelling(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    add(client, collection="Orbit")
    assert add(client, collection="orbit").json()["collection"] == "Orbit"
    assert client.get("/collections").json() == ["Orbit"]


def test_collections_are_admin_only_and_renames_cannot_collide(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/admin/collections", json={"name": "A"}).status_code == 401
    assert client.delete("/admin/collections?name=A").status_code == 401
    for name in ("A", "B"):
        client.post("/admin/collections", json={"name": name}, headers=AUTH)
    clash = client.patch("/admin/collections", json={"name": "A", "new_name": "b"}, headers=AUTH)
    assert clash.status_code == 422
    assert client.post("/admin/collections", json={"name": "  "}, headers=AUTH).status_code == 422


def test_photos_can_be_tagged_with_a_color(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    made = add(client, files=[photo(), photo()], colors=["Black", "Cream"], image_colors=["cream", ""])
    assert made.status_code == 201
    assert made.json()["image_colors"] == ["Cream", ""]
    assert add(client, colors=["Black"], image_colors=["Pink"]).status_code == 422
    assert len(saved_files(tmp_path)) == 2  # the rejected one left nothing behind


def test_photos_of_a_saved_product_can_be_added_ordered_and_removed(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, colors=["Black", "Cream"]).json()
    url = f"/admin/products/{product['id']}/images"
    upload = [("images", ("c.png", photo(), "image/png"))]

    assert client.post(url, files=upload).status_code == 401
    assert client.post(url, files=upload, data={"color": "Pink"}, headers=AUTH).status_code == 422
    added = client.post(url, files=upload, data={"color": "cream"}, headers=AUTH)
    assert added.status_code == 201
    assert added.json()["image_colors"] == ["", "Cream"]
    first, second = added.json()["images"]

    moved = client.put(f"{url}/{second}/main", headers=AUTH).json()
    assert moved["images"] == [second, first] and moved["image_colors"] == ["Cream", ""]
    assert client.delete(f"{url}/{first}").status_code == 401
    assert client.delete(f"{url}/{first}", headers=AUTH).json()["images"] == [second]
    assert [f.name for f in saved_files(tmp_path)] == [second]
    assert client.delete(f"{url}/{second}", headers=AUTH).status_code == 422  # keeps one


def test_removing_a_color_keeps_its_photos_for_any_color(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, colors=["Black", "Cream"], image_colors=["Cream"]).json()
    changes = {"name": "Tee", "price": "10", "sizes": ["M"], "colors": ["Black"], "inventory": []}
    saved = client.patch(f"/admin/products/{product['id']}", json=changes, headers=AUTH).json()
    assert saved["images"] == product["images"] and saved["image_colors"] == [""]
