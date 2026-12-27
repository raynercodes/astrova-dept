import { useEffect, useState, type FormEvent } from "react";
import { deleteCollection, fetchCollections, renameCollection, setProductCollection, type Product } from "../api/products";

interface Props {
  password: string;
  version: number;
  products: Product[];
  onChange: () => void;
}

/** Rename collections and choose which products are in them. */
export default function CollectionsEditor({ password, version, products, onChange }: Props) {
  const [names, setNames] = useState<string[]>([]);
  const [open, setOpen] = useState(""); // which collection is expanded; survives reloads
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetchCollections().then(setNames, (e: Error) => setError(e.message));
  }, [version]);

  async function run(task: () => Promise<void>) {
    setBusy(true);
    setError("");
    try {
      await task();
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function rename(event: FormEvent<HTMLFormElement>, name: string) {
    event.preventDefault();
    const next = String(new FormData(event.currentTarget).get("name") ?? "").trim();
    if (!next || next === name) return;
    void run(async () => {
      await renameCollection(password, name, next);
      setOpen(next);
    });
  }

  function remove(name: string) {
    if (!window.confirm(`Delete the collection "${name}"? Its products stay in your catalog.`)) return;
    void run(() => deleteCollection(password, name));
  }

  return (
    <div className="collections">
      <h3>Collections</h3>
      {error && <p role="alert">{error}</p>}
      {names.length === 0 && <p className="collections__empty">No collections yet. Create one under Manage Catalog.</p>}
      {names.map((name) => {
        const inside = products.filter((p) => p.collection === name);
        const outside = products.filter((p) => p.collection !== name);
        return (
          <details key={name} className="inventory__product" open={open === name}>
            <summary onClick={(e) => { e.preventDefault(); setOpen(open === name ? "" : name); }}>
              {name} ({inside.length} {inside.length === 1 ? "product" : "products"})
            </summary>
            <form className="inline-field" onSubmit={(e) => rename(e, name)}>
              <input name="name" aria-label={`Name of ${name}`} defaultValue={name} maxLength={80} required />
              <button type="submit" disabled={busy}>Rename</button>
            </form>
            <ul className="collections__list">
              {inside.map((p) => (
                <li key={p.id}>
                  <span>{p.name}</span>
                  <button type="button" disabled={busy} aria-label={`Remove ${p.name} from ${name}`}
                    onClick={() => void run(() => setProductCollection(password, p.id, ""))}>Remove</button>
                </li>
              ))}
            </ul>
            <select aria-label={`Add a product to ${name}`} value="" disabled={busy || outside.length === 0}
              onChange={(e) => { const id = e.target.value; void run(() => setProductCollection(password, id, name)); }}>
              <option value="">+ Add a product…</option>
              {outside.map((p) => (
                <option key={p.id} value={p.id}>{p.name}{p.collection ? ` (moves from ${p.collection})` : ""}</option>
              ))}
            </select>
            <button type="button" className="collections__delete" disabled={busy} onClick={() => remove(name)}>Delete collection</button>
          </details>
        );
      })}
    </div>
  );
}
