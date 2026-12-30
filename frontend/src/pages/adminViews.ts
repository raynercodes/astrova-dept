// The admin categories. Each is its own screen, picked from the three line menu.
export const ADMIN_VIEWS = [
  { id: "metrics", label: "Metrics" },
  { id: "catalog", label: "Manage Catalog" },
  { id: "inventory", label: "Edit Catalog and Inventory" },
  { id: "hero", label: "Hero" },
  { id: "emails", label: "Email List" },
  { id: "accounts", label: "Accounts" },
] as const;

export type AdminView = (typeof ADMIN_VIEWS)[number]["id"];

/** "#inventory" -> "inventory"; anything else shows Metrics. */
export const viewFromHash = (hash: string): AdminView =>
  ADMIN_VIEWS.find((v) => `#${v.id}` === hash)?.id ?? "metrics";
