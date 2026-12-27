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

  it("lists matching products as links, with no buying buttons", async () => {
    window.history.replaceState(null, "", "/shop/men/t-shirts");
    const fetchMock = serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("link", { name: /Cosmic Soul Tee/ })).toHaveAttribute("href", "/product/1");
    expect(screen.getByText("$48.50")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /Buy|bag|^[SML]$/ })).not.toBeInTheDocument(); // no sizes or buying here
    expect(screen.getByRole("group", { name: "Colors of Cosmic Soul Tee" })).toHaveTextContent("Washed black");
    expect(fetchMock).toHaveBeenCalledWith("/api/products?department=men&category=t-shirts");
  });

  it("marks a product with nothing left as Sold Out", async () => {
    serve([{ ...product, inventory: [] }]);
    render(<Shop />);
    expect(await screen.findByText("Sold Out")).toBeInTheDocument();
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

  it("shows a color's photo when it is pointed at", async () => {
    serve([{ ...product, colors: ["Black", "Cream"], images: ["black.webp", "cream.webp"], image_colors: ["Black", "Cream"] }]);
    const { container } = render(<Shop />);
    const cream = await screen.findByRole("button", { name: "Cream" });
    const shown = () => container.querySelector(".product__photos img")?.getAttribute("src");
    expect(shown()).toContain("black.webp");
    fireEvent.pointerEnter(cream);
    expect(shown()).toContain("cream.webp");
    expect(screen.getByRole("link")).toHaveAttribute("href", "/product/1?color=Cream");
    fireEvent.click(screen.getByRole("button", { name: "Black" }));
    expect(shown()).toContain("black.webp");
  });

  it("shows a single collection when asked for by name", async () => {
    window.history.replaceState(null, "", "/collections?name=Void");
    serve([product, { ...product, id: "2", name: "Void Tee", collection: "Void" }]);
    render(<Shop />);
    expect(await screen.findByText("Void Tee")).toBeInTheDocument();
    expect(screen.queryByText("Cosmic Soul Tee")).not.toBeInTheDocument();
  });

  it("says so when the shop can't be reached", async () => {
    serve(null, false);
    render(<Shop />);
    expect(await screen.findByRole("alert")).toHaveTextContent("isn't available");
  });
});
