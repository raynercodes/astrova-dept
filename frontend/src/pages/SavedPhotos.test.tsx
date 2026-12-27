import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Product } from "../api/products";
import SavedPhotos from "./SavedPhotos";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

const product: Product = {
  id: "1", name: "Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black", "Cream"], collection: "", images: ["a.webp", "b.webp"],
  image_colors: ["Black", "Black"], inventory: [],
};

describe("SavedPhotos", () => {
  it("uploads to a color, reorders and deletes", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true });
    vi.stubGlobal("fetch", fetchMock);
    vi.spyOn(window, "confirm").mockReturnValue(true);
    const onChange = vi.fn();
    render(<SavedPhotos product={product} password="secret" onChange={onChange} />);
    const done = (count: number) => waitFor(() => expect(onChange).toHaveBeenCalledTimes(count));

    fireEvent.change(screen.getByLabelText("Add Cream photos to Tee"), {
      target: { files: [new File(["x"], "c.png", { type: "image/png" })] },
    });
    await done(1);
    const [url, options] = fetchMock.mock.calls[0]!;
    expect(url).toBe("/api/admin/products/1/images");
    expect((options.body as FormData).get("color")).toBe("Cream");

    fireEvent.click(screen.getByRole("button", { name: "Show photo 2 first" }));
    await done(2);
    expect(fetchMock.mock.calls[1]![0]).toBe("/api/admin/products/1/images/b.webp/main");
    fireEvent.click(screen.getByRole("button", { name: "Delete photo 1 of Tee" }));
    await done(3);
    expect(fetchMock.mock.calls[2]![1].method).toBe("DELETE");
  });
});
