import { describe, expect, it } from "vitest";
import html from "../index.html?raw";
import manifest from "../public/site.webmanifest?raw";

// File names that really exist in public/ (Vite lists them without loading them)
const published = Object.keys(import.meta.glob("../public/*", { query: "?url" })).map(
  (path) => path.replace("../public", ""),
);

describe("brand assets", () => {
  it("has every icon and share image that index.html points to", () => {
    const paths = [...html.matchAll(/(?:href|content)="(\/[^"]+\.(?:ico|png|webmanifest))"/g)].map((m) => m[1]);
    expect(paths.length).toBeGreaterThanOrEqual(8); // guards against the pattern matching nothing
    for (const path of paths) expect(published).toContain(path);
  });

  it("has every icon listed in the web manifest", () => {
    const { icons } = JSON.parse(manifest) as { icons: { src: string }[] };
    expect(icons.length).toBeGreaterThan(0);
    for (const { src } of icons) expect(published).toContain(src);
  });
});
