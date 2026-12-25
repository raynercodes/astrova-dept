import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import App from "./App";

describe("App", () => {
  it("names the brand and its tagline", () => {
    render(<App />);
    expect(screen.getByRole("heading", { level: 1, name: "ASTROVA DEPT." })).toBeInTheDocument();
    expect(screen.getByText("See beyond reality.")).toBeInTheDocument();
  });

  it("shows the four main links", () => {
    render(<App />);
    for (const name of ["Shop", "Collections", "About", "Vision"]) {
      expect(screen.getByRole("link", { name })).toBeInTheDocument();
    }
  });
});
