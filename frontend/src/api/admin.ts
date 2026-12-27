const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export interface Metrics {
  total: number;
  last_7_days: number;
  daily: { date: string; count: number }[];
}

/** The server checks the token; the page never decides who is an admin. */
export async function fetchMetrics(token: string): Promise<Metrics> {
  const response = await fetch(`${API_URL}/admin/metrics`, {
    headers: { Authorization: `Bearer ${token}` }, // a header, never the URL (URLs get logged)
  });
  if (response.status === 401) throw new Error("That token isn't right.");
  if (response.status === 503) throw new Error("Admin isn't set up on the server yet.");
  if (!response.ok) throw new Error("Couldn't load metrics.");
  return (await response.json()) as Metrics;
}
