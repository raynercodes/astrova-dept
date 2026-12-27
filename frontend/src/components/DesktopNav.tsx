import { useEffect, useRef, useState } from "react";
import { fetchProducts } from "../api/products";
import { CATEGORIES, DEPARTMENTS } from "../navigation";

interface Option {
  label: string;
  href: string;
}

const departmentOptions = (slug: string, label: string): Option[] => [
  { label: `All ${label}`, href: `/shop/${slug}` },
  ...CATEGORIES.map((c) => ({ label: c.label, href: `/shop/${slug}/${c.slug}` })),
];

/** "Men", "Women", "Collections" across the top on wide screens. Hover, tap or Enter shows the options. */
export default function DesktopNav() {
  const [open, setOpen] = useState("");
  const [collections, setCollections] = useState<string[] | null>(null); // loaded the first time it's needed
  const nav = useRef<HTMLElement>(null);
  // A short grace period, so cutting a corner on the way to a link doesn't close the panel
  const leaving = useRef<number | undefined>(undefined);
  const stay = () => window.clearTimeout(leaving.current);
  const leave = () => {
    stay();
    leaving.current = window.setTimeout(() => setOpen(""), 200);
  };
  useEffect(() => stay, []);

  function show(label: string) {
    setOpen(label);
    if (label === "Collections" && !collections) {
      // Only collections that have something in them
      fetchProducts().then(
        (all) => setCollections([...new Set(all.map((p) => p.collection).filter(Boolean))].sort()),
        () => setCollections([]),
      );
    }
  }

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen("");
    const onPress = (e: Event) => !nav.current?.contains(e.target as Node) && setOpen("");
    window.addEventListener("keydown", onKey);
    window.addEventListener("pointerdown", onPress);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("pointerdown", onPress);
    };
  }, [open]);

  const items = [
    ...DEPARTMENTS.map((d) => ({ label: d.label as string, options: departmentOptions(d.slug, d.label) })),
    {
      label: "Collections",
      options: [
        { label: "All Collections", href: "/collections" },
        ...(collections ?? []).map((name) => ({ label: name, href: `/collections?${new URLSearchParams({ name })}` })),
      ],
    },
  ];

  return (
    <nav ref={nav} className="topnav" aria-label="Main"
      // The panel is inside the nav, so moving down into it doesn't count as leaving
      onPointerEnter={stay} onPointerLeave={(e) => e.pointerType !== "touch" && leave()}>
      <ul>
        {items.map(({ label, options }) => (
          <li key={label}
            // Touch screens have no hover; they use the click below
            onPointerEnter={(e) => e.pointerType !== "touch" && show(label)}
            onBlur={(e) => !e.currentTarget.contains(e.relatedTarget) && e.relatedTarget && setOpen("")}>
            <button type="button" aria-expanded={open === label} onClick={() => show(label)}>{label}</button>
            {open === label && (
              <ul className="topnav__options">
                {options.map((o) => <li key={o.href}><a href={o.href}>{o.label}</a></li>)}
              </ul>
            )}
          </li>
        ))}
      </ul>
    </nav>
  );
}
