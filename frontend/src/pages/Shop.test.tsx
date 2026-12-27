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
    expect(screen.getByRole("combobox", { name: "Size for Cosmic Soul Tee" })).toHaveValue("S");
    expect(screen.getByRole("button", { name: "Add to bag" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/products?department=men&category=t-shirts");
  });

  it("says Sold Out on the Buy Now button when that size has none left", async () => {
    serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("button", { name: "Buy Now" })).toBeEnabled();
    fireEvent.change(screen.getByRole("combobox", { name: "Size for Cosmic Soul Tee" }), { target: { value: "M" } });
    expect(screen.getByRole("button", { name: "Sold Out" })).toBeDisabled();
    expect(screen.queryByRole("button", { name: "Add to bag" })).not.toBeInTheDocument();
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
