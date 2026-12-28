import mark from "../assets/mark.svg";
import AccountLink from "./AccountLink";
import BagLink from "./BagLink";
import DesktopNav from "./DesktopNav";
import HeaderSearch from "./HeaderSearch";
import Menu from "./Menu";

// Wide screens: logo, links in the middle, search and bag. Phones: menu, logo, bag.
export default function Header() {
  return (
    <header className="header">
      <div className="header__menu">
        <Menu />
      </div>
      <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
        <img src={mark} alt="" width="56" height="56" />
      </a>
      <DesktopNav />
      <div className="header__right">
        <HeaderSearch />
        <AccountLink />
        <BagLink />
      </div>
    </header>
  );
}
