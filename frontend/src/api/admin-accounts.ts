import { adminHeaders } from "./admin";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export interface CustomerAccount {
  email: string;
  name: string | null;
  birthday: string | null;
  joined: string;
  on_email_list: boolean;
}

export interface CustomerOrder {
  number: string;
  placed_at: string;
  total_cents: number;
  items: { name: string; size: string; unit_amount_cents: number; quantity: number }[];
}

/** Email goes in the body, never the URL, because URLs get logged. */
async function call<T>(password: string, path: string, body?: unknown): Promise<T> {
  const response = await fetch(`${API_URL}/admin/accounts${path}`, {
    method: body ? "POST" : "GET",
    headers: { ...adminHeaders(password), ...(body ? { "Content-Type": "application/json" } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!response.ok) {
    const failure = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
    throw new Error(failure?.error?.message ?? "Something went wrong with accounts.");
  }
  return (await response.json()) as T;
}

export async function fetchAccounts(password: string): Promise<CustomerAccount[]> {
  const reply = await call<{ accounts: CustomerAccount[] }>(password, "");
  if (!Array.isArray(reply?.accounts)) throw new Error("Couldn't load accounts.");
  return reply.accounts;
}
export const fetchAccountOrders = async (password: string, email: string) =>
  (await call<{ orders: CustomerOrder[] }>(password, "/orders", { email })).orders;
export const updateAccount = (password: string, email: string, name: string, birthday: string) =>
  call<{ message: string }>(password, "/update", { email, name, birthday });
export const signOutAccount = (password: string, email: string) =>
  call<{ message: string }>(password, "/signout", { email });
export const removeAccount = (password: string, email: string) =>
  call<{ message: string }>(password, "/delete", { email });
