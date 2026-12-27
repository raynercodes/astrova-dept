import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import ProductPage from "./ProductPage";

const product = {
  id: "1", name: "Cosmic Soul Tee", department: "unisex", category: "t-shirts", price_cents: 4850,
  sizes: ["S", "M", "L"], colors: ["Black", "Cream"], collection: "", images: ["a.webp", "b.webp"],
  inventory: [
    { size: "S", color: "Black", quantity: 3 },
    { size: "M", color: "Cream", quantity: 1 },
  ],
};

const serve = (body: unknown) => vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => body }));

beforeEach(() => window.history.replaceState(null, "", "/product/1"));
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  localStorage.clear();
  window.history.replaceState(null, "", "/");
});

describe("ProductPage", () => {
  it("shows only the colors left in the chosen size, then adds to the bag", async () => {
    serve([product]);
    render(<ProductPage />);
    expect(await screen.findByRole("button", { name: "Black" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("3 in stock")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Cream" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "M" }));
    expect(screen.getByRole("button", { name: "Cream" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("button", { name: "Buy Now" })).toBeEnabled();
    fireEvent.click(screen.getByRole("button", { name: "Add to bag" }));
    expect(screen.getByText("Added to your bag.")).toBeInTheDocument();
  });

  it("says Sold Out for a size with nothing left", async () => {
    serve([product]);
    render(<ProductPage />);
    fireEvent.click(await screen.findByRole("button", { name: "L, sold out" }));
    expect(screen.getByRole("button", { name: "Sold Out" })).toBeDisabled();
    expect(screen.queryByRole("button", { name: "Add to bag" })).not.toBeInTheDocument();
  });

  it("switches photos", async () => {
    serve([product]);
    render(<ProductPage />);
    fireEvent.click(await screen.findByRole("button", { name: "Show photo 2" }));
    expect(screen.getByRole("img", { name: "Cosmic Soul Tee, photo 2" })).toBeInTheDocument();
  });

  it("opens on the color from the address and shows that color's photos", async () => {
    window.history.replaceState(null, "", "/product/1?color=Cream");
    serve([{ ...product, image_colors: ["Black", "Cream"] }]);
    render(<ProductPage />);
    expect(await screen.findByRole("button", { name: "Cream" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("img", { name: "Cosmic Soul Tee, photo 1" }).getAttribute("src")).toContain("b.webp");
  });

  it("says when a product is gone", async () => {
    serve([]);
    render(<ProductPage />);
    expect(await screen.findByText("That product isn't here anymore.")).toBeInTheDocument();
  });
});
