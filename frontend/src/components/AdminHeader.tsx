import mark from "../assets/mark.svg";
import { CATEGORIES, DEPARTMENTS } from "../navigation";

export default function AdminHeader() {
  return (
    <header className="admin-header">
      {/* <details> opens and closes without any code, and works from the keyboard */}
      <details className="admin-menu">
        <summary className="menu-button admin-menu__button" aria-label="Pages menu">
          <span /><span /><span />
        </summary>
        <nav className="admin-menu__panel" aria-label="Pages">
          <ul>
            <li><a href="/">Home</a></li>
            <li><a href="/shop">Shop</a></li>
            <li><a href="/collections">Collections</a></li>
            <li><a href="/cart">Bag</a></li>
          </ul>
          {DEPARTMENTS.map((department) => (
            <div key={department.slug}>
              <p>{department.label}</p>
              <ul>
                {CATEGORIES.map((category) => (
                  <li key={category.slug}>
                    <a href={`/shop/${department.slug}/${category.slug}`}>{category.label}</a>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </nav>
      </details>

      <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
        <img src={mark} alt="" width="56" height="56" />
      </a>
      <span aria-hidden="true" /> {/* balances the menu so the logo sits in the middle */}
    </header>
  );
}
