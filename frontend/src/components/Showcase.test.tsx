import { act, cleanup, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import Showcase, { SLIDE_MS } from "./Showcase";

// Only the active slide is exposed to assistive tech, so this is what a visitor sees.
const visible = () => screen.getByRole("img").getAttribute("alt");
const tick = () => act(() => vi.advanceTimersByTime(SLIDE_MS));

describe("Showcase", () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => {
    cleanup();
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it("cycles through every mockup and wraps around", () => {
    render(<Showcase />);
    expect(visible()).toMatch(/cosmic soul/);
    tick();
    expect(visible()).toMatch(/galaxy logo/);
    tick();
    expect(visible()).toMatch(/cap/);
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });

  it("shows no carousel controls", () => {
    render(<Showcase />);
    expect(screen.queryByRole("button")).toBeNull();
  });

  it("does not rotate for visitors who prefer reduced motion", () => {
    vi.stubGlobal("matchMedia", () => ({ matches: true }));
    render(<Showcase />);
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });
});
