// Official icon outlines (only these three end up in the build)
import { siInstagram, siPinterest, siTiktok } from "simple-icons";
import mark from "../assets/mark.svg";
import { NAV_LINKS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";
import PrivacyIcon from "./PrivacyIcon";
import SignupForm from "./SignupForm";
import { useReveal } from "./useReveal";

const SOCIALS = [
  { label: "Instagram", href: "https://www.instagram.com/astrovadept/", icon: siInstagram },
  { label: "TikTok", href: "https://www.tiktok.com/@astrovadept", icon: siTiktok },
  { label: "Pinterest", href: "https://www.pinterest.com/astrovadept", icon: siPinterest },
] as const;

export default function Footer() {
  // Read at render time, so it rolls over on January 1 with no code change
  const year = new Date().getFullYear();
  const animations = useAnimations();
  const { ref, shown } = useReveal<HTMLElement>(); // fades in when scrolled to

  return (
    <footer ref={ref} className={shown ? "footer" : "footer footer--waiting"}>
      <div className="footer__top">
        <img className="footer__mark" src={mark} alt="ASTROVA DEPT." width="88" height="88" />
        <SignupForm />
      </div>

      <div className="footer__grid">
        <nav aria-label="Footer">
          <h2 className="footer__title">Explore</h2>
          <ul className="footer__links">
            {NAV_LINKS.map(({ label, href }) => (
              <li key={label}>
                <a href={href}>{label}</a>
              </li>
            ))}
          </ul>
        </nav>

        <nav aria-label="Customer Services">
          <h2 className="footer__title footer__title--services">Customer Services</h2>
          <ul className="footer__links">
            <li>
              <a href="/returns">Return &amp; Refund Policy</a>
            </li>
            <li>
              <a href="/contact">Contact Us</a>
            </li>
          </ul>
        </nav>

        <div>
          <h2 className="footer__title">FOLLOW US</h2>
          <ul className="footer__socials">
            {SOCIALS.map(({ label, href, icon }) => (
              <li key={label}>
                {/* New tab, and the other site gets no handle back to ours. The label is
                    for screen readers and the hover tip, since only the icon shows */}
                <a href={href} target="_blank" rel="noopener noreferrer" aria-label={label} title={label}>
                  <svg className="footer__icon" viewBox="0 0 24 24" aria-hidden="true">
                    <path d={icon.path} />
                  </svg>
                </a>
              </li>
            ))}
          </ul>
        </div>
      </div>

      <div className="footer__legal">
        <p>© {year} ASTROVA DEPT. All rights reserved.</p>
        <a href="/terms">Terms of Use</a>
        <a href="/privacy">Privacy Policy</a>
        <a className="footer__choices" href="/privacy-choices">
          Your Privacy Choices
          <PrivacyIcon />
        </a>
      </div>
      {!deviceAsksForLessMotion() && (
        <button type="button" className="footer__motion" aria-pressed={animations} onClick={() => setAnimations(!animations)}>
          Animations: {animations ? "On" : "Off"}
        </button>
      )}
    </footer>
  );
}
