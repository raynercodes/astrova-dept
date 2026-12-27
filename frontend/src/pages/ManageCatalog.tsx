import { useEffect, useState, type FormEvent } from "react";
import { createCollection, createProduct, deleteProduct, fetchCollections, fetchProducts, formatPrice, imageUrl, type Product } from "../api/products";
import ColorField from "../components/ColorField";
import PhotoPicker from "../components/PhotoPicker";
import ProductPreview from "../components/ProductPreview";
import { usePhotos } from "../components/usePhotos";
import { CATEGORIES } from "../navigation";

const SIZES = ["XS", "S", "M", "L", "XL", "XXL", "3XL"];
const WAIST_SIZES = ["28", "30", "32", "34", "36", "38"];
const NEW_COLLECTION = "__new__"; // the "create one" choice in the list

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
  const [colorText, setColorText] = useState("");
  const [collections, setCollections] = useState<string[]>([]);
  const [collection, setCollection] = useState("");
  const [draft, setDraft] = useState({ name: "", price: "", sizes: [] as string[] }); // for the preview
  const { photos, add, remove: removePhoto, makeMain, clear } = usePhotos();

  function readDraft(form: HTMLFormElement) {
    const data = new FormData(form);
    setDraft({
      name: String(data.get("name") ?? ""),
      price: String(data.get("price") ?? ""),
      sizes: [...data.getAll("sizes").map(String), ...splitList(String(data.get("other_sizes") ?? ""))],
    });
  }

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
    fetchCollections().then(setCollections, () => setCollections([]));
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
    if (!sizes.length) return setError("Pick at least one size.");
    if (!colors.length) return setError("Add at least one color.");
    if (!photos.length) return setError("Add at least one photo.");

    form.delete("other_sizes");
    form.delete("sizes");
    form.delete("colors");
    if (collection === NEW_COLLECTION) {
      const name = String(form.get("new_collection") ?? "").trim();
      if (!name) return setError("Name the new collection, or pick another option.");
      form.set("collection", name);
    }
    form.delete("new_collection");
    sizes.forEach((s) => form.append("sizes", s));
    colors.forEach((c) => form.append("colors", c));
    photos.forEach((p) => {
      form.append("images", p.file);
      form.append("image_colors", colors.includes(p.color) ? p.color : "");
    });

    void run(async () => {
      const saved = await createProduct(password, form);
      element.reset();
      setCategory("t-shirts");
      setColorText("");
      setDraft({ name: "", price: "", sizes: [] });
      clear();
      setCollection("");
      return `Added ${saved.name}.`;
    });
  }

  function addCollection(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const element = event.currentTarget;
    const name = String(new FormData(element).get("name") ?? "").trim();
    if (!name) return setError("Give the collection a name.");
    void run(async () => {
      await createCollection(password, name);
      element.reset();
      return `Created the collection ${name}.`;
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

      <form className="collection-create" aria-label="Create a collection" onSubmit={addCollection}>
        <h3>Create a collection</h3>
        <div className="inline-field">
          <input name="name" aria-label="New collection name" maxLength={80} placeholder="Collection name" required />
          <button type="submit" disabled={busy}>Create</button>
        </div>
        {collections.length > 0 && <p className="collection-create__list">Your collections: {collections.join(", ")}</p>}
      </form>

      <form className="catalog-form product-form" aria-label="Add a product" onSubmit={handleSubmit} onChange={(e) => readDraft(e.currentTarget)}>
        <div className="product-form__fields">
        <h3>Add a product</h3>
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
        <ColorField name="colors" required value={colorText} onChange={setColorText} />
        <label>
          Collection (optional)
          <select name="collection" value={collection} onChange={(e) => setCollection(e.target.value)}>
            <option value="">No collection</option>
            {collections.map((c) => <option key={c} value={c}>{c}</option>)}
            <option value={NEW_COLLECTION}>+ Create a new collection…</option>
          </select>
        </label>
        {collection === NEW_COLLECTION && (
          <label>Name for the new collection<input name="new_collection" maxLength={80} autoFocus /></label>
        )}
        {/* One box for each color typed above, then one for photos that suit any color */}
        {[...new Set(splitList(colorText)), ""].map((c) => (
          <PhotoPicker key={c} color={c} colors={splitList(colorText)} photos={photos}
            onAdd={(files) => setError(add(files, c))} onRemove={removePhoto} onMakeMain={makeMain} />
        ))}
        </div>
        <ProductPreview name={draft.name} price={draft.price} sizes={draft.sizes} colors={splitList(colorText)} photos={photos} />
        <div className="product-form__submit">
          <button type="submit" disabled={busy}>{busy ? "Saving…" : "Add product"}</button>
          {error && <p role="alert">{error}</p>}
          {message && <p role="status">{message}</p>}
        </div>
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
