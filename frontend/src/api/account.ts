// "/api" is forwarded to the backend by Vite (see vite.config.ts)
const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

async function send(path: string, body?: object): Promise<Response> {
  return fetch(`${API_URL}/account/${path}`, {
    method: body ? "POST" : "GET",
    headers: body ? { "Content-Type": "application/json" } : undefined,
    body: body ? JSON.stringify(body) : undefined,
    credentials: "same-origin", // sends the session cookie; scripts can't read it
  });
}

/** The logged-in email, or null. */
export async function currentAccount(): Promise<string | null> {
  const response = await send("me");
  if (!response.ok) throw new Error(`Account check failed: ${response.status}`);
  return (await response.json()).email ?? null;
}

/** Signs up or logs in. Throws an Error with a message that's safe to show. */
export async function enter(mode: "signup" | "login", email: string, password: string): Promise<string> {
  const response = await send(mode, { email, password });
  if (!response.ok) {
    const problem = await response.json().catch(() => null);
    throw new Error(problem?.error?.message ?? "That didn't go through. Please try again.");
  }
  return (await response.json()).email;
}

export async function logOut(): Promise<void> {
  const response = await send("logout", {});
  if (!response.ok) throw new Error(`Logout failed: ${response.status}`);
}

export interface OrderItem {
  name: string;
  details: string;
  unit_amount_cents: number;
  quantity: number;
}

export interface Order {
  number: string;
  placed_at: string;
  total_cents: number;
  items: OrderItem[];
}

/** This account's paid orders, newest first, or null if nobody is logged in. */
export async function fetchOrders(): Promise<Order[] | null> {
  const response = await send("orders");
  if (response.status === 401) return null;
  if (!response.ok) throw new Error(`Orders failed: ${response.status}`);
  return (await response.json()).orders;
}
