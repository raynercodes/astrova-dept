// Official icon outlines (only these three end up in the build)
import { siInstagram, siPinterest, siTiktok } from "simple-icons";
import { NAV_LINKS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";
import SignupForm from "./SignupForm";
import { useReveal } from "./useReveal";

const SOCIALS = [
  { label: "Instagram", href: "https://www.instagram.com/astrovadept/", icon: siInstagram },
  { label: "TikTok", href: "https://www.tiktok.com/@astrovadept", icon: siTiktok },
  { label: "Pinterest", href: "https://www.pinterest.com/astrovadept", icon: siPinterest },
] as const;

const SUPPORT_EMAIL = "support@astrovadept.com";

export default function Footer() {
  // Read at render time, so it rolls over on January 1 with no code change
  const year = new Date().getFullYear();
  const animations = useAnimations();
  const { ref, shown } = useReveal<HTMLElement>(); // fades in when scrolled to

  return (
    <footer ref={ref} className={shown ? "footer" : "footer footer--waiting"}>
      <div className="footer__grid">
        <div className="footer__about">
          <p className="footer__brand">ASTROVA DEPT.</p>
          <h2 className="footer__title footer__contact">Contact</h2>
          <p className="footer__links">
            <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>
          </p>
        </div>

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
          </ul>
        </nav>

        <div>
          <h2 className="footer__title">ASTROVA's Socials</h2>
          <ul className="footer__links">
            {SOCIALS.map(({ label, href, icon }) => (
              <li key={label}>
                {/* New tab, and the other site gets no handle back to ours */}
                <a href={href} target="_blank" rel="noopener noreferrer">
                  {/* Decorative: the name beside it is what screen readers announce */}
                  <svg className="footer__icon" viewBox="0 0 24 24" aria-hidden="true">
                    <path d={icon.path} />
                  </svg>
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </div>

        <SignupForm />
      </div>

      <p className="footer__legal">© {year} ASTROVA DEPT. All rights reserved.</p>
      {!deviceAsksForLessMotion() && (
        <button type="button" className="footer__motion" aria-pressed={animations} onClick={() => setAnimations(!animations)}>
          Animations: {animations ? "On" : "Off"}
        </button>
      )}
    </footer>
  );
}
