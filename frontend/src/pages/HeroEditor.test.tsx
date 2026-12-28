import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import HeroEditor from "./HeroEditor";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("HeroEditor", () => {
  it("saves a chosen collection", async () => {
    const calls = vi.fn(async (url: string, init?: RequestInit) =>
      new Response(JSON.stringify(
        url.endsWith("/collections") ? ["Orbit"]
          : init?.method === "PUT" ? { source: "collection", collection: "Orbit", images: [] }
          : { source: "default", collection: "", images: [] },
      )));
    vi.stubGlobal("fetch", calls);
    render(<HeroEditor password="pw" version={0} />);
    await waitFor(() => expect(screen.getByRole("radio", { name: "A collection" })).toBeEnabled());
    fireEvent.click(screen.getByRole("radio", { name: "A collection" }));
    const save = screen.getByRole("button", { name: "Save hero" });
    expect(save).toBeDisabled();
    await screen.findByRole("option", { name: "Orbit" });
    fireEvent.change(screen.getByRole("combobox"), { target: { value: "Orbit" } });
    fireEvent.click(save);
    expect(await screen.findByRole("status")).toHaveTextContent("Saved");
    const put = calls.mock.calls.find(([, init]) => init?.method === "PUT")!;
    expect(JSON.parse(String(put[1]!.body))).toEqual({ source: "collection", collection: "Orbit" });
  });
});
