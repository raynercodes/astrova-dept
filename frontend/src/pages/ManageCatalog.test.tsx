import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import ManageCatalog from "./ManageCatalog";

beforeEach(() => {
  // jsdom can't turn a file into an address; a real browser can
  URL.createObjectURL = vi.fn(() => "blob:photo");
  URL.revokeObjectURL = vi.fn();
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const product = {
  id: "abc", name: "Orbit Tee", department: "men", category: "t-shirts",
  price_cents: 4000, sizes: ["M"], colors: ["Black"], collection: "", images: [],
};

const addPhotos = (...names: string[]) =>
  fireEvent.change(screen.getByLabelText("Add photos"), {
    target: { files: names.map((n) => new File(["x"], n, { type: "image/png" })) },
  });

describe("ManageCatalog", () => {
  it("asks for a size before sending anything", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Pick at least one size.");
    expect(fetchMock).toHaveBeenCalledTimes(2); // only the two lists loaded at the start
  });

  it("sends the sizes and colors with the password", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.click(screen.getByRole("checkbox", { name: "L" }));
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black, Charcoal" } });
    addPhotos("front.png");
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const [, options] = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")!;
    expect(options.headers.Authorization).toBe("Bearer secret");
    expect(options.body.getAll("sizes")).toEqual(["L"]);
    expect(options.body.getAll("colors")).toEqual(["Black", "Charcoal"]);
  });

  it("only deletes after the admin confirms", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [product] });
    vi.stubGlobal("fetch", fetchMock);
    const confirm = vi.fn().mockReturnValue(false);
    vi.stubGlobal("confirm", confirm);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.click(await screen.findByLabelText("Delete Orbit Tee"));
    expect(fetchMock).toHaveBeenCalledTimes(2);
    confirm.mockReturnValue(true);
    fireEvent.click(screen.getByLabelText("Delete Orbit Tee"));
    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/admin/products/abc", expect.objectContaining({ method: "DELETE" })),
    );
  });

  it("picks or creates a collection and adds suggested colors", async () => {
    const fetchMock = vi.fn(async (url: string, _options?: RequestInit) => ({ ok: true, json: async () => (url === "/api/collections" ? ["Orbit"] : []) }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    const select = screen.getByRole("combobox", { name: "Collection (optional)" });
    expect(await screen.findByRole("option", { name: "Orbit" })).toBeInTheDocument();
    fireEvent.change(select, { target: { value: "__new__" } });
    fireEvent.change(screen.getByLabelText("Name for the new collection"), { target: { value: "Nebula" } });
    fireEvent.click(screen.getByRole("button", { name: "+ Black" }));
    fireEvent.click(screen.getByRole("button", { name: "+ Cream" }));
    expect(screen.getByLabelText(/^Colors/)).toHaveValue("Black, Cream");
    fireEvent.click(screen.getByRole("button", { name: "✓ Black" }));
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    addPhotos("front.png");
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.get("collection")).toBe("Nebula");
    expect(body.getAll("colors")).toEqual(["Cream"]);
  });

  it("previews the product and lets photos be flipped through, added and removed", async () => {
    const fetchMock = vi.fn(async (_url: string, _options?: RequestInit) => ({ ok: true, json: async () => [] }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    const preview = within(screen.getByRole("complementary", { name: "Live preview" }));
    fireEvent.change(screen.getByLabelText("Product name"), { target: { value: "Soul Tee" } });
    fireEvent.change(screen.getByLabelText("Price (USD)"), { target: { value: "48.5" } });
    expect(preview.getByText("Soul Tee")).toBeInTheDocument();
    expect(preview.getByText("$48.50")).toBeInTheDocument();

    addPhotos("front.png");
    addPhotos("back.png", "side.png");
    expect(preview.getByText("1 / 3")).toBeInTheDocument();
    fireEvent.click(preview.getByRole("button", { name: "Previous photo" }));
    expect(preview.getByText("3 / 3")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Remove photo 3" }));
    expect(preview.getByText("2 / 2")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Make photo 2 the main one" }));
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black" } });
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.getAll("images").map((f) => (f as File).name)).toEqual(["back.png", "front.png"]);
  });

  it("uploads photos under each color", async () => {
    const fetchMock = vi.fn(async (_url: string, _options?: RequestInit) => ({ ok: true, json: async () => [] }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black, Cream" } });
    const file = (name: string) => ({ target: { files: [new File(["x"], name, { type: "image/png" })] } });
    fireEvent.change(screen.getByLabelText("Add photos for Cream"), file("cream.png"));
    fireEvent.change(screen.getByLabelText("Add photos for Black"), file("black.png"));
    fireEvent.click(screen.getByRole("button", { name: "Preview Black" }));
    expect(screen.getByRole("img", { name: "Preview photo 1" })).toBeInTheDocument();
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.getAll("image_colors")).toEqual(["Cream", "Black"]);
  });
});
