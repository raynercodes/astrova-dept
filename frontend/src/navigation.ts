// One place for the site's menus: change a list here and every menu follows.
export const DEPARTMENTS = [
  { slug: "men", label: "Men" },
  { slug: "women", label: "Women" },
] as const;

export const CATEGORIES = [
  { slug: "t-shirts", label: "T-shirts" },
  { slug: "hoodies-jackets", label: "Hoodie & Jackets" },
  { slug: "pants", label: "Pants" },
  { slug: "shorts", label: "Shorts" },
] as const;

export type CategorySlug = (typeof CATEGORIES)[number]["slug"];

// Header and footer links. About and Vision don't have pages yet.
export const NAV_LINKS = [
  { label: "Shop", href: "/shop" },
  { label: "Collections", href: "/collections" },
  { label: "About", href: "/#about" },
  { label: "Vision", href: "/#vision" },
] as const;
