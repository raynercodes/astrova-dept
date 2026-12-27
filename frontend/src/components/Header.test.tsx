import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Header from "./Header";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Header", () => {
  it("shows Men, Women and Collections, with options on demand", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => [{ collection: "Orbit" }, { collection: "" }] }));
    render(<Header />);
    expect(screen.queryByRole("link", { name: "Pants" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Men" }));
    expect(screen.getByRole("link", { name: "Pants" })).toHaveAttribute("href", "/shop/men/pants");
    fireEvent.click(screen.getByRole("button", { name: "Women" }));
    expect(screen.getByRole("link", { name: "All Women" })).toHaveAttribute("href", "/shop/women");
    fireEvent.click(screen.getByRole("button", { name: "Collections" }));
    expect(await screen.findByRole("link", { name: "Orbit" })).toHaveAttribute("href", "/collections?name=Orbit");
    fireEvent.keyDown(window, { key: "Escape" });
    expect(screen.queryByRole("link", { name: "Orbit" })).not.toBeInTheDocument();
  });

  it("opens a search box from the search icon and closes it with Escape", () => {
    render(<Header />);
    expect(screen.queryByRole("searchbox")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Search" }));
    expect(screen.getByRole("searchbox", { name: "Search products" })).toHaveFocus();
    fireEvent.keyDown(window, { key: "Escape" });
    expect(screen.queryByRole("searchbox")).not.toBeInTheDocument();
  });
});
