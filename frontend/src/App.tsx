import { useEffect } from "react";
import Footer from "./components/Footer";
import Header from "./components/Header";
import Hero from "./components/Hero";
import About from "./pages/About";
import Admin from "./pages/Admin";
import Cart from "./pages/Cart";
import CheckoutSuccess from "./pages/CheckoutSuccess";
import ProductPage from "./pages/ProductPage";
import Returns from "./pages/Returns";
import Account from "./pages/Account";
import Orders from "./pages/Orders";
import Contact from "./pages/Contact";
import Shop from "./pages/Shop";
import Privacy from "./pages/Privacy";
import Terms from "./pages/Terms";
import PrivacyChoices from "./pages/PrivacyChoices";
import { useAnimations } from "./preferences";

export default function App() {
  // One switch for every CSS animation: the stylesheet turns them off when this says so
  const animations = useAnimations();
  useEffect(() => {
    document.documentElement.dataset.motion = animations ? "on" : "off";
  }, [animations]);

  // Every link is a normal page load, so reading the address once is enough for now
  const path = window.location.pathname;
  if (path.startsWith("/admin")) return <Admin />;
  const page = path.startsWith("/checkout/success") ? <CheckoutSuccess />
    : path.startsWith("/cart") ? <Cart />
    : path === "/about" || path === "/about/" ? <About />
    : path === "/signup" || path === "/signup/" ? <Account />
    : path === "/orders" || path === "/orders/" ? <Orders />
    : path === "/contact" || path === "/contact/" ? <Contact />
    : path === "/privacy" || path === "/privacy/" ? <Privacy />
    : path === "/privacy-choices" || path === "/privacy-choices/" ? <PrivacyChoices />
    : path === "/terms" || path === "/terms/" ? <Terms />
    : path === "/returns" || path === "/returns/" ? <Returns />
    : path.startsWith("/product/") ? <ProductPage />
    : /^\/(shop|collections)(\/|$)/.test(path) ? <Shop />
    : <Hero />;

  // On the home page the header and hero together fill the first screen
  const home = page.type === Hero;

  return (
    <>
      {/* Outside the wrapper below: a sticky bar only follows within its own parent */}
      <Header />
      <div className={home ? "first-screen" : "page"}>
        {page}
      </div>
      <Footer />
    </>
  );
}
