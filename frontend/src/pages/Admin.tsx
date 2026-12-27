import { useEffect, useState, type FormEvent } from "react";
import { fetchMetrics, type Metrics } from "../api/admin";
import AdminHeader from "../components/AdminHeader";
import ManageCatalog from "./ManageCatalog";

export default function Admin() {
  // Kept in memory only: a refresh signs you out, and nothing is left on the computer
  const [token, setToken] = useState("");
  const [metrics, setMetrics] = useState<Metrics | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    // Ask search engines not to list this page
    const meta = document.createElement("meta");
    meta.name = "robots";
    meta.content = "noindex";
    document.head.append(meta);
    return () => meta.remove();
  }, []);

  async function load() {
    setBusy(true);
    setError("");
    try {
      setMetrics(await fetchMetrics(token));
    } catch (e) {
      setMetrics(null);
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    void load();
  }

  function signOut() {
    setToken("");
    setMetrics(null);
  }

  return (
    <>
      <AdminHeader />
      <main className="admin">
        <h1 className="admin__title">ASTROVA Admin</h1>

        {!metrics ? (
          <form className="admin__login" onSubmit={handleSubmit}>
            <label htmlFor="token">Admin token</label>
            <input id="token" type="password" required autoComplete="off" value={token} onChange={(e) => setToken(e.target.value)} />
            <button type="submit" disabled={busy}>Sign in</button>
            {error && <p role="alert">{error}</p>}
          </form>
        ) : (
          <>
            <div className="admin__actions">
              <button type="button" onClick={() => void load()} disabled={busy}>Refresh</button>
              <button type="button" onClick={signOut}>Sign out</button>
            </div>

            {/* <details> is the browser's own drop down: keyboard friendly with no extra code */}
            <details className="admin__section">
              <summary>Metrics</summary>
              <dl className="admin__cards">
                <div><dt>Total signups</dt><dd>{metrics.total}</dd></div>
                <div><dt>Last 7 days</dt><dd>{metrics.last_7_days}</dd></div>
                <div><dt>Today</dt><dd>{metrics.daily.at(-1)?.count ?? 0}</dd></div>
              </dl>
              <table className="admin__table">
                <caption>Signups per day, last 14 days (UTC)</caption>
                <thead><tr><th scope="col">Date</th><th scope="col">Signups</th></tr></thead>
                <tbody>
                  {[...metrics.daily].reverse().map((day) => (
                    <tr key={day.date}><td>{day.date}</td><td>{day.count}</td></tr>
                  ))}
                </tbody>
              </table>
            </details>

            <ManageCatalog token={token} />
          </>
        )}
      </main>
    </>
  );
}
