import { useRef } from "react";
import mark from "../assets/mark.svg";
import { ADMIN_VIEWS, type AdminView } from "../pages/adminViews";
import SearchForm from "./SearchForm";

interface Props {
  signedIn: boolean;
  view: AdminView;
  onSearch: (query: string) => void;
}

export default function AdminHeader({ signedIn, view, onSearch }: Props) {
  const menu = useRef<HTMLDetailsElement>(null);
  const close = () => menu.current?.removeAttribute("open");

  return (
    <header className="admin-header">
      {signedIn ? (
        /* <details> opens and closes without extra code, and works from the keyboard */
        <details ref={menu} className="admin-menu">
          <summary className="menu-button" aria-label="Admin menu">
            <span /><span /><span />
          </summary>
          <div className="admin-menu__panel">
            <SearchForm variant="menu" onSearch={(query) => { close(); onSearch(query); }} />
            <nav aria-label="Admin">
              <ul>
                {ADMIN_VIEWS.map(({ id, label }) => (
                  <li key={id}>
                    {/* Only the part after # changes, so the page doesn't reload and you stay signed in */}
                    <a href={`#${id}`} aria-current={view === id ? "page" : undefined} onClick={close}>{label}</a>
                  </li>
                ))}
              </ul>
            </nav>
          </div>
        </details>
      ) : (
        <span aria-hidden="true" />
      )}

      <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
        <img src={mark} alt="" width="56" height="56" />
      </a>
      <span aria-hidden="true" /> {/* balances the menu so the logo sits in the middle */}
    </header>
  );
}
