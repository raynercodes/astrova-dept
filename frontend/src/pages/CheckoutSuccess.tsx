import { useEffect } from "react";
import { clearBag } from "../cart";

/** Where Stripe sends shoppers after paying. */
export default function CheckoutSuccess() {
  useEffect(() => {
    // Only empty the bag when we arrived from Stripe
    if (new URLSearchParams(window.location.search).has("session_id")) clearBag();
  }, []);

  return (
    <main className="shop cart">
      <h1 className="shop__title">Thank you.</h1>
      <p>Your order is in.</p>
      <p><a className="button-dark" href="/shop">Keep shopping</a></p>
      <p><a href="/orders">View your orders</a></p>
    </main>
  );
}
