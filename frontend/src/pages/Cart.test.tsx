import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import BagLink from "../components/BagLink";
import { addToBag, clearBag } from "../cart";
import Cart from "./Cart";
import CheckoutSuccess from "./CheckoutSuccess";

const product = {
  id: "a", name: "Orbit Tee", department: "men", category: "t-shirts",
  price_cents: 4000, sizes: ["M"], colors: ["Black"], collection: "", images: [], inventory: [{ size: "M", color: "Black", quantity: 5 }],
};
const item = { productId: "a", size: "M", color: "Black" };

afterEach(() => {
  cleanup();
  clearBag();
  vi.unstubAllGlobals();
  window.history.replaceState(null, "", "/");
});

const serve = (body: unknown) => vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => body }));

describe("Bag", () => {
  it("counts items on the bag icon", () => {
    addToBag(item);
    addToBag(item);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 2 items" })).toHaveAttribute("href", "/cart");
  });

  it("totals the bag with catalog prices and removes lines", async () => {
    serve([product]);
    addToBag(item);
    render(<Cart />);
    fireEvent.change(await screen.findByLabelText("Quantity of Orbit Tee"), { target: { value: "3" } });
    expect(screen.getByText("$120.00")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Remove Orbit Tee" }));
    expect(screen.getByText(/Your bag is empty/)).toBeInTheDocument();
  });

  it("blocks checkout when something was taken off the shop", async () => {
    serve([]);
    addToBag(item);
    render(<Cart />);
    expect(await screen.findByText("No longer available")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Checkout" })).toBeDisabled();
  });

  it("empties the bag only when returning from payment", () => {
    addToBag(item);
    render(<CheckoutSuccess />);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 1 item" })).toBeInTheDocument();
    cleanup();
    window.history.replaceState(null, "", "/checkout/success?session_id=cs_test_1");
    render(<CheckoutSuccess />);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 0 items" })).toBeInTheDocument();
  });

  it("blocks checkout when there isn't enough stock", async () => {
    serve([{ ...product, inventory: [{ size: "M", color: "Black", quantity: 0 }] }]);
    addToBag(item);
    render(<Cart />);
    expect(await screen.findByText("Sold Out")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Checkout" })).toBeDisabled();
  });
});
