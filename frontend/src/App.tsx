import wordmark from "./assets/wordmark.webp";

// Data-driven nav: add a link here and it appears in the header
const NAV_LINKS = ["Shop", "Collections", "About", "Vision"] as const;

export default function App() {
  return (
    <>
      <header className="header">
        <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
          <img src="/mark.svg" alt="" width="48" height="43" />
        </a>
        <nav aria-label="Main">
          <ul className="nav">
            {NAV_LINKS.map((label) => (
              <li key={label}>
                <a href={`#${label.toLowerCase()}`}>{label}</a>
              </li>
            ))}
          </ul>
        </nav>
      </header>

      <main className="hero">
        <h1>
          <img className="hero__wordmark" src={wordmark} alt="ASTROVA DEPT." width="1100" height="491" />
        </h1>
        <p className="hero__tagline">See beyond reality.</p>
        {/* The collection page doesn't exist yet, so we say so instead of linking nowhere */}
        <p className="hero__note">The first collection is coming.</p>
      </main>

      <footer className="footer">Est. 2026</footer>
    </>
  );
}
