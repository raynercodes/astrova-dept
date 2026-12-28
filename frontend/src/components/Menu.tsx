import { useEffect, useRef, useState, type TouchEvent } from "react";
import { CATEGORIES, DEPARTMENTS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";
import SearchForm from "./SearchForm";

const CLOSE_MS = 120; // matches the slide-out in styles.css
const SWIPE_PX = 60; // how far left a finger travels to close the menu

export default function Menu() {
  const [open, setOpen] = useState(false);
  const [closing, setClosing] = useState(false);
  const opener = useRef<HTMLButtonElement>(null);
  const closer = useRef<HTMLButtonElement>(null);
  const animations = useAnimations();
  const touchStart = useRef<{ x: number; y: number } | null>(null);

  // Tapping the three lines while the menu is still sliding away brings it straight back
  const show = () => {
    setClosing(false);
    setOpen(true);
  };

  const finishClosing = () => {
    setOpen(false);
    setClosing(false);
    opener.current?.focus(); // put keyboard users back where they were
  };

  // Let the slide-out play before removing the drawer
  const close = () => (animations ? setClosing(true) : finishClosing());

  const onTouchStart = (event: TouchEvent) => {
    const finger = event.touches[0];
    touchStart.current = { x: finger.clientX, y: finger.clientY };
  };

  const onTouchEnd = (event: TouchEvent) => {
    const start = touchStart.current;
    touchStart.current = null;
    if (!start) return;
    const dx = event.changedTouches[0].clientX - start.x;
    const dy = event.changedTouches[0].clientY - start.y;
    if (dx < -SWIPE_PX && Math.abs(dx) > Math.abs(dy)) close(); // sideways, not scrolling
  };

  useEffect(() => {
    if (!closing) return;
    const timer = window.setTimeout(finishClosing, CLOSE_MS);
    return () => window.clearTimeout(timer);
  }, [closing]);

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
      <button ref={opener} type="button" className="menu-button" aria-label="Open menu" aria-expanded={open} onClick={show}>
        <span /><span /><span />
      </button>

      {open && (
        <div className={closing ? "drawer drawer--closing" : "drawer"} onTouchStart={onTouchStart} onTouchEnd={onTouchEnd}>
          <div className="drawer__backdrop" onClick={close} />
          <div className="drawer__panel" role="dialog" aria-modal="true" aria-label="Menu">
            <button ref={closer} type="button" className="drawer__close" aria-label="Close menu" onClick={close}>×</button>

            <SearchForm variant="menu" />

            <nav aria-label="Menu">
              <a className="drawer__link" href="/" aria-current={window.location.pathname === "/" ? "page" : undefined}>Home</a>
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
              <a className="drawer__link" href="/about">About</a>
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
