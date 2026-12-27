import Footer from "./components/Footer";
import Header from "./components/Header";
import Hero from "./components/Hero";
import Admin from "./pages/Admin";
import Cart from "./pages/Cart";
import CheckoutSuccess from "./pages/CheckoutSuccess";
import Shop from "./pages/Shop";

export default function App() {
  // Every link is a normal page load, so reading the address once is enough for now
  const path = window.location.pathname;
  if (path.startsWith("/admin")) return <Admin />;
  const page = path.startsWith("/checkout/success") ? <CheckoutSuccess />
    : path.startsWith("/cart") ? <Cart />
    : /^\/(shop|collections)(\/|$)/.test(path) ? <Shop />
    : <Hero />;

  return (
    <>
      <Header />
      {page}
      <Footer />
    </>
  );
}
