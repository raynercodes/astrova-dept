import type { CategorySlug } from "../navigation";
import { adminHeaders } from "./admin";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export type Department = "men" | "women" | "unisex";

export interface Variant {
  size: string;
  color: string;
  quantity: number;
}

export interface ProductChanges {
  name: string;
  price: string;
  sizes: string[];
  colors: string[];
  inventory: Variant[];
}

export const stockOf = (product: Product, size: string, color: string): number =>
  product.inventory?.find((v) => v.size === size && v.color === color)?.quantity ?? 0;

export interface Product {
  id: string;
  name: string;
  department: Department;
  category: CategorySlug;
  price_cents: number;
  sizes: string[];
  colors: string[];
  collection: string;
  images: string[];
  image_colors?: string[]; // same order as images; "" is a photo for any color
  inventory: Variant[];
}

export const imageUrl = (name: string): string => `${API_URL}/products/images/${encodeURIComponent(name)}`;

export const formatPrice = (cents: number): string =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(cents / 100);

export async function fetchProducts(filters: Record<string, string> = {}): Promise<Product[]> {
  const query = new URLSearchParams(filters).toString();
  const response = await fetch(`${API_URL}/products${query ? `?${query}` : ""}`);
  if (!response.ok) throw new Error("The shop isn't available right now.");
  const body: unknown = await response.json();
  // A wrong address can answer with something else; fail politely instead of crashing the page
  if (!Array.isArray(body)) throw new Error("The shop isn't available right now.");
  return body as Product[];
}

/** The server's own message is shown, so the admin knows which field to fix. */
async function failure(response: Response, fallback: string): Promise<Error> {
  const body = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
  return new Error(body?.error?.message ?? fallback);
}

export async function createProduct(password: string, form: FormData): Promise<Product> {
  const response = await fetch(`${API_URL}/admin/products`, {
    method: "POST",
    headers: adminHeaders(password), // the browser sets the upload's Content-Type itself
    body: form,
  });
  if (!response.ok) throw await failure(response, "Couldn't save the product.");
  return (await response.json()) as Product;
}

export async function deleteProduct(password: string, id: string): Promise<void> {
  const response = await fetch(`${API_URL}/admin/products/${encodeURIComponent(id)}`, {
    method: "DELETE",
    headers: adminHeaders(password),
  });
  if (!response.ok) throw await failure(response, "Couldn't delete the product.");
}

/** Returns the Stripe payment page to go to. Only choices are sent; the server sets prices. */
export async function startCheckout(
  lines: readonly { productId: string; size: string; color: string; quantity: number }[],
): Promise<string> {
  const response = await fetch(`${API_URL}/checkout`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      items: lines.map(({ productId, size, color, quantity }) => ({ product_id: productId, size, color, quantity })),
    }),
  });
  if (!response.ok) throw await failure(response, "Checkout isn't available right now.");
  return ((await response.json()) as { url: string }).url;
}

export async function updateProduct(password: string, id: string, changes: ProductChanges): Promise<Product> {
  const response = await fetch(`${API_URL}/admin/products/${encodeURIComponent(id)}`, {
    method: "PATCH",
    headers: { ...adminHeaders(password), "Content-Type": "application/json" },
    body: JSON.stringify(changes),
  });
  if (!response.ok) throw await failure(response, "Couldn't save the changes.");
  return (await response.json()) as Product;
}

export async function fetchCollections(): Promise<string[]> {
  const response = await fetch(`${API_URL}/collections`);
  const body: unknown = response.ok ? await response.json() : null;
  if (!Array.isArray(body) || !body.every((n) => typeof n === "string")) throw new Error("Couldn't load collections.");
  return body;
}

async function adminJson(password: string, path: string, method: string, body?: unknown): Promise<void> {
  const response = await fetch(`${API_URL}/admin/${path}`, {
    method,
    headers: { ...adminHeaders(password), ...(body ? { "Content-Type": "application/json" } : {}) },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  if (!response.ok) throw await failure(response, "Couldn't update the collection.");
}

export const createCollection = (password: string, name: string) =>
  adminJson(password, "collections", "POST", { name });

export const renameCollection = (password: string, name: string, newName: string) =>
  adminJson(password, "collections", "PATCH", { name, new_name: newName });

export const deleteCollection = (password: string, name: string) =>
  adminJson(password, `collections?${new URLSearchParams({ name })}`, "DELETE");

/** An empty collection name takes the product out. */
export const setProductCollection = (password: string, id: string, collection: string) =>
  adminJson(password, `products/${encodeURIComponent(id)}/collection`, "PUT", { collection });

/** The photos uploaded for one color, first one first. Empty color: the untagged photos. */
export const photosFor = (product: Product, color: string): string[] =>
  product.images.filter((_, i) => (product.image_colors?.[i] ?? "") === color);

async function changePhotos(password: string, path: string, method: string, body?: FormData): Promise<void> {
  const response = await fetch(`${API_URL}/admin/products/${path}`, {
    method,
    headers: adminHeaders(password),
    ...(body ? { body } : {}),
  });
  if (!response.ok) throw await failure(response, "Couldn't update the photos.");
}

export function addProductPhotos(password: string, id: string, color: string, files: File[]): Promise<void> {
  const form = new FormData();
  form.append("color", color);
  files.forEach((file) => form.append("images", file));
  return changePhotos(password, `${encodeURIComponent(id)}/images`, "POST", form);
}

export const makeMainPhoto = (password: string, id: string, name: string) =>
  changePhotos(password, `${encodeURIComponent(id)}/images/${encodeURIComponent(name)}/main`, "PUT");

export const deleteProductPhoto = (password: string, id: string, name: string) =>
  changePhotos(password, `${encodeURIComponent(id)}/images/${encodeURIComponent(name)}`, "DELETE");
