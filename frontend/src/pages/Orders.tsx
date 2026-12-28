import { useEffect, useState } from "react";
import { fetchOrders, type Order } from "../api/account";
import { formatPrice } from "../api/products";

const day = (iso: string) => new Date(iso).toLocaleDateString("en-US", { month: "long", day: "numeric", year: "numeric" });

export default function Orders() {
  // undefined = loading, null = not logged in
  const [orders, setOrders] = useState<Order[] | null | undefined>(undefined);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    fetchOrders().then(setOrders).catch(() => setFailed(true));
  }, []);

  return (
    <main className="account orders" aria-busy={orders === undefined && !failed}>
      <h1 className="account__title">My Orders</h1>
      {failed && <p role="alert">We couldn't load your orders. Please try again.</p>}

      {orders === null && (
        <>
          <p>Log in to see your orders.</p>
          <a className="account__button" href="/signup">Log In or Sign Up</a>
        </>
      )}

      {orders?.length === 0 && (
        <>
          <p>You don't have any orders yet.</p>
          <a className="account__button" href="/shop">Shop Now</a>
        </>
      )}

      {orders?.map((order) => (
        <article key={order.number} className="order">
          <h2>Order {order.number}</h2>
          <p className="order__date">{day(order.placed_at)}</p>
          <ul>
            {order.items.map((item) => (
              <li key={`${item.name} ${item.details}`}>
                <span>
                  {item.name} ({item.details}) × {item.quantity}
                </span>
                <span>{formatPrice(item.unit_amount_cents * item.quantity)}</span>
              </li>
            ))}
          </ul>
          <p className="order__total">
            <span>Total</span>
            <span>{formatPrice(order.total_cents)}</span>
          </p>
        </article>
      ))}

      {orders && orders.length > 0 && (
        <p>
          Need help with an order? <a className="order__help" href="/contact">Contact Us</a>
        </p>
      )}
    </main>
  );
}
