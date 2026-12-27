// The shopping bag lives on the visitor's device. It only remembers WHICH items and
// how many; names and prices are always read fresh from the catalog.
import { useSyncExternalStore } from "react";

export interface BagLine {
  productId: string;
  size: string;
  color: string;
  quantity: number;
}

const KEY = "astrova-bag";
export const MAX_QUANTITY = 10; // same limits the server enforces
export const MAX_LINES = 20;

const listeners = new Set<() => void>();
let lines: readonly BagLine[] = load();

function load(): BagLine[] {
  try {
    const saved: unknown = JSON.parse(window.localStorage.getItem(KEY) ?? "[]");
    // Anything on the device could be stale or edited, so keep only well formed lines
    return Array.isArray(saved)
      ? saved.filter(
          (l): l is BagLine =>
            typeof l?.productId === "string" && typeof l.size === "string" &&
            typeof l.color === "string" && Number.isInteger(l.quantity) && l.quantity > 0,
        )
      : [];
  } catch {
    return [];
  }
}

function save(next: readonly BagLine[]): void {
  lines = next;
  try {
    window.localStorage.setItem(KEY, JSON.stringify(next));
  } catch {
    // storage blocked: the bag still works until the page is left
  }
  listeners.forEach((notify) => notify());
}

export const sameLine = (a: BagLine, b: Omit<BagLine, "quantity">): boolean =>
  a.productId === b.productId && a.size === b.size && a.color === b.color;

export function addToBag(item: Omit<BagLine, "quantity">): void {
  const existing = lines.find((l) => sameLine(l, item));
  if (existing) return setQuantity(item, existing.quantity + 1);
  if (lines.length < MAX_LINES) save([...lines, { ...item, quantity: 1 }]);
}

export function setQuantity(item: Omit<BagLine, "quantity">, quantity: number): void {
  const clamped = Math.min(Math.max(quantity, 0), MAX_QUANTITY);
  save(
    clamped === 0
      ? lines.filter((l) => !sameLine(l, item))
      : lines.map((l) => (sameLine(l, item) ? { ...l, quantity: clamped } : l)),
  );
}

export const clearBag = (): void => save([]);

const subscribe = (notify: () => void) => {
  listeners.add(notify);
  return () => void listeners.delete(notify);
};

export const useBag = (): readonly BagLine[] => useSyncExternalStore(subscribe, () => lines);
