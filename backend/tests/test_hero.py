from pathlib import Path

from test_catalog import AUTH, add, make_client, photo, saved_files


def upload(client, count: int = 1):
    files = [("images", (f"{i}.png", photo(), "image/png")) for i in range(count)]
    return client.post("/admin/hero/images", files=files, headers=AUTH)


def test_the_home_page_starts_with_the_built_in_mockups(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.get("/hero").json() == []
    assert client.put("/admin/hero", json={"source": "custom"}).status_code == 401
    assert client.put("/admin/hero", json={"source": "custom"}, headers=AUTH).status_code == 422
    assert client.put("/admin/hero", json={"source": "collection", "collection": "Nope"}, headers=AUTH).status_code == 422


def test_a_collection_rotates_each_products_first_photo(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, files=[photo(), photo()]).json()
    client.put("/admin/hero", json={"source": "collection", "collection": "Orbit"}, headers=AUTH)
    assert client.get("/hero").json() == [{"name": product["images"][0], "alt": "Cosmic Soul Tee"}]


def test_custom_mockups_upload_show_and_remove(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    names = upload(client, 2).json()["images"]
    client.put("/admin/hero", json={"source": "custom"}, headers=AUTH)
    assert [s["name"] for s in client.get("/hero").json()] == names
    assert client.get(f"/hero/images/{names[0]}").headers["content-type"] == "image/webp"
    assert upload(client, 7).status_code == 422  # eight at most
    for name in names:
        left = client.delete(f"/admin/hero/images/{name}", headers=AUTH).json()
    assert left["source"] == "default" and saved_files(tmp_path) == []
