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

  it("shows the three main choices in the top bar", () => {
    render(<App />);
    const header = within(screen.getByRole("navigation", { name: "Main" }));
    for (const name of ["Men", "Women", "Collections"]) {
      expect(header.getByRole("button", { name })).toBeInTheDocument();
    }
  });
});

describe("Top bar", () => {
  it("sits outside the page wrapper, so it can follow the whole page", () => {
    const { container } = render(<App />);
    const header = container.querySelector("header.header")!;
    expect(header.parentElement).toBe(container);
  });
});
