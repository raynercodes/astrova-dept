import { afterEach, describe, expect, it, vi } from "vitest";
import { startCheckout } from "./products";

afterEach(() => vi.unstubAllGlobals());

const line = { productId: "a", size: "M", color: "Black", quantity: 2 };

describe("startCheckout", () => {
  it("sends what was picked, never a price", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => ({ url: "https://checkout.stripe.com/x" }) });
    vi.stubGlobal("fetch", fetchMock);
    expect(await startCheckout([line])).toBe("https://checkout.stripe.com/x");
    expect(JSON.parse(fetchMock.mock.calls[0]![1].body)).toEqual({
      items: [{ product_id: "a", size: "M", color: "Black", quantity: 2 }],
    });
  });

  it("passes on the server's message", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({
      ok: false, json: async () => ({ error: { message: "Payments aren't connected yet." } }),
    }));
    await expect(startCheckout([line])).rejects.toThrow("Payments aren't connected yet.");
  });
});
