import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Shop, { readShopAddress } from "./Shop";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  window.history.replaceState(null, "", "/");
});

const product = {
  id: "1", name: "Cosmic Soul Tee", department: "unisex", category: "t-shirts",
  price_cents: 4850, sizes: ["S", "M"], colors: ["Washed black"], collection: "Orbit", images: [],
  inventory: [{ size: "S", color: "Washed black", quantity: 2 }, { size: "M", color: "Washed black", quantity: 0 }],
};

const serve = (body: unknown, ok = true) => {
  const fetchMock = vi.fn().mockResolvedValue({ ok, json: async () => body });
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
};

describe("Shop", () => {
  it("reads the department, category and search from the address", () => {
    expect(readShopAddress("/shop/women/hoodies-jackets", "")).toMatchObject({
      title: "Women · Hoodie & Jackets",
      filters: { department: "women", category: "hoodies-jackets" },
    });
    expect(readShopAddress("/shop", "?q=%20tee%20").filters).toEqual({ q: "tee" });
  });

  it("lists matching products with price, sizes and colors", async () => {
    window.history.replaceState(null, "", "/shop/men/t-shirts");
    const fetchMock = serve([product]);
    render(<Shop />);
    expect(await screen.findByText("Cosmic Soul Tee")).toBeInTheDocument();
    expect(screen.getByText("$48.50")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "S" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("button", { name: "Washed black" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("2 in stock")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Add to bag" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/products?department=men&category=t-shirts");
  });

  it("says Sold Out on the Buy Now button when that size has none left", async () => {
    serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("button", { name: "Buy Now" })).toBeEnabled();
    fireEvent.click(screen.getByRole("button", { name: "M, sold out" }));
    expect(screen.queryByText(/in stock/)).not.toBeInTheDocument();
    expect(screen.getByText("Sold out in M")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Sold Out" })).toBeDisabled();
    expect(screen.queryByRole("button", { name: "Add to bag" })).not.toBeInTheDocument();
  });

  it("shows only the colors left in the chosen size, with their counts", async () => {
    const inventory = [
      { size: "S", color: "Black", quantity: 3 }, { size: "S", color: "Cream", quantity: 0 },
      { size: "M", color: "Black", quantity: 0 }, { size: "M", color: "Cream", quantity: 1 },
    ];
    serve([{ ...product, colors: ["Black", "Cream"], inventory }]);
    render(<Shop />);
    expect(await screen.findByRole("button", { name: "Black" })).toBeInTheDocument();
    expect(screen.getByText("3 in stock")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /^Cream/ })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "M" }));
    expect(screen.getByRole("button", { name: "Cream" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("1 in stock")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /^Black/ })).not.toBeInTheDocument();
  });

  it("groups the collections page and says when a page is empty", async () => {
    window.history.replaceState(null, "", "/collections");
    serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("heading", { name: "Orbit" })).toBeInTheDocument();
    cleanup();
    serve([]);
    render(<Shop />);
    expect(await screen.findByText(/Nothing here yet/)).toBeInTheDocument();
  });

  it("says so when the shop can't be reached", async () => {
    serve(null, false);
    render(<Shop />);
    expect(await screen.findByRole("alert")).toHaveTextContent("isn't available");
  });
});
