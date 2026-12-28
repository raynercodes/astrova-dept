import { adminHeaders } from "./admin";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export interface EmailList {
  emails: string[];
  live: boolean; // false = test mode, nothing is really sent
}

export interface Message {
  subject: string;
  body: string;
}

async function call<T>(password: string, path: string, body?: unknown): Promise<T> {
  const response = await fetch(`${API_URL}${path}`, {
    method: body ? "POST" : "GET",
    headers: { ...adminHeaders(password), ...(body ? { "Content-Type": "application/json" } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!response.ok) {
    const failure = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
    throw new Error(failure?.error?.message ?? "Something went wrong with the email list.");
  }
  return (response.status === 204 ? undefined : await response.json()) as T;
}

export async function fetchEmailList(password: string): Promise<EmailList> {
  const list = await call<EmailList>(password, "/admin/subscribers");
  // A wrong address can answer with something else; fail politely instead of blanking the admin page
  if (!Array.isArray(list?.emails)) throw new Error("Couldn't load the email list.");
  return list;
}
export const removeSubscriber = (password: string, email: string) =>
  call<void>(password, "/admin/subscribers/remove", { email });
export const sendTest = (password: string, message: Message, to: string) =>
  call<{ live: boolean }>(password, "/admin/newsletter/test", { ...message, to });
export const sendToEveryone = (password: string, message: Message, expectedCount: number) =>
  call<{ sent: number; failed: number; live: boolean }>(password, "/admin/newsletter/send", {
    ...message,
    expected_count: expectedCount,
  });
