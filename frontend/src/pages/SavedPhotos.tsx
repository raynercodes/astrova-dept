import { useState, type ChangeEvent } from "react";
import { addProductPhotos, deleteProductPhoto, imageUrl, makeMainPhoto, photosFor, type Product } from "../api/products";

interface Props {
  product: Product;
  password: string;
  onChange: () => void;
}

/** Photos of a product that is already in the catalog, grouped by color. Changes save right away. */
export default function SavedPhotos({ product, password, onChange }: Props) {
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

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

  function upload(event: ChangeEvent<HTMLInputElement>, color: string) {
    const files = [...(event.target.files ?? [])];
    event.target.value = "";
    if (files.length) void run(() => addProductPhotos(password, product.id, color, files));
  }

  return (
    <div className="saved-photos">
      {[...product.colors, ""].map((color) => (
        <fieldset key={color} className="photos">
          <legend>{color ? `Photos of ${color}` : "Photos for any color"}</legend>
          <ul>
            {photosFor(product, color).map((name, i) => {
              const number = product.images.indexOf(name) + 1;
              return (
                <li key={name}>
                  <img src={imageUrl(name)} alt={`${product.name}, photo ${number}`} />
                  <button type="button" className="photos__remove" disabled={busy} aria-label={`Delete photo ${number} of ${product.name}`}
                    onClick={() => window.confirm("Delete this photo?") && void run(() => deleteProductPhoto(password, product.id, name))}>×</button>
                  {i === 0 ? (
                    <span className="photos__main">Shown first</span>
                  ) : (
                    <button type="button" className="photos__main" disabled={busy} aria-label={`Show photo ${number} first`}
                      onClick={() => void run(() => makeMainPhoto(password, product.id, name))}>Set first</button>
                  )}
                </li>
              );
            })}
            <li>
              <label className="photos__add">
                <span aria-hidden="true">+</span> Add photos
                <input type="file" multiple disabled={busy} accept="image/png,image/jpeg,image/webp"
                  aria-label={`Add ${color || "any color"} photos to ${product.name}`} onChange={(e) => upload(e, color)} />
              </label>
            </li>
          </ul>
        </fieldset>
      ))}
      {busy && <p role="status">Saving photos…</p>}
      {error && <p role="alert">{error}</p>}
    </div>
  );
}
