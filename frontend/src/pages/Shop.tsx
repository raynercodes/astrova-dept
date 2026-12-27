import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, startCheckout, stockOf, type Product } from "../api/products";
import { addToBag } from "../cart";
import { CATEGORIES, DEPARTMENTS } from "../navigation";

/** Work out what to show from the address, e.g. /shop/men/pants or /shop?q=hoodie */
export function readShopAddress(path: string, search: string) {
  const [section, departmentSlug, categorySlug] = path.split("/").filter(Boolean);
  const department = DEPARTMENTS.find((d) => d.slug === departmentSlug);
  const category = CATEGORIES.find((c) => c.slug === categorySlug);
  const q = new URLSearchParams(search).get("q")?.trim() ?? "";

  const filters: Record<string, string> = {};
  if (department) filters.department = department.slug;
  if (category) filters.category = category.slug;
  if (q) filters.q = q;

  const collections = section === "collections";
  const title = collections
    ? "Collections"
    : q
      ? `Results for “${q}”`
      : [department?.label, category?.label].filter(Boolean).join(" · ") || "Shop";
  return { title, filters, collections };
}

function ProductCard({ product }: { product: Product }) {
  // Start on a size and color that can actually be bought
  const first = product.inventory?.find((v) => v.quantity > 0);
  const [size, setSize] = useState(first?.size ?? product.sizes[0] ?? "");
  const [pickedColor, setColor] = useState(first?.color ?? "");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  // Only what's left in this size. Keep the shopper's color if this size has it.
  const available = product.colors.filter((c) => stockOf(product, size, c) > 0);
  const color = available.includes(pickedColor) ? pickedColor : (available[0] ?? "");
  const soldOut = color === "";
  const sizeSoldOut = (s: string) => product.colors.every((c) => stockOf(product, s, c) === 0);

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
    <li className="product">
      {/* The second photo (usually the back) shows on hover */}
      <div className="product__photos">
        {product.images.slice(0, 2).map((name, i) => (
          <img key={name} src={imageUrl(name)} alt={i === 0 ? product.name : ""} loading="lazy" />
        ))}
      </div>
      <h3 className="product__name">{product.name}</h3>
      <p className="product__price">{formatPrice(product.price_cents)}</p>
      <p className="product__label">Size</p>
      <div className="chips" role="group" aria-label={`Size for ${product.name}`}>
        {product.sizes.map((v) => (
          <button key={v} type="button" className={sizeSoldOut(v) ? "chip chip--out" : "chip"} aria-pressed={size === v}
            aria-label={sizeSoldOut(v) ? `${v}, sold out` : v} onClick={() => { setSize(v); setMessage(""); }}>
            {v}
          </button>
        ))}
      </div>
      <p className="product__label">Color</p>
      {/* key: a new size fades its own colors in */}
      <div key={size} className="chips chips--fade" role="group" aria-label={`Color for ${product.name}`}>
        {available.map((v) => (
          <button key={v} type="button" className="chip" aria-pressed={color === v} onClick={() => { setColor(v); setMessage(""); }}>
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
    </li>
  );
}

const Grid = ({ products }: { products: Product[] }) => (
  <ul className="products">
    {products.map((p) => <ProductCard key={p.id} product={p} />)}
  </ul>
);

export default function Shop() {
  const [{ title, filters, collections }] = useState(() => readShopAddress(window.location.pathname, window.location.search));
  const [products, setProducts] = useState<Product[] | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts(filters).then(setProducts, () => setError("The shop isn't available right now."));
  }, [filters]);

  // Only products given a collection name appear on the Collections page
  const groups = [...new Set((products ?? []).map((p) => p.collection).filter(Boolean))];
  const empty = products && (collections ? groups.length === 0 : products.length === 0);

  return (
    <main className="shop">
      <h1 className="shop__title">{title}</h1>
      {error && <p role="alert">{error}</p>}
      {!error && !products && <p>Loading…</p>}
      {empty && <p className="shop__empty">Nothing here yet. Check back soon.</p>}
      {products && !collections && <Grid products={products} />}
      {products && collections && groups.map((name) => (
        <section key={name}>
          <h2 className="shop__collection">{name}</h2>
          <Grid products={products.filter((p) => p.collection === name)} />
        </section>
      ))}
    </main>
  );
}
