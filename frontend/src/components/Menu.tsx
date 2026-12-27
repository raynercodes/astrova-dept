import { useEffect, useRef, useState } from "react";
import { CATEGORIES, DEPARTMENTS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";

export default function Menu() {
  const [open, setOpen] = useState(false);
  const opener = useRef<HTMLButtonElement>(null);
  const closer = useRef<HTMLButtonElement>(null);
  const animations = useAnimations();

  const close = () => {
    setOpen(false);
    opener.current?.focus(); // put keyboard users back where they were
  };

  useEffect(() => {
    if (!open) return;
    closer.current?.focus();
    document.body.style.overflow = "hidden"; // the page behind shouldn't scroll
    const onKey = (event: KeyboardEvent) => event.key === "Escape" && close();
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <>
      <button ref={opener} type="button" className="menu-button" aria-label="Open menu" aria-expanded={open} onClick={() => setOpen(true)}>
        <span /><span /><span />
      </button>

      {open && (
        <div className="drawer">
          <div className="drawer__backdrop" onClick={close} />
          <div className="drawer__panel" role="dialog" aria-modal="true" aria-label="Menu">
            <button ref={closer} type="button" className="drawer__close" aria-label="Close menu" onClick={close}>×</button>

            {/* A plain GET form: it opens /shop?q=... with no extra code */}
            <form className="drawer__search" role="search" action="/shop">
              <input type="search" name="q" aria-label="Search products" placeholder="Search" maxLength={100} required />
              <button type="submit">Search</button>
            </form>

            <nav aria-label="Menu">
              {DEPARTMENTS.map((department) => (
                <details key={department.slug}>
                  <summary>{department.label}</summary>
                  <ul>
                    {CATEGORIES.map((category) => (
                      <li key={category.slug}>
                        <a href={`/shop/${department.slug}/${category.slug}`}>{category.label}</a>
                      </li>
                    ))}
                  </ul>
                </details>
              ))}
              <a className="drawer__link" href="/collections">Collections</a>
              <details>
                <summary>Site settings</summary>
                <ul>
                  <li>
                    <button type="button" className="drawer__setting" aria-pressed={animations} disabled={deviceAsksForLessMotion()} onClick={() => setAnimations(!animations)}>
                      Animations: {animations ? "On" : "Off"}
                    </button>
                    {deviceAsksForLessMotion() && <p className="drawer__note">Your device is set to reduce motion.</p>}
                  </li>
                </ul>
              </details>
            </nav>
          </div>
        </div>
      )}
    </>
  );
}
