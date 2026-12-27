import type { FormEvent } from "react";

interface Props {
  /** Handle the search here instead of opening the shop (the admin panel does this). */
  onSearch?: (query: string) => void;
}

/** Without `onSearch` it is a plain GET form that opens /shop?q=... */
export default function SearchForm({ onSearch }: Props) {
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    if (!onSearch) return;
    event.preventDefault();
    onSearch(String(new FormData(event.currentTarget).get("q") ?? "").trim());
  }

  return (
    <form className="drawer__search" role="search" action="/shop" onSubmit={handleSubmit}>
      <input type="search" name="q" aria-label="Search products" placeholder="Search" maxLength={100} required />
      <button type="submit">Search</button>
    </form>
  );
}
