import { useState } from "react";
import { formatPrice } from "../api/products";
import type { Photo } from "./usePhotos";

interface Props {
  name: string;
  price: string;
  sizes: string[];
  colors: string[];
  photos: Photo[];
}

/** How the product page will look, updating as the form is filled in. */
export default function ProductPreview({ name, price, sizes, colors, photos }: Props) {
  const [index, setIndex] = useState(0);
  const [color, setColor] = useState("");
  // Tap a color in the preview to see just its photos, as a shopper would
  const own = colors.includes(color) ? photos.filter((p) => p.color === color) : [];
  const visible = own.length ? own : photos;
  const shown = visible.length ? Math.min(index, visible.length - 1) : 0; // a removed photo can't leave a gap
  const step = (by: number) => setIndex((shown + by + visible.length) % visible.length);

  return (
    <aside className="preview" aria-label="Live preview">
      <p className="product__label">Live preview</p>
      <div className="product">
        <div className="product__photos">
          {visible[shown] ? (
            <img key={visible[shown].id} className="preview__photo" src={visible[shown].url} alt={`Preview photo ${shown + 1}`} />
          ) : (
            <span className="preview__empty">Add a photo to see it here</span>
          )}
        </div>
        {visible.length > 1 && (
          <div className="preview__cycle">
            <button type="button" className="chip" aria-label="Previous photo" onClick={() => step(-1)}>‹</button>
            <span>{shown + 1} / {visible.length}</span>
            <button type="button" className="chip" aria-label="Next photo" onClick={() => step(1)}>›</button>
          </div>
        )}
        <p className="product__name">{name || "Product name"}</p>
        <p className="product__price">{formatPrice(Math.round((Number(price) || 0) * 100))}</p>
        <p className="product__label">Size</p>
        <div className="chips">
          {sizes.map((v) => <span key={v} className="chip preview__chip">{v}</span>)}
          {sizes.length === 0 && <span className="product__detail">None yet</span>}
        </div>
        <p className="product__label">Color</p>
        <div className="chips">
          {[...new Set(colors)].map((v) => (
            <button key={v} type="button" className="chip" aria-label={`Preview ${v}`} aria-pressed={color === v}
              onClick={() => { setColor(v); setIndex(0); }}>{v}</button>
          ))}
          {colors.length === 0 && <span className="product__detail">None yet</span>}
        </div>
        <span className="button-dark preview__buy" aria-hidden="true">Buy Now</span>
      </div>
    </aside>
  );
}
