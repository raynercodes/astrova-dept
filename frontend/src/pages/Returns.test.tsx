import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  window.history.pushState({}, "", "/");
});

describe("Return & Refund Policy", () => {
  it("is linked in the footer under Customer Services", () => {
    render(<App />);
    expect(screen.getByRole("heading", { name: "Customer Services" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Return & Refund Policy" })).toHaveAttribute("href", "/returns");
  });

  it("opens at /returns with every term and a real email address", () => {
    window.history.pushState({}, "", "/returns");
    render(<App />);
    const page = screen.getByRole("main").textContent!;
    for (const term of ["14 days of delivery", "7 days of delivery", "5–10 business days", "non-refundable",
      "Unauthorized returns may not be accepted", "subject to product availability"]) {
      expect(page).toContain(term);
    }
    expect(page).not.toContain("[");
    expect(page).not.toContain("Final Sale");
    for (const link of screen.getAllByRole("link", { name: "support@astrovadept.com" })) {
      expect(link).toHaveAttribute("href", "mailto:support@astrovadept.com");
    }
  });
});
