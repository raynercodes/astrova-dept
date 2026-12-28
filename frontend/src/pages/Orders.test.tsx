import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  window.history.pushState({}, "", "/");
});

function open(status: number, body: object) {
  vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: status === 200, status, json: async () => body }));
  window.history.pushState({}, "", "/orders");
  render(<App />);
}

describe("My Orders", () => {
  it("asks you to log in first", async () => {
    open(401, {});
    expect(await screen.findByRole("link", { name: "Log In or Sign Up" })).toHaveAttribute("href", "/signup");
  });

  it("says when there are none", async () => {
    open(200, { orders: [] });
    expect(await screen.findByText("You don't have any orders yet.")).toBeInTheDocument();
  });

  it("lists each order with its number and total", async () => {
    open(200, {
      orders: [{
        number: "AD-1A2B3C4D", placed_at: "2026-12-28T12:00:00+00:00", total_cents: 9600,
        items: [{ name: "Tee", details: "M / Black", unit_amount_cents: 4800, quantity: 2 }],
      }],
    });
    expect(await screen.findByRole("heading", { name: "Order AD-1A2B3C4D" })).toBeInTheDocument();
    expect(screen.getByText("December 28, 2026")).toBeInTheDocument();
    expect(screen.getByText("Tee (M / Black) × 2")).toBeInTheDocument();
    expect(screen.getAllByText("$96.00")).toHaveLength(2);
  });
});
