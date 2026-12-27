import { useEffect, useState, type FormEvent } from "react";
import { createProduct, deleteProduct, fetchProducts, formatPrice, imageUrl, type Product } from "../api/products";
import { CATEGORIES } from "../navigation";

const SIZES = ["XS", "S", "M", "L", "XL", "XXL", "3XL"];
const WAIST_SIZES = ["28", "30", "32", "34", "36", "38"];
const MAX_PHOTOS = 6;
const MAX_PHOTO_BYTES = 5 * 1024 * 1024;

/** "Black, Washed grey" -> ["Black", "Washed grey"] */
const splitList = (value: string): string[] => value.split(",").map((v) => v.trim()).filter(Boolean);

interface Props {
  password: string;
  version: number; // bumps when the catalog changes anywhere on the page
  onChange: () => void;
}

export default function ManageCatalog({ password, version, onChange }: Props) {
  const [products, setProducts] = useState<Product[]>([]);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [category, setCategory] = useState("t-shirts");
  const usesWaist = category === "pants" || category === "shorts";

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
  }, [version]);

  async function run(task: () => Promise<string>) {
    setBusy(true);
    setError("");
    setMessage("");
    try {
      setMessage(await task());
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const element = event.currentTarget;
    const form = new FormData(element);

    // Quick checks here for a friendly message; the server checks everything again
    const sizes = [...form.getAll("sizes").map(String), ...splitList(String(form.get("other_sizes")))];
    const colors = splitList(String(form.get("colors")));
    const photos = form.getAll("images").filter((f): f is File => f instanceof File && f.size > 0);
    if (!sizes.length) return setError("Pick at least one size.");
    if (!colors.length) return setError("Add at least one color.");
    if (photos.length > MAX_PHOTOS) return setError(`Up to ${MAX_PHOTOS} photos per product.`);
    if (photos.some((f) => f.size > MAX_PHOTO_BYTES)) return setError("Each photo must be 5 MB or smaller.");

    form.delete("other_sizes");
    form.delete("sizes");
    form.delete("colors");
    sizes.forEach((s) => form.append("sizes", s));
    colors.forEach((c) => form.append("colors", c));

    void run(async () => {
      const saved = await createProduct(password, form);
      element.reset();
      setCategory("t-shirts");
      return `Added ${saved.name}.`;
    });
  }

  function remove(product: Product) {
    if (!window.confirm(`Delete "${product.name}" and its photos? This can't be undone.`)) return;
    void run(async () => {
      await deleteProduct(password, product.id);
      return `Deleted ${product.name}.`;
    });
  }

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Manage Catalog</h2>

      <form className="catalog-form" onSubmit={handleSubmit}>
        <label>Product name<input name="name" required maxLength={120} /></label>
        <label>
          For
          <select name="department" defaultValue="unisex">
            <option value="unisex">Unisex (Men and Women)</option>
            <option value="men">Men</option>
            <option value="women">Women</option>
          </select>
        </label>
        <label>
          Clothing type
          <select name="category" value={category} onChange={(e) => setCategory(e.target.value)}>
            {CATEGORIES.map((c) => <option key={c.slug} value={c.slug}>{c.label}</option>)}
          </select>
        </label>
        <label>Price (USD)<input name="price" type="number" required min="0.01" max="100000" step="0.01" inputMode="decimal" /></label>

        <fieldset>
          <legend>Sizes</legend>
          {(usesWaist ? [...SIZES, ...WAIST_SIZES] : SIZES).map((size) => (
            <label key={size} className="catalog-form__size"><input type="checkbox" name="sizes" value={size} />{size}</label>
          ))}
        </fieldset>
        <label>Starting stock for each size and color<input name="stock" type="number" required min="0" max="100000" step="1" inputMode="numeric" /></label>
        <label>Other sizes (comma separated)<input name="other_sizes" /></label>
        <label>Colors (comma separated)<input name="colors" required placeholder="Washed black, Charcoal" /></label>
        <label>Collection (optional)<input name="collection" maxLength={80} /></label>
        <label>
          Mockup photos (up to {MAX_PHOTOS}; the first is the main one)
          <input name="images" type="file" accept="image/png,image/jpeg,image/webp" multiple required />
        </label>
        <button type="submit" disabled={busy}>{busy ? "Saving…" : "Add product"}</button>
        {error && <p role="alert">{error}</p>}
        {message && <p role="status">{message}</p>}
      </form>

      <ul className="catalog-list">
        {products.map((p) => (
          <li key={p.id}>
            {p.images[0] && <img src={imageUrl(p.images[0])} alt="" width="56" height="56" />}
            <span>
              <strong>{p.name}</strong>
              <br />
              {p.department} · {CATEGORIES.find((c) => c.slug === p.category)?.label} · {formatPrice(p.price_cents)}
            </span>
            <button type="button" disabled={busy} onClick={() => remove(p)} aria-label={`Delete ${p.name}`}>Delete</button>
          </li>
        ))}
      </ul>
    </section>
  );
}
