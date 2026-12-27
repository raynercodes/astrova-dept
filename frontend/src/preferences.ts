// The visitor's own choice about movement on the site, remembered on their device.
import { useSyncExternalStore } from "react";

const KEY = "astrova-motion";
const listeners = new Set<() => void>();
let fallback = ""; // used when the browser blocks storage (some private modes)

const read = (): string => {
  try {
    return window.localStorage.getItem(KEY) ?? fallback;
  } catch {
    return fallback;
  }
};

export const deviceAsksForLessMotion = (): boolean =>
  window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;

export function setAnimations(on: boolean): void {
  fallback = on ? "on" : "off";
  try {
    window.localStorage.setItem(KEY, fallback);
  } catch {
    // keeping it for this visit is enough
  }
  listeners.forEach((notify) => notify());
}

const subscribe = (notify: () => void) => {
  listeners.add(notify);
  return () => void listeners.delete(notify);
};

/** True when things may move: the device allows it and the visitor hasn't switched it off. */
export const useAnimations = (): boolean =>
  useSyncExternalStore(subscribe, () => !deviceAsksForLessMotion() && read() !== "off");
