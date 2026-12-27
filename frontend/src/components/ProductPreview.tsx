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

/** How the product card will look in the shop, updating as the form is filled in. */
export default function ProductPreview({ name, price, sizes, colors, photos }: Props) {
  const [index, setIndex] = useState(0);
  const shown = photos.length ? Math.min(index, photos.length - 1) : 0; // a removed photo can't leave a gap
  const step = (by: number) => setIndex((shown + by + photos.length) % photos.length);

  return (
    <aside className="preview" aria-label="Live preview">
      <p className="product__label">Live preview</p>
      <div className="product">
        <div className="product__photos">
          {photos[shown] ? (
            <img key={photos[shown].id} className="preview__photo" src={photos[shown].url} alt={`Preview photo ${shown + 1}`} />
          ) : (
            <span className="preview__empty">Add a photo to see it here</span>
          )}
        </div>
        {photos.length > 1 && (
          <div className="preview__cycle">
            <button type="button" className="chip" aria-label="Previous photo" onClick={() => step(-1)}>‹</button>
            <span>{shown + 1} / {photos.length}</span>
            <button type="button" className="chip" aria-label="Next photo" onClick={() => step(1)}>›</button>
          </div>
        )}
        <p className="product__name">{name || "Product name"}</p>
        <p className="product__price">{formatPrice(Math.round((Number(price) || 0) * 100))}</p>
        {[["Size", sizes], ["Color", colors]].map(([label, values]) => (
          <div key={label as string}>
            <p className="product__label">{label}</p>
            <div className="chips">
              {(values as string[]).map((v) => <span key={v} className="chip preview__chip">{v}</span>)}
              {values!.length === 0 && <span className="product__detail">None yet</span>}
            </div>
          </div>
        ))}
        <span className="button-dark preview__buy" aria-hidden="true">Buy Now</span>
      </div>
    </aside>
  );
}
