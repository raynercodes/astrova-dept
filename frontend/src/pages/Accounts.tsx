import { useEffect, useState, type FormEvent } from "react";
import {
  fetchAccountOrders,
  fetchAccounts,
  removeAccount,
  signOutAccount,
  updateAccount,
  type CustomerAccount,
  type CustomerOrder,
} from "../api/admin-accounts";

interface Props {
  password: string;
  version: number; // changes when the admin presses Refresh
}

// Only one account is open at a time, either being edited or showing orders
type Open =
  | { email: string; mode: "edit"; name: string; birthday: string }
  | { email: string; mode: "orders"; orders: CustomerOrder[] }
  | null;

const money = (cents: number) => `$${(cents / 100).toFixed(2)}`;

export default function Accounts({ password, version }: Props) {
  const [accounts, setAccounts] = useState<CustomerAccount[] | null>(null);
  const [search, setSearch] = useState("");
  const [open, setOpen] = useState<Open>(null);
  const [status, setStatus] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const reload = async () => setAccounts(await fetchAccounts(password));

  async function run(work: () => Promise<string>) {
    setBusy(true);
    setStatus("");
    setError("");
    try {
      setStatus(await work());
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  useEffect(() => {
    reload().catch((e: Error) => setError(e.message));
  }, [password, version]);

  const wanted = search.trim().toLowerCase();
  const shown = (accounts ?? []).filter((a) => `${a.name ?? ""} ${a.email}`.toLowerCase().includes(wanted));
  const total = accounts?.length ?? 0;

  function save(event: FormEvent) {
    event.preventDefault();
    if (open?.mode !== "edit") return;
    void run(async () => {
      const done = await updateAccount(password, open.email, open.name.trim(), open.birthday);
      setOpen(null);
      await reload();
      return done.message;
    });
  }

  const showOrders = (email: string) =>
    run(async () => {
      setOpen({ email, mode: "orders", orders: await fetchAccountOrders(password, email) });
      return "";
    });

  function signOutEverywhere(email: string) {
    if (!window.confirm(`Sign ${email} out on every device?`)) return;
    void run(async () => (await signOutAccount(password, email)).message);
  }

  function remove(email: string) {
    if (!window.confirm(`Permanently delete ${email}, with their order history and email list entry? This can't be undone.`))
      return;
    void run(async () => {
      const done = await removeAccount(password, email);
      setOpen(null);
      await reload();
      return done.message;
    });
  }

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Accounts</h2>
      <div className="admin__body accounts">
        <label className="accounts__search">
          Search by name or email
          <input type="text" value={search} onChange={(e) => setSearch(e.target.value)} />
        </label>
        <p className="admin__note">
          {total} {total === 1 ? "account" : "accounts"}. Passwords are scrambled and can't be seen by anyone.
        </p>
        {status && <p role="status">{status}</p>}
        {error && <p role="alert">{error}</p>}

        <ul>
          {shown.map((account) => (
            <li key={account.email}>
              <p className="accounts__name">{account.name ?? "No name yet"}</p>
              <p>{account.email}</p>
              <p className="admin__note">
                Joined {account.joined} · Birthday {account.birthday ?? "not given"} ·{" "}
                {account.on_email_list ? "On email list" : "Not on email list"}
              </p>
              <div className="accounts__actions">
                <button type="button" disabled={busy} aria-label={`Edit ${account.email}`}
                  onClick={() => setOpen({ email: account.email, mode: "edit", name: account.name ?? "", birthday: account.birthday ?? "" })}>
                  Edit
                </button>
                <button type="button" disabled={busy} aria-label={`Orders for ${account.email}`} onClick={() => void showOrders(account.email)}>
                  Orders
                </button>
                <button type="button" disabled={busy} aria-label={`Sign out ${account.email}`} onClick={() => signOutEverywhere(account.email)}>
                  Sign Out
                </button>
                <button type="button" className="accounts__delete" disabled={busy} aria-label={`Delete ${account.email}`} onClick={() => remove(account.email)}>
                  Delete
                </button>
              </div>

              {open?.email === account.email && open.mode === "edit" && (
                <form className="accounts__panel" onSubmit={save}>
                  <label>Name<input required maxLength={80} value={open.name} onChange={(e) => setOpen({ ...open, name: e.target.value })} /></label>
                  <label>Birthday<input type="date" required min="1900-01-01" value={open.birthday} onChange={(e) => setOpen({ ...open, birthday: e.target.value })} /></label>
                  <div className="accounts__actions">
                    <button type="submit" disabled={busy}>Save</button>
                    <button type="button" onClick={() => setOpen(null)}>Cancel</button>
                  </div>
                </form>
              )}

              {open?.email === account.email && open.mode === "orders" && (
                <div className="accounts__panel">
                  {open.orders.length === 0 && <p>No paid orders.</p>}
                  {open.orders.map((order) => (
                    <div key={order.number}>
                      <p className="accounts__name">{order.number} · {money(order.total_cents)} · {order.placed_at.slice(0, 10)}</p>
                      {order.items.map((item, i) => (
                        <p key={i}>{item.quantity} × {item.name} ({item.size})</p>
                      ))}
                    </div>
                  ))}
                  <div className="accounts__actions">
                    <button type="button" onClick={() => setOpen(null)}>Close</button>
                  </div>
                </div>
              )}
            </li>
          ))}
        </ul>
        {accounts && total > 0 && shown.length === 0 && <p>No account matches that.</p>}
      </div>
    </section>
  );
}
