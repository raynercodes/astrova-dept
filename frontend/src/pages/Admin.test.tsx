import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Admin from "./Admin";

afterEach(() => vi.unstubAllGlobals());

function signIn(password: string) {
  fireEvent.change(screen.getByLabelText("Password"), { target: { value: password } });
  fireEvent.click(screen.getByRole("button", { name: "Sign in" }));
}

describe("Admin", () => {
  it("shows the logo, and no menu until signed in", () => {
    render(<Admin />);
    expect(screen.getByRole("link", { name: "ASTROVA DEPT. home" })).toBeInTheDocument();
    expect(screen.queryByLabelText("Admin menu")).not.toBeInTheDocument();
  });

  it("shows one category at a time, picked from the menu", async () => {
    const body = { total: 1, last_7_days: 1, daily: [] };
    vi.stubGlobal("fetch", vi.fn(async (url: string) => ({ ok: true, status: 200, json: async () => (url === "/api/products" ? [] : body) })));
    render(<Admin />);
    signIn("secret");
    const heading = (name: string) => screen.queryByRole("heading", { name });
    await screen.findByLabelText("Admin menu");
    expect(heading("Metrics")).toBeInTheDocument();
    expect(heading("Manage Catalog")).not.toBeInTheDocument();
    const links = [...document.querySelectorAll(".admin-menu a")].map((a) => a.getAttribute("href"));
    expect(links).toEqual(["#metrics", "#catalog", "#inventory", "#hero", "#emails", "#accounts"]); // nothing from the storefront menu
    window.location.hash = "catalog";
    expect(await screen.findByRole("heading", { name: "Manage Catalog" })).toBeInTheDocument();
    expect(heading("Metrics")).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("searchbox", { hidden: true }), { target: { value: "tee" } });
    fireEvent.click(screen.getByRole("button", { name: "Search", hidden: true }));
    expect(await screen.findByRole("heading", { name: "Edit Catalog and Inventory" })).toBeInTheDocument();
    window.location.hash = "";
  });

  it("shows metrics after signing in", async () => {
    const body = { total: 12, last_7_days: 5, daily: [{ date: "2026-12-26", count: 2 }] };
    // The catalog section asks for products too, so answer each address with its own data
    const fetchMock = vi.fn(async (url: string) => ({ ok: true, status: 200, json: async () => (url === "/api/products" ? [] : body) }));
    vi.stubGlobal("fetch", fetchMock);
    render(<Admin />);
    signIn("secret-token");
    expect(await screen.findByRole("heading", { name: "Metrics" })).toBeInTheDocument();
    expect(screen.getByText("12")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/admin/metrics", {
      headers: { Authorization: "Bearer secret-token" },
    });
  });

  it("shows nothing when the password is wrong", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: false, status: 401 }));
    render(<Admin />);
    signIn("wrong");
    expect(await screen.findByRole("alert")).toHaveTextContent("That password isn't right.");
    expect(screen.queryByRole("heading", { name: "Metrics" })).not.toBeInTheDocument();
  });
});
