import { useEffect, useRef, useState } from "react";

/**
 * Says when an element has been scrolled into view, so it can animate in.
 * Stays true afterwards. Without IntersectionObserver it is true from the start,
 * so content can never be left invisible.
 */
export function useReveal<T extends Element>() {
  const ref = useRef<T>(null);
  const [shown, setShown] = useState(() => typeof IntersectionObserver === "undefined");

  useEffect(() => {
    if (shown || !ref.current) return;
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((entry) => entry.isIntersecting)) setShown(true);
      },
      // Wait until it is a little way up the screen, not just peeking at the bottom edge
      { rootMargin: "0px 0px -12% 0px" },
    );
    observer.observe(ref.current);
    return () => observer.disconnect();
  }, [shown]);

  return { ref, shown };
}
