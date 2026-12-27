import { useEffect, useRef, useState } from "react";
import SearchForm from "./SearchForm";

/** A ringed magnifying glass that turns into an X and opens a search bar across the page. */
export default function HeaderSearch() {
  const [open, setOpen] = useState(false);
  const panel = useRef<HTMLDivElement>(null);
  const button = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!open) return;
    panel.current?.querySelector("input")?.focus();
    const close = () => setOpen(false);
    const onKey = (e: KeyboardEvent) => {
      if (e.key !== "Escape") return;
      close();
      button.current?.focus();
    };
    const onPress = (e: Event) => {
      const target = e.target as Node;
      if (!panel.current?.contains(target) && !button.current?.contains(target)) close();
    };
    window.addEventListener("keydown", onKey);
    window.addEventListener("pointerdown", onPress);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("pointerdown", onPress);
    };
  }, [open]);

  return (
    <div className="header-search">
      <button ref={button} type="button" aria-label={open ? "Close search" : "Search"} aria-expanded={open} onClick={() => setOpen(!open)}>
        <svg className="header-search__lens" viewBox="0 0 24 24" aria-hidden="true">
          <circle cx="10.5" cy="10.5" r="7" />
          <path d="M15.7 15.7 21 21" />
        </svg>
        <svg className="header-search__cross" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18" /></svg>
      </button>
      {open && <div ref={panel} className="header-search__panel"><SearchForm /></div>}
    </div>
  );
}
