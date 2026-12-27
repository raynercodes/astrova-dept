import galaxyAcross from "../assets/galaxy-horizontal.svg";
import galaxyDown from "../assets/galaxy-vertical.svg";
import galaxyAcrossStill from "../assets/galaxy-horizontal-still.svg";
import galaxyDownStill from "../assets/galaxy-vertical-still.svg";
import wordmark from "../assets/wordmark.webp";
import { useAnimations } from "../preferences";
import Showcase from "./Showcase";

// Desktop: logo on the left, products on the right. Phones: logo first, products underneath.
export default function Hero() {
  const animations = useAnimations();

  return (
    <main className="hero">
      <div className="hero__content">
        <h1>
          <img className="hero__wordmark" src={wordmark} alt="ASTROVA DEPT." width="1640" height="667" />
        </h1>
        <p className="hero__tagline">See beyond reality.</p>
        <a className="hero__cta" href="/shop">Shop Now</a>
      </div>
      {/* Decorative streak between logo and products: vertical on desktop, horizontal on phones */}
      <picture className="hero__galaxy">
        <source media="(max-width: 900px)" srcSet={animations ? galaxyAcross : galaxyAcrossStill} />
        <img src={animations ? galaxyDown : galaxyDownStill} alt="" />
      </picture>
      <Showcase />
    </main>
  );
}
