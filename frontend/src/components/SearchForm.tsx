import type { FormEvent } from "react";

interface Props {
  /** Handle the search here instead of opening the shop (the admin panel does this). */
  onSearch?: (query: string) => void;
  /** "menu" is the rounded search inside the 3-line menus. */
  variant?: "plain" | "menu";
}

/** Without `onSearch` it is a plain GET form that opens /shop?q=... */
export default function SearchForm({ onSearch, variant = "plain" }: Props) {
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    if (!onSearch) return;
    event.preventDefault();
    onSearch(String(new FormData(event.currentTarget).get("q") ?? "").trim());
  }

  if (variant === "menu") {
    return (
      <form className="menu-search" role="search" action="/shop" onSubmit={handleSubmit}>
        <svg className="menu-search__lens" viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.5" cy="10.5" r="7" /><path d="M15.7 15.7 21 21" /></svg>
        {/* enterKeyHint puts "Search" on the phone keyboard's return key */}
        <input type="search" name="q" aria-label="Search products" placeholder={onSearch ? "Search" : "Search the store"} enterKeyHint="search" maxLength={100} required />
        {/* A reset button empties the box with no extra code; CSS hides it while the box is empty */}
        <button type="reset" className="menu-search__clear" aria-label="Clear search">×</button>
        <button type="submit" className="menu-search__go" aria-label="Search">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
        </button>
      </form>
    );
  }

  return (
    <form className="drawer__search" role="search" action="/shop" onSubmit={handleSubmit}>
      <input type="search" name="q" aria-label="Search products" placeholder="Search" maxLength={100} required />
      <button type="submit">Search</button>
    </form>
  );
}
