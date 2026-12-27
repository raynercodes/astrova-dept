import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Admin from "./Admin";

afterEach(() => vi.unstubAllGlobals());

function signIn(token: string) {
  fireEvent.change(screen.getByLabelText("Admin token"), { target: { value: token } });
  fireEvent.click(screen.getByRole("button", { name: "Sign in" }));
}

describe("Admin", () => {
  it("has the logo and a menu to every page, even before signing in", () => {
    render(<Admin />);
    expect(screen.getByRole("link", { name: "ASTROVA DEPT. home" })).toBeInTheDocument();
    const links = [...document.querySelectorAll(".admin-menu a")].map((a) => a.getAttribute("href"));
    expect(links).toEqual(expect.arrayContaining(["/", "/shop", "/collections", "/shop/men/t-shirts", "/shop/women/shorts"]));
  });

  it("shows metrics in a drop down after signing in", async () => {
    const body = { total: 12, last_7_days: 5, daily: [{ date: "2026-12-26", count: 2 }] };
    // The catalog section asks for products too, so answer each address with its own data
    const fetchMock = vi.fn(async (url: string) => ({ ok: true, status: 200, json: async () => (url === "/api/products" ? [] : body) }));
    vi.stubGlobal("fetch", fetchMock);
    render(<Admin />);
    signIn("secret-token");
    expect(await screen.findByText("Metrics")).toBeInTheDocument();
    expect(screen.getByText("12")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/admin/metrics", {
      headers: { Authorization: "Bearer secret-token" },
    });
  });

  it("shows nothing when the token is wrong", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: false, status: 401 }));
    render(<Admin />);
    signIn("wrong");
    expect(await screen.findByRole("alert")).toHaveTextContent("That token isn't right.");
    expect(screen.queryByText("Metrics")).not.toBeInTheDocument();
  });
});
