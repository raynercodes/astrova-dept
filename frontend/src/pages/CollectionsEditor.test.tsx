import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Product } from "../api/products";
import CollectionsEditor from "./CollectionsEditor";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const base: Product = {
  id: "1", name: "Orbit Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black"], collection: "Orbit", images: [], inventory: [],
};

describe("CollectionsEditor", () => {
  it("renames a collection and adds and removes products", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => ["Orbit"] });
    vi.stubGlobal("fetch", fetchMock);
    const onChange = vi.fn();
    const products = [base, { ...base, id: "2", name: "Void Hoodie", collection: "" }];
    render(<CollectionsEditor password="secret" version={0} products={products} onChange={onChange} />);
    fireEvent.click(await screen.findByText("Orbit (1 product)"));
    const sent = (path: string, method: string, body: object) =>
      waitFor(() => expect(fetchMock).toHaveBeenCalledWith(path, expect.objectContaining({ method, body: JSON.stringify(body) })));

    fireEvent.click(screen.getByRole("button", { name: "Remove Orbit Tee from Orbit" }));
    await sent("/api/admin/products/1/collection", "PUT", { collection: "" });
    await waitFor(() => expect(onChange).toHaveBeenCalledTimes(1));

    fireEvent.change(screen.getByRole("combobox", { name: "Add a product to Orbit" }), { target: { value: "2" } });
    await sent("/api/admin/products/2/collection", "PUT", { collection: "Orbit" });
    await waitFor(() => expect(onChange).toHaveBeenCalledTimes(2));

    fireEvent.change(screen.getByRole("textbox", { name: "Name of Orbit" }), { target: { value: "Nebula" } });
    fireEvent.click(screen.getByRole("button", { name: "Rename" }));
    await sent("/api/admin/collections", "PATCH", { name: "Orbit", new_name: "Nebula" });
  });
});
