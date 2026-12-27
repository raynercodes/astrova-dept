import { useEffect, useState, type FormEvent } from "react";
import ColorField from "../components/ColorField";
import CollectionsEditor from "./CollectionsEditor";
import SavedPhotos from "./SavedPhotos";
import { fetchProducts, stockOf, updateProduct, type Product } from "../api/products";

const splitList = (value: string): string[] => [...new Set(value.split(",").map((v) => v.trim()).filter(Boolean))];
const key = (size: string, color: string): string => JSON.stringify([size, color]);

interface EditorProps {
  product: Product;
  password: string;
  onChange: () => void;
}

function ProductEditor({ product, password, onChange }: EditorProps) {
  const [name, setName] = useState(product.name);
  const [price, setPrice] = useState((product.price_cents / 100).toFixed(2));
  const [sizeText, setSizeText] = useState(product.sizes.join(", "));
  const [colorText, setColorText] = useState(product.colors.join(", "));
  // Counts are kept as text so a box can be emptied while typing
  const [counts, setCounts] = useState<Record<string, string>>(() =>
    Object.fromEntries(
      product.sizes.flatMap((s) => product.colors.map((c) => [key(s, c), String(stockOf(product, s, c))])),
    ),
  );
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const sizes = splitList(sizeText);
  const colors = splitList(colorText);
  const total = (product.inventory ?? []).reduce((sum, v) => sum + v.quantity, 0);

  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    setMessage("");
    if (!sizes.length || !colors.length) return setError("Keep at least one size and one color.");
    setBusy(true);
    try {
      await updateProduct(password, product.id, {
        name,
        price,
        sizes,
        colors,
        inventory: sizes.flatMap((size) =>
          colors.map((color) => ({ size, color, quantity: Number(counts[key(size, color)] || 0) })),
        ),
      });
      setMessage("Saved.");
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <details className="inventory__product">
      <summary>{product.name} ({total === 0 ? "Sold Out" : `${total} in stock`})</summary>
      <SavedPhotos product={product} password={password} onChange={onChange} />
      <form className="catalog-form" onSubmit={(e) => void save(e)}>
        <label>Name<input value={name} required maxLength={120} onChange={(e) => setName(e.target.value)} /></label>
        <label>Price (USD)<input type="number" value={price} required min="0.01" max="100000" step="0.01" onChange={(e) => setPrice(e.target.value)} /></label>
        <label>Sizes (comma separated)<input value={sizeText} onChange={(e) => setSizeText(e.target.value)} /></label>
        <ColorField value={colorText} onChange={setColorText} />

        <div className="inventory__scroll">
          <table>
            <caption>Inventory</caption>
            <thead>
              <tr><th scope="col">Size</th>{colors.map((c) => <th key={c} scope="col">{c}</th>)}</tr>
            </thead>
            <tbody>
              {sizes.map((size) => (
                <tr key={size}>
                  <th scope="row">{size}</th>
                  {colors.map((color) => {
                    const value = counts[key(size, color)] ?? "0";
                    return (
                      <td key={color}>
                        <input type="number" min="0" max="100000" step="1" inputMode="numeric" aria-label={`Stock for ${size} ${color}`}
                          value={value} onChange={(e) => setCounts({ ...counts, [key(size, color)]: e.target.value })} />
                        {Number(value) === 0 && <span className="inventory__zero">Sold Out</span>}
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <button type="submit" disabled={busy}>{busy ? "Saving…" : "Save changes"}</button>
        {error && <p role="alert">{error}</p>}
        {message && <p role="status">{message}</p>}
      </form>
    </details>
  );
}

interface Props {
  password: string;
  version: number;
  onChange: () => void;
  query?: string; // from the admin menu's search
  onClearQuery?: () => void;
}

export default function EditInventory({ password, version, onChange, query = "", onClearQuery }: Props) {
  const [products, setProducts] = useState<Product[]>([]);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
  }, [version]);

  const needle = query.toLowerCase();
  const matches = (p: Product) => [p.name, p.category, p.collection, ...p.colors].join(" ").toLowerCase().includes(needle);

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Edit Catalog and Inventory</h2>
      <CollectionsEditor password={password} version={version} products={products} onChange={onChange} />
      <div className="inventory">
        <h3>Products</h3>
        {error && <p role="alert">{error}</p>}
        {!error && products.length === 0 && <p>Add a product under Manage Catalog first.</p>}
        {query && (
          <p className="inventory__query">
            {products.some(matches) ? `Showing matches for “${query}”.` : `No products match “${query}”.`}{" "}
            <button type="button" onClick={onClearQuery}>Show all</button>
          </p>
        )}
        {/* Hidden rather than removed, so unsaved edits survive a search */}
        {products.map((p) => (
          <div key={p.id} hidden={!matches(p)}>
            <ProductEditor product={p} password={password} onChange={onChange} />
          </div>
        ))}
      </div>
    </section>
  );
}
