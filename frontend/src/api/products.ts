import type { CategorySlug } from "../navigation";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export type Department = "men" | "women" | "unisex";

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

export async function createProduct(token: string, form: FormData): Promise<Product> {
  const response = await fetch(`${API_URL}/admin/products`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}` }, // the browser sets the upload's Content-Type itself
    body: form,
  });
  if (!response.ok) throw await failure(response, "Couldn't save the product.");
  return (await response.json()) as Product;
}

export async function deleteProduct(token: string, id: string): Promise<void> {
  const response = await fetch(`${API_URL}/admin/products/${encodeURIComponent(id)}`, {
    method: "DELETE",
    headers: { Authorization: `Bearer ${token}` },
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
