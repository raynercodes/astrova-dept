import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import ManageCatalog from "./ManageCatalog";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const product = {
  id: "abc", name: "Orbit Tee", department: "men", category: "t-shirts",
  price_cents: 4000, sizes: ["M"], colors: ["Black"], collection: "", images: [],
};

describe("ManageCatalog", () => {
  it("asks for a size before sending anything", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.submit(document.querySelector("form")!);
    expect(await screen.findByRole("alert")).toHaveTextContent("Pick at least one size.");
    expect(fetchMock).toHaveBeenCalledTimes(1); // only the initial list
  });

  it("sends the sizes and colors with the password", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.click(screen.getByRole("checkbox", { name: "L" }));
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black, Charcoal" } });
    fireEvent.submit(document.querySelector("form")!);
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
    expect(fetchMock).toHaveBeenCalledTimes(1);
    confirm.mockReturnValue(true);
    fireEvent.click(screen.getByLabelText("Delete Orbit Tee"));
    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/admin/products/abc", expect.objectContaining({ method: "DELETE" })),
    );
  });
});
