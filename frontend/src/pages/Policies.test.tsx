import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  window.history.pushState({}, "", "/");
});

function textAt(path: string): string {
  window.history.pushState({}, "", path);
  render(<App />);
  return screen.getByRole("main").textContent!;
}

describe("Policies", () => {
  it("explains the birthday and the under 13 rule in the privacy policy", () => {
    const page = textAt("/privacy");
    for (const fact of ["name and birthday", "check your age", "under 13", "do not sell", "Stripe"]) {
      expect(page).toContain(fact);
    }
  });

  it("states both age rules in the terms", () => {
    const page = textAt("/terms");
    expect(page).toContain("at least 13");
    expect(page).toContain("birthday discounts");
    expect(page).toContain("under 18, you need a parent or guardian's permission");
  });
});
