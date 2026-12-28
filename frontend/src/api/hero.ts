import { adminHeaders } from "./admin";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export type HeroSource = "default" | "collection" | "custom";

export interface HeroSettings {
  source: HeroSource;
  collection: string;
  images: string[]; // your uploaded mock ups
}

export interface Slide {
  name: string;
  alt: string;
}

export const heroImageUrl = (name: string): string => `${API_URL}/hero/images/${encodeURIComponent(name)}`;

/** An empty list means "show the built-in mock ups". */
export async function fetchSlides(): Promise<Slide[]> {
  const response = await fetch(`${API_URL}/hero`);
  const body: unknown = response.ok ? await response.json() : [];
  return Array.isArray(body) ? (body as Slide[]) : [];
}

async function call(password: string, path: string, init: RequestInit = {}): Promise<HeroSettings> {
  const response = await fetch(`${API_URL}/admin/hero${path}`, {
    ...init,
    headers: { ...adminHeaders(password), ...init.headers },
  });
  if (!response.ok) {
    const failure = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
    throw new Error(failure?.error?.message ?? "Couldn't update the hero.");
  }
  return (await response.json()) as HeroSettings;
}

export const fetchHeroSettings = (password: string) => call(password, "");
export const chooseHero = (password: string, source: HeroSource, collection: string) =>
  call(password, "", {
    method: "PUT",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ source, collection }),
  });
export function uploadHeroImages(password: string, files: File[]) {
  const form = new FormData();
  for (const file of files) form.append("images", file);
  return call(password, "/images", { method: "POST", body: form }); // the browser sets Content-Type
}
export const deleteHeroImage = (password: string, name: string) =>
  call(password, `/images/${encodeURIComponent(name)}`, { method: "DELETE" });
