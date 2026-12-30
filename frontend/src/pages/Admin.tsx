import { useEffect, useState, useSyncExternalStore, type FormEvent } from "react";
import { fetchMetrics, type Metrics } from "../api/admin";
import wordmark from "../assets/wordmark.webp";
import AdminHeader from "../components/AdminHeader";
import Accounts from "./Accounts";
import EditInventory from "./EditInventory";
import EmailList from "./EmailList";
import HeroEditor from "./HeroEditor";
import ManageCatalog from "./ManageCatalog";
import { viewFromHash } from "./adminViews";

const watchHash = (notify: () => void) => {
  window.addEventListener("hashchange", notify);
  return () => window.removeEventListener("hashchange", notify);
};

export default function Admin() {
  const view = useSyncExternalStore(watchHash, () => viewFromHash(window.location.hash));
  const [query, setQuery] = useState("");
  // Kept in memory only: a refresh signs you out, and nothing is left on the computer
  const [password, setPassword] = useState("");
  const [metrics, setMetrics] = useState<Metrics | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [version, setVersion] = useState(0);
  const catalogChanged = () => setVersion((v) => v + 1);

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
      setMetrics(await fetchMetrics(password));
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

  function search(text: string) {
    setQuery(text);
    window.location.hash = "inventory"; // results are the products you can edit
  }

  function signOut() {
    setQuery("");
    setPassword("");
    setMetrics(null);
  }

  return (
    <>
      <AdminHeader signedIn={metrics !== null} view={view} onSearch={search} />
      <main className={metrics ? "admin" : "admin admin--door"}>
        <h1 className="admin__title">
          <img src={wordmark} alt="ASTROVA" width="1600" height="900" />
          <span>Admin</span>
        </h1>

        {!metrics ? (
          <form className="admin__login" onSubmit={handleSubmit}>
            <label htmlFor="password">Password</label>
            <input id="password" type="password" required autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} />
            <button type="submit" disabled={busy}>Sign in</button>
            {error && <p role="alert">{error}</p>}
          </form>
        ) : (
          <>
            <div className="admin__actions">
              <button type="button" onClick={() => { catalogChanged(); void load(); }} disabled={busy}>Refresh</button>
              <button type="button" onClick={signOut}>Sign out</button>
            </div>

            {/* All of these stay loaded and only one shows, so a half typed product isn't lost */}
            <section className="admin__section" hidden={view !== "metrics"}>
              <h2 className="admin__heading">Metrics</h2>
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
            </section>

            <div hidden={view !== "catalog"}>
              <ManageCatalog password={password} version={version} onChange={catalogChanged} />
            </div>
            <div hidden={view !== "inventory"}>
              <EditInventory password={password} version={version} onChange={catalogChanged} query={query} onClearQuery={() => setQuery("")} />
            </div>
            <div hidden={view !== "hero"}>
              <HeroEditor password={password} version={version} />
            </div>
            <div hidden={view !== "emails"}>
              <EmailList password={password} version={version} />
            </div>
            <div hidden={view !== "accounts"}>
              <Accounts password={password} version={version} />
            </div>
          </>
        )}
      </main>
    </>
  );
}
