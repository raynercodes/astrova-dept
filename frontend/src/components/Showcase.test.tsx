import { act, cleanup, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import Showcase, { SLIDE_MS } from "./Showcase";

// Only the active slide is exposed to assistive tech, so this is what a visitor sees.
const visible = () => screen.getByRole("img").getAttribute("alt");
const tick = () => act(() => vi.advanceTimersByTime(SLIDE_MS));
const show = async () => {
  render(<Showcase />);
  await act(() => vi.advanceTimersByTimeAsync(0));
};

describe("Showcase", () => {
  beforeEach(() => {
    vi.useFakeTimers();
    vi.stubGlobal("fetch", async () => new Response("[]"));
  });
  afterEach(() => {
    cleanup();
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it("cycles through every mockup and wraps around", async () => {
    await show();
    expect(visible()).toMatch(/cosmic soul/);
    tick();
    expect(visible()).toMatch(/galaxy logo/);
    tick();
    expect(visible()).toMatch(/cap/);
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });

  it("shows no carousel controls", async () => {
    await show();
    expect(screen.queryByRole("button")).toBeNull();
  });

  it("does not rotate for visitors who prefer reduced motion", async () => {
    vi.stubGlobal("matchMedia", () => ({ matches: true }));
    await show();
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });

  it("rotates what was chosen in admin instead", async () => {
    vi.stubGlobal("fetch", async () => new Response(JSON.stringify([{ name: "a.webp", alt: "Orbit hoodie" }, { name: "b.webp", alt: "Orbit cap" }])));
    await show();
    expect(visible()).toBe("Orbit hoodie");
    expect(screen.getByRole("img")).toHaveAttribute("src", "/api/hero/images/a.webp");
    tick();
    expect(visible()).toBe("Orbit cap");
  });
});
