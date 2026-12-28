import { cleanup, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  window.history.pushState({}, "", "/");
});

describe("About page", () => {
  it("opens at /about with the story and the tagline", () => {
    window.history.pushState({}, "", "/about");
    render(<App />);
    expect(screen.getByRole("heading", { name: "About ASTROVA" })).toBeInTheDocument();
    expect(screen.getByText(/near-death experiences \(NDEs\)/)).toBeInTheDocument();
    expect(screen.getByText("See beyond reality.")).toBeInTheDocument();
  });

  it("is linked from the footer, not the desktop top bar", () => {
    render(<App />);
    expect(screen.getByRole("link", { name: "About" })).toHaveAttribute("href", "/about");
    expect(within(screen.getByRole("navigation", { name: "Main" })).queryByText("About")).not.toBeInTheDocument();
  });
});
