import { useEffect, useState, type ChangeEvent } from "react";
import {
  chooseHero, deleteHeroImage, fetchHeroSettings, heroImageUrl, uploadHeroImages,
  type HeroSettings, type HeroSource,
} from "../api/hero";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";
const CHOICES: { source: HeroSource; label: string }[] = [
  { source: "default", label: "Built-in mock ups" },
  { source: "collection", label: "A collection" },
  { source: "custom", label: "My own mock ups" },
];

interface Props {
  password: string;
  version: number; // collections may have changed
}

/** Chooses what rotates on the right side of the home page. */
export default function HeroEditor({ password, version }: Props) {
  const [saved, setSaved] = useState<HeroSettings | null>(null);
  const [source, setSource] = useState<HeroSource>("default");
  const [collection, setCollection] = useState("");
  const [collections, setCollections] = useState<string[]>([]);
  const [status, setStatus] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetchHeroSettings(password).then(
      (settings) => {
        setSaved(settings);
        setSource(settings.source);
        setCollection(settings.collection);
      },
      (e: Error) => setError(e.message),
    );
  }, [password]);

  useEffect(() => {
    fetch(`${API_URL}/collections`)
      .then((r) => (r.ok ? r.json() : []))
      .then((names: unknown) => setCollections(Array.isArray(names) ? (names as string[]) : []))
      .catch(() => setCollections([]));
  }, [version]);

  async function run(work: () => Promise<HeroSettings>, done: string) {
    setBusy(true);
    setStatus("");
    setError("");
    try {
      setSaved(await work());
      setStatus(done);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function upload(event: ChangeEvent<HTMLInputElement>) {
    const files = Array.from(event.target.files ?? []);
    event.target.value = ""; // so the same file can be picked again
    if (files.length) void run(() => uploadHeroImages(password, files), "Uploaded.");
  }

  const images = saved?.images ?? [];
  const incomplete = (source === "collection" && !collection) || (source === "custom" && images.length === 0);

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Hero</h2>
      <div className="admin__body">
        <p className="admin__note">What rotates on the right side of your home page.</p>

        <fieldset className="hero-choice" disabled={!saved}>
          <legend>Show</legend>
          {CHOICES.map((c) => (
            <label key={c.source}>
              <input type="radio" name="hero-source" checked={source === c.source} onChange={() => setSource(c.source)} />
              {c.label}
            </label>
          ))}
        </fieldset>

        {source === "collection" && (
          <label className="hero-choice__collection">
            Collection
            <select value={collection} onChange={(e) => setCollection(e.target.value)}>
              <option value="">Choose one</option>
              {collections.map((name) => <option key={name}>{name}</option>)}
            </select>
            <span className="admin__note">Shows the first photo of each product in it (up to 8).</span>
          </label>
        )}

        {source === "custom" && (
          <div className="hero-mockups">
            <p className="admin__note">Up to 8. A transparent or black background looks best on the black hero.</p>
            <ul>
              {images.map((name, i) => (
                <li key={name}>
                  <img src={heroImageUrl(name)} alt={`Mock up ${i + 1}`} />
                  <button type="button" disabled={busy} aria-label={`Delete mock up ${i + 1}`}
                    onClick={() => window.confirm("Delete this mock up?") && void run(() => deleteHeroImage(password, name), "Deleted.")}>
                    Delete
                  </button>
                </li>
              ))}
            </ul>
            <label className="hero-mockups__add">
              Add mock ups
              <input type="file" multiple accept="image/jpeg,image/png,image/webp" disabled={busy} onChange={upload} />
            </label>
          </div>
        )}

        <button type="submit" className="hero-choice__save" disabled={busy || incomplete}
          onClick={() => void run(() => chooseHero(password, source, collection), "Saved. Your home page is updated.")}>
          Save hero
        </button>
        {status && <p role="status">{status}</p>}
        {error && <p role="alert">{error}</p>}
      </div>
    </section>
  );
}
