import { cleanup, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  window.history.pushState({}, "", "/");
});

describe("Contact Us", () => {
  it("is linked in the footer under Customer Services", () => {
    render(<App />);
    const services = within(screen.getByRole("navigation", { name: "Customer Services" }));
    expect(services.getByRole("link", { name: "Contact Us" })).toHaveAttribute("href", "/contact");
  });

  it("has an Email Us button and shows the address", () => {
    window.history.pushState({}, "", "/contact");
    render(<App />);
    const page = within(screen.getByRole("main"));
    expect(page.getByRole("link", { name: "Email Us" })).toHaveAttribute("href", "mailto:support@astrovadept.com");
    expect(page.getByText("support@astrovadept.com")).toBeInTheDocument();
  });
});
