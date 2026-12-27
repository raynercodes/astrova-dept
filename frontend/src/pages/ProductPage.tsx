import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, photosFor, startCheckout, stockOf, type Product } from "../api/products";
import { addToBag } from "../cart";

/** "/product/abc" -> "abc" */
export const productIdFrom = (path: string): string => path.split("/").filter(Boolean)[1] ?? "";

function Details({ product }: { product: Product }) {
  // Start on a size that can actually be bought
  // A color picked on the shop card arrives as ?color=
  const [wanted] = useState(() => new URLSearchParams(window.location.search).get("color") ?? "");
  const inStock = product.inventory?.filter((v) => v.quantity > 0) ?? [];
  const first = inStock.find((v) => v.color === wanted) ?? inStock[0];
  const [photo, setPhoto] = useState(0);
  const [size, setSize] = useState(first?.size ?? product.sizes[0] ?? "");
  const [pickedColor, setColor] = useState(first?.color ?? "");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  // Only what's left in this size. Keep the shopper's color if this size has it.
  const available = product.colors.filter((c) => stockOf(product, size, c) > 0);
  const color = available.includes(pickedColor) ? pickedColor : (available[0] ?? "");
  const soldOut = color === "";
  const sizeSoldOut = (s: string) => product.colors.every((c) => stockOf(product, s, c) === 0);
  // This color's photos, then the ones for any color. A color with none shows everything.
  const own = color ? photosFor(product, color) : [];
  const photos = own.length ? [...own, ...photosFor(product, "")] : product.images;
  const shown = photos[photo] ?? photos[0];

  async function buyNow() {
    setBusy(true);
    setMessage("");
    try {
      window.location.assign(await startCheckout([{ productId: product.id, size, color, quantity: 1 }]));
    } catch (e) {
      setMessage(e instanceof Error ? e.message : "Something went wrong.");
      setBusy(false);
    }
  }

  return (
    <div className="detail">
      <div>
        <div className="product__photos">
          {shown && <img key={shown} className="detail__photo" src={imageUrl(shown)} alt={`${product.name}, photo ${photo + 1}`} />}
        </div>
        {photos.length > 1 && (
          <div className="detail__thumbs" role="group" aria-label="Photos">
            {photos.map((name, i) => (
              <button key={name} type="button" aria-label={`Show photo ${i + 1}`} aria-pressed={photo === i} onClick={() => setPhoto(i)}>
                <img src={imageUrl(name)} alt="" />
              </button>
            ))}
          </div>
        )}
      </div>

      <div className="product detail__info">
        <h1 className="shop__title">{product.name}</h1>
        <p className="product__price">{formatPrice(product.price_cents)}</p>
        <p className="product__label">Size</p>
        <div className="chips" role="group" aria-label="Size">
          {product.sizes.map((v) => (
            <button key={v} type="button" className={sizeSoldOut(v) ? "chip chip--out" : "chip"} aria-pressed={size === v}
              aria-label={sizeSoldOut(v) ? `${v}, sold out` : v} onClick={() => { setSize(v); setPhoto(0); setMessage(""); }}>
              {v}
            </button>
          ))}
        </div>
        <p className="product__label">Color</p>
        {/* key: a new size fades its own colors in */}
        <div key={size} className="chips chips--fade" role="group" aria-label="Color">
          {available.map((v) => (
            <button key={v} type="button" className="chip" aria-pressed={color === v} onClick={() => { setColor(v); setPhoto(0); setMessage(""); }}>
              {v}
            </button>
          ))}
          {soldOut && <span className="product__detail">Sold out in {size}</span>}
        </div>
        {!soldOut && <p className="product__detail product__stock">{stockOf(product, size, color)} in stock</p>}
        <button type="button" className="button-dark" disabled={soldOut || busy} onClick={() => void buyNow()}>
          {soldOut ? "Sold Out" : "Buy Now"}
        </button>
        {!soldOut && (
          <button type="button" className="button-light" onClick={() => { addToBag({ productId: product.id, size, color }); setMessage("Added to your bag."); }}>
            Add to bag
          </button>
        )}
        <p className="product__detail" role="status">{message}</p>
      </div>
    </div>
  );
}

export default function ProductPage() {
  const [id] = useState(() => productIdFrom(window.location.pathname));
  const [product, setProduct] = useState<Product | null | undefined>(undefined); // undefined: loading
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts().then(
      (all) => setProduct(all.find((p) => p.id === id) ?? null),
      () => setError("The shop isn't available right now."),
    );
  }, [id]);

  return (
    <main className="shop">
      <a className="detail__back" href="/shop">← Back to shop</a>
      {error && <p role="alert">{error}</p>}
      {!error && product === undefined && <p>Loading…</p>}
      {product === null && <p className="shop__empty">That product isn't here anymore.</p>}
      {product && <Details product={product} />}
    </main>
  );
}
