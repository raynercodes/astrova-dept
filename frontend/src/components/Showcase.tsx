import { useEffect, useState } from "react";
import { fetchSlides, heroImageUrl } from "../api/hero";
import galaxyTee from "../assets/mockup-galaxy-tee.webp";
import hat from "../assets/mockup-hat.webp";
import soulTee from "../assets/mockup-soul-tee.webp";
import { useAnimations } from "../preferences";

interface Slide {
  readonly name: string;
  readonly src: string;
  readonly alt: string;
}

// Shown until something else is chosen under Admin > Hero
const SLIDES: readonly Slide[] = [
  { name: "Cosmic soul tee", src: soulTee, alt: "ASTROVA cosmic soul T-shirt, front and back" },
  { name: "Galaxy logo tee", src: galaxyTee, alt: "ASTROVA galaxy logo T-shirt, front and back" },
  { name: "Orbit cap", src: hat, alt: "ASTROVA washed black cap with orbital logo" },
];

export const SLIDE_MS = 5000;

export default function Showcase() {
  const [active, setActive] = useState(0);
  // null while we ask, so the built-in pictures don't flash before your own appear
  const [slides, setSlides] = useState<readonly Slide[] | null>(null);
  const animations = useAnimations(); // off via Site settings or the device's reduced motion

  useEffect(() => {
    let gone = false;
    fetchSlides()
      .then((chosen) => chosen.map((s) => ({ name: s.name, src: heroImageUrl(s.name), alt: s.alt })))
      .catch(() => []) // the server being down must never leave the hero empty
      .then((chosen) => !gone && setSlides(chosen.length ? chosen : SLIDES));
    return () => { gone = true; };
  }, []);

  const count = slides?.length ?? 0;
  useEffect(() => {
    if (!animations || count < 2) return;
    const timer = window.setInterval(() => setActive((i) => (i + 1) % count), SLIDE_MS);
    return () => window.clearInterval(timer);
  }, [animations, count]);

  return (
    <section className="showcase" aria-label="Product previews">
      <div className="showcase__stage">
        {(slides ?? []).map((slide, i) => (
          <img
            key={slide.name}
            className={i === active ? "showcase__slide showcase__slide--active" : "showcase__slide"}
            src={slide.src}
            alt={slide.alt}
            aria-hidden={i !== active}
            width="1255"
            height="718"
          />
        ))}
      </div>
    </section>
  );
}
