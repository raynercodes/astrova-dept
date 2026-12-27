import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, type Product } from "../api/products";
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
  // /collections?name=Orbit shows just that one
  const only = collections ? (new URLSearchParams(search).get("name") ?? "") : "";
  return { title: only || title, filters, collections, only };
}

/** The whole card is one link. It lists the colors; sizes and buying are on the product's own page. */
function ProductCard({ product }: { product: Product }) {
  const soldOut = !product.inventory?.some((v) => v.quantity > 0);

  return (
    <li className="product">
      <a className="product__link" href={`/product/${encodeURIComponent(product.id)}`}>
        {/* The second photo (usually the back) shows on hover */}
        <div className="product__photos">
          {product.images.slice(0, 2).map((name, i) => (
            <img key={name} src={imageUrl(name)} alt="" loading="lazy" />
          ))}
        </div>
        <h3 className="product__name">{product.name}</h3>
        <p className="product__price">{formatPrice(product.price_cents)}</p>
        {/* For looking only: nothing here is picked until the product page */}
        <ul className="product__colors" aria-label={`Colors of ${product.name}`}>
          {product.colors.map((color) => <li key={color}>{color}</li>)}
        </ul>
        {soldOut && <p className="product__detail">Sold Out</p>}
      </a>
    </li>
  );
}

const Grid = ({ products }: { products: Product[] }) => (
  <ul className="products">
    {products.map((p) => <ProductCard key={p.id} product={p} />)}
  </ul>
);

export default function Shop() {
  const [{ title, filters, collections, only }] = useState(() => readShopAddress(window.location.pathname, window.location.search));
  const [products, setProducts] = useState<Product[] | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts(filters).then(setProducts, () => setError("The shop isn't available right now."));
  }, [filters]);

  // Only products given a collection name appear on the Collections page
  const groups = [...new Set((products ?? []).map((p) => p.collection).filter((name) => name && (!only || name === only)))];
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
          {!only && <h2 className="shop__collection">{name}</h2>}
          <Grid products={products.filter((p) => p.collection === name)} />
        </section>
      ))}
    </main>
  );
}
