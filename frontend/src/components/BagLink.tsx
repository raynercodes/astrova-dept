import { useBag } from "../cart";

export default function BagLink() {
  const count = useBag().reduce((total, line) => total + line.quantity, 0);
  return (
    <a href="/cart" className="bag" aria-label={`Shopping bag, ${count} ${count === 1 ? "item" : "items"}`}>
      {/* A simple shopping bag: body and handle */}
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <path d="M5 8h14l-1 13H6L5 8z" />
        <path d="M9 10V6.5a3 3 0 0 1 6 0V10" />
      </svg>
      {count > 0 && <span className="bag__count" aria-hidden="true">{count}</span>}
    </a>
  );
}
