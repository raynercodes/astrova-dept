import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import EditInventory from "./EditInventory";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const product = {
  id: "abc", name: "Orbit Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black"], collection: "", images: [],
  inventory: [{ size: "M", color: "Black", quantity: 0 }],
};

describe("EditInventory", () => {
  it("saves new sizes, colors and counts", async () => {
    const fetchMock = vi.fn(async (url: string, _options?: RequestInit) => ({ ok: true, json: async () => (url === "/api/collections" ? [] : [product]) }));
    vi.stubGlobal("fetch", fetchMock);
    const onChange = vi.fn();
    render(<EditInventory password="secret" version={0} onChange={onChange} />);
    expect(await screen.findByText("Orbit Tee (Sold Out)")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Sizes (comma separated)"), { target: { value: "M, L" } });
    fireEvent.change(screen.getByLabelText("Stock for L Black"), { target: { value: "7" } });
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    await waitFor(() => expect(onChange).toHaveBeenCalled());
    const [url, options] = fetchMock.mock.calls.find(([, o]) => o?.method === "PATCH")!;
    expect(url).toBe("/api/admin/products/abc");
    expect(options!.method).toBe("PATCH");
    expect(JSON.parse(String(options!.body)).inventory).toEqual([
      { size: "M", color: "Black", quantity: 0 },
      { size: "L", color: "Black", quantity: 7 },
    ]);
  });
});
