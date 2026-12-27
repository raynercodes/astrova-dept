// "/api" is forwarded to the backend by Vite (see vite.config.ts)
const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

/** Sends a signup. Throws if the server didn't accept it. */
export async function subscribe(email: string, website: string): Promise<void> {
  const response = await fetch(`${API_URL}/subscribe`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, website }),
  });
  if (!response.ok) throw new Error(`Signup failed: ${response.status}`);
}
