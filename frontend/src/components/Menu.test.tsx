import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import { setAnimations } from "../preferences";
import Menu from "./Menu";

afterEach(() => {
  cleanup();
  setAnimations(true);
});

const openMenu = () => {
  render(<Menu />);
  fireEvent.click(screen.getByRole("button", { name: "Open menu" }));
};

describe("Menu", () => {
  it("opens with search, both departments, collections and settings", () => {
    openMenu();
    expect(screen.getByRole("searchbox", { name: "Search products" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Search" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Home" })).toHaveAttribute("href", "/");
    for (const text of ["Men", "Women", "Collections", "Site settings"]) {
      expect(screen.getByText(text)).toBeInTheDocument();
    }
    const links = [...document.querySelectorAll("a")].map((a) => a.getAttribute("href"));
    for (const d of ["men", "women"]) {
      for (const c of ["t-shirts", "hoodies-jackets", "pants", "shorts"]) {
        expect(links).toContain(`/shop/${d}/${c}`);
      }
    }
  });

  it("slides out on Escape and returns focus to the menu button", async () => {
    openMenu();
    fireEvent.keyDown(window, { key: "Escape" });
    expect(document.querySelector(".drawer--closing")).not.toBeNull();
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
    expect(screen.getByRole("button", { name: "Open menu" })).toHaveFocus();
  });

  it("lets a visitor switch animations off", () => {
    openMenu();
    fireEvent.click(screen.getByText("Site settings"));
    fireEvent.click(screen.getByText("Animations: On"));
    expect(screen.getByText("Animations: Off")).toBeInTheDocument();
  });
});
