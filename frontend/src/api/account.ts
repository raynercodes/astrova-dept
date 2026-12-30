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

export interface AccountInfo {
  email: string;
  name: string | null; // null until the "about you" step is done
}

/** Who is logged in, or null. */
export async function currentAccount(): Promise<AccountInfo | null> {
  const response = await send("me");
  if (!response.ok) throw new Error(`Account check failed: ${response.status}`);
  const account = await response.json();
  return account.email ? account : null;
}

/** Signs up or logs in. Throws an Error with a message that's safe to show. */
export async function enter(mode: "signup" | "login", email: string, password: string): Promise<AccountInfo> {
  const response = await send(mode, { email, password });
  if (!response.ok) {
    const problem = await response.json().catch(() => null);
    throw new Error(problem?.error?.message ?? "That didn't go through. Please try again.");
  }
  return response.json();
}

/** The server turned them away for being under the minimum age; the account is gone. */
export class TooYoungError extends Error {}

export async function saveProfile(name: string, birthday: string): Promise<AccountInfo> {
  const response = await send("profile", { name, birthday });
  if (!response.ok) {
    const problem = await response.json().catch(() => null);
    const message = problem?.error?.message ?? "That didn't save. Please try again.";
    if (problem?.error?.code === "too_young") throw new TooYoungError(message);
    throw new Error(message);
  }
  return response.json();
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

export interface MyData {
  email: string;
  name: string | null;
  birthday: string | null;
  can_change_birthday: boolean;
}

async function problem(response: Response): Promise<Error> {
  const body = await response.json().catch(() => null);
  const message = body?.error?.message ?? "That didn't go through. Please try again.";
  return body?.error?.code === "too_young" ? new TooYoungError(message) : new Error(message);
}

/** What the store holds about you, or null if nobody is logged in. */
export async function fetchMyData(): Promise<MyData | null> {
  const response = await send("data");
  if (response.status === 401) return null;
  if (!response.ok) throw await problem(response);
  return response.json();
}

export async function updateDetails(name: string, birthday: string): Promise<MyData> {
  const response = await send("details", { name, birthday });
  if (!response.ok) throw await problem(response);
  return response.json();
}

export async function stopEmails(): Promise<void> {
  const response = await send("unsubscribe", {});
  if (!response.ok) throw await problem(response);
}

export async function deleteAccount(password: string): Promise<void> {
  const response = await send("delete", { password });
  if (!response.ok) throw await problem(response);
}
