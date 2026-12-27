import { render, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import App from "./App";

describe("App", () => {
  it("names the brand and its tagline", () => {
    render(<App />);
    const main = within(screen.getByRole("main")); // the footer repeats the tagline
    expect(main.getByRole("heading", { level: 1, name: "ASTROVA DEPT." })).toBeInTheDocument();
    expect(main.getByText("See beyond reality.")).toBeInTheDocument();
    expect(main.getByRole("link", { name: "Shop Now" })).toHaveAttribute("href", "/shop");
  });

  it("shows the four main links", () => {
    render(<App />);
    const header = within(screen.getByRole("navigation", { name: "Main" })); // the footer repeats them
    for (const name of ["Shop", "Collections", "About", "Vision"]) {
      expect(header.getByRole("link", { name })).toBeInTheDocument();
    }
  });
});
