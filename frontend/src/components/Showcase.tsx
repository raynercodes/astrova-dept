import { useEffect, useState } from "react";
import galaxyTee from "../assets/mockup-galaxy-tee.webp";
import hat from "../assets/mockup-hat.webp";
import soulTee from "../assets/mockup-soul-tee.webp";
import { useAnimations } from "../preferences";

interface Slide {
  readonly name: string;
  readonly src: string;
  readonly alt: string;
}

// Add a product here and it joins the rotation. All images share one canvas size (1255x718).
const SLIDES: readonly Slide[] = [
  { name: "Cosmic soul tee", src: soulTee, alt: "ASTROVA cosmic soul T-shirt, front and back" },
  { name: "Galaxy logo tee", src: galaxyTee, alt: "ASTROVA galaxy logo T-shirt, front and back" },
  { name: "Orbit cap", src: hat, alt: "ASTROVA washed black cap with orbital logo" },
];

export const SLIDE_MS = 5000;

export default function Showcase() {
  const [active, setActive] = useState(0);
  const animations = useAnimations(); // off via Site settings or the device's reduced motion

  useEffect(() => {
    if (!animations) return;
    const timer = window.setInterval(() => setActive((i) => (i + 1) % SLIDES.length), SLIDE_MS);
    return () => window.clearInterval(timer);
  }, [animations]);

  return (
    <section className="showcase" aria-label="Product previews">
      <div className="showcase__stage">
        {SLIDES.map((slide, i) => (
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
