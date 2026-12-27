const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export interface Metrics {
  total: number;
  last_7_days: number;
  daily: { date: string; count: number }[];
}

/** Sent as a header, never in the URL (URLs get logged). Encoded so any character works. */
export const adminHeaders = (password: string): Record<string, string> => ({
  Authorization: `Bearer ${encodeURIComponent(password)}`,
});

/** The server checks the token; the page never decides who is an admin. */
export async function fetchMetrics(password: string): Promise<Metrics> {
  const response = await fetch(`${API_URL}/admin/metrics`, {
    headers: adminHeaders(password),
  });
  if (response.status === 401) throw new Error("That password isn't right.");
  if (response.status === 503) throw new Error("Admin isn't set up on the server yet.");
  if (!response.ok) throw new Error("Couldn't load metrics.");
  return (await response.json()) as Metrics;
}
