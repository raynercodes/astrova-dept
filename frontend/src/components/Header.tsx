import mark from "../assets/mark.svg";
import { NAV_LINKS } from "../navigation";
import BagLink from "./BagLink";
import Menu from "./Menu";

export default function Header() {
  return (
    <header className="header">
      <div className="header__left">
        <Menu />
        <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
          <img src={mark} alt="" width="56" height="56" />
        </a>
      </div>
      <div className="header__right">
        <nav aria-label="Main">
          <ul className="nav">
            {NAV_LINKS.map(({ label, href }) => (
              <li key={label}>
                <a href={href}>{label}</a>
              </li>
            ))}
          </ul>
        </nav>
        <BagLink />
      </div>
    </header>
  );
}
