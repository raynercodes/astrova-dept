import { act, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Footer from "./Footer";

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
});

function signUp(email: string) {
  fireEvent.change(screen.getByRole("textbox", { name: "Email address" }), { target: { value: email } });
  fireEvent.click(screen.getByRole("button", { name: "Join" }));
}

describe("Footer", () => {
  it("links to the three socials safely", () => {
    render(<Footer />);
    const expected = {
      Instagram: "https://www.instagram.com/astrovadept/",
      TikTok: "https://www.tiktok.com/@astrovadept",
      Pinterest: "https://www.pinterest.com/astrovadept",
    };
    for (const [name, href] of Object.entries(expected)) {
      const link = screen.getByRole("link", { name });
      expect(link).toHaveAttribute("href", href);
      expect(link).toHaveAttribute("rel", "noopener noreferrer");
    }
  });

  it("shows the current year in the copyright line", () => {
    vi.useFakeTimers({ toFake: ["Date"] });
    for (const year of [2026, 2027]) {
      vi.setSystemTime(new Date(year, 5, 1));
      const { unmount } = render(<Footer />);
      expect(screen.getByText(`© ${year} ASTROVA DEPT. All rights reserved.`)).toBeInTheDocument();
      unmount();
    }
  });

  it("has an icon beside each social", () => {
    render(<Footer />);
    expect(screen.getByRole("heading", { name: "FOLLOW US" })).toBeInTheDocument();
    for (const name of ["Instagram", "TikTok", "Pinterest"]) {
      expect(screen.getByRole("link", { name }).querySelector("svg path")).toHaveAttribute("d");
    }
  });

  it("sends the email and confirms", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true });
    vi.stubGlobal("fetch", fetchMock);
    render(<Footer />);
    signUp("fan@example.com");
    expect(await screen.findByText("You're in.")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/subscribe", expect.objectContaining({
      method: "POST",
      body: JSON.stringify({ email: "fan@example.com", website: "" }),
    }));
  });

  it("shows an error and keeps the email when the server fails", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: false, status: 503 }));
    render(<Footer />);
    signUp("fan@example.com");
    expect(await screen.findByText("That didn't go through. Please try again.")).toBeInTheDocument();
    expect(screen.getByRole("textbox", { name: "Email address" })).toHaveValue("fan@example.com");
  });

  it("stays hidden until scrolled into view", () => {
    let scrollIntoView = () => {};
    vi.stubGlobal("IntersectionObserver", class {
      constructor(callback: (entries: { isIntersecting: boolean }[]) => void) {
        scrollIntoView = () => callback([{ isIntersecting: true }]);
      }
      observe() {}
      disconnect() {}
    });
    render(<Footer />);
    const footer = screen.getByRole("contentinfo");
    expect(footer).toHaveClass("footer--waiting");
    act(() => scrollIntoView());
    expect(footer).not.toHaveClass("footer--waiting");
  });

  it("shows the icon mark, and keeps the email address on the Contact Us page", () => {
    render(<Footer />);
    expect(screen.getByRole("img", { name: "ASTROVA DEPT." })).toBeInTheDocument();
    expect(screen.queryByText("ASTROVA DEPT.")).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "support@astrovadept.com" })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Contact Us" })).toHaveAttribute("href", "/contact");
  });

  it("lists Shop, Collections and About under Explore", () => {
    render(<Footer />);
    const explore = screen.getByRole("navigation", { name: "Footer" });
    expect([...explore.querySelectorAll("a")].map((a) => a.textContent)).toEqual(["Shop", "Collections", "About"]);
  });

  it("shows the socials as icons only, and links both policies", () => {
    render(<Footer />);
    for (const name of ["Instagram", "TikTok", "Pinterest"]) {
      expect(screen.getByRole("link", { name })).toHaveTextContent("");
    }
    expect(screen.getByRole("link", { name: "Privacy Policy" })).toHaveAttribute("href", "/privacy");
    expect(screen.getByRole("link", { name: "Terms of Use" })).toHaveAttribute("href", "/terms");
  });
});
