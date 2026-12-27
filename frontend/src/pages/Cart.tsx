import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, photosFor, startCheckout, stockOf, type Product } from "../api/products";
import { MAX_QUANTITY, setQuantity, useBag } from "../cart";

export default function Cart() {
  const lines = useBag();
  const [products, setProducts] = useState<Product[] | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
  }, []);

  // Match each saved line to today's catalog
  const rows = lines.map((line) => {
    const product = products?.find((p) => p.id === line.productId);
    const available = product?.sizes.includes(line.size) && product.colors.includes(line.color);
    const stock = available && product ? stockOf(product, line.size, line.color) : 0;
    return { line, stock, product: available ? product : undefined };
  });
  const subtotal = rows.reduce((sum, r) => sum + (r.product?.price_cents ?? 0) * r.line.quantity, 0);
  const blocked = rows.some((r) => !r.product || r.line.quantity > r.stock);

  async function checkout() {
    setBusy(true);
    setError("");
    try {
      window.location.assign(await startCheckout(lines)); // on to Stripe's payment page
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
      setBusy(false);
    }
  }

  return (
    <main className="shop cart">
      <h1 className="shop__title">Your Bag</h1>
      {lines.length === 0 ? (
        <p className="shop__empty">Your bag is empty. <a href="/shop">Shop now</a></p>
      ) : !products ? (
        !error && <p>Loading…</p>
      ) : (
        <>
          <ul className="cart__lines">
            {rows.map(({ line, product, stock }) => (
              <li key={`${line.productId}|${line.size}|${line.color}`}>
                {product?.images[0] && <img src={imageUrl(photosFor(product, line.color)[0] ?? product.images[0])} alt="" />}
                <div className="cart__info">
                  <strong>{product?.name ?? "No longer available"}</strong>
                  <span>{line.size} / {line.color}</span>
                  {product && <span>{formatPrice(product.price_cents)}</span>}
                  {product && line.quantity > stock && (
                    <span className="cart__stock">{stock === 0 ? "Sold Out" : `Only ${stock} left`}</span>
                  )}
                </div>
                {product && (
                  <select aria-label={`Quantity of ${product.name}`} value={line.quantity} onChange={(e) => setQuantity(line, Number(e.target.value))}>
                    {/* Never offer more than is in stock, but keep showing what is already chosen */}
                    {Array.from({ length: Math.max(Math.min(MAX_QUANTITY, stock), line.quantity) }, (_, i) => <option key={i} value={i + 1}>{i + 1}</option>)}
                  </select>
                )}
                <button type="button" className="cart__remove" aria-label={`Remove ${product?.name ?? "item"}`} onClick={() => setQuantity(line, 0)}>Remove</button>
              </li>
            ))}
          </ul>
          <p className="cart__total"><span>Subtotal</span><span>{formatPrice(subtotal)}</span></p>
          {blocked && <p role="alert">Remove or reduce unavailable items to check out.</p>}
          <button type="button" className="button-dark" disabled={busy || blocked} onClick={() => void checkout()}>
            {busy ? "One moment…" : "Checkout"}
          </button>
          <p className="shop__empty">Payment is handled securely by Stripe.</p>
        </>
      )}
      {error && <p role="alert">{error}</p>}
    </main>
  );
}
