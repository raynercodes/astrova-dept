export const COLOR_SUGGESTIONS = ["Black", "Washed black", "Charcoal", "White", "Cream", "Silver", "Grey", "Navy"];

const parse = (value: string): string[] => value.split(",").map((v) => v.trim()).filter(Boolean);

interface Props {
  value: string; // comma separated, exactly as typed
  onChange: (value: string) => void;
  name?: string;
  required?: boolean;
}

/** A colors box with one tap suggestions underneath. Tapping a chosen one removes it. */
export default function ColorField({ value, onChange, name, required }: Props) {
  const chosen = parse(value);
  const has = (color: string) => chosen.some((c) => c.toLowerCase() === color.toLowerCase());

  const toggle = (color: string) =>
    onChange(
      (has(color) ? chosen.filter((c) => c.toLowerCase() !== color.toLowerCase()) : [...chosen, color]).join(", "),
    );

  return (
    <div className="color-field">
      <label>
        Colors (comma separated)
        <input name={name} value={value} required={required} placeholder="Washed black, Charcoal" onChange={(e) => onChange(e.target.value)} />
      </label>
      <div className="chips" role="group" aria-label="Suggested colors">
        {COLOR_SUGGESTIONS.map((color) => (
          <button key={color} type="button" className="chip" aria-pressed={has(color)} onClick={() => toggle(color)}>
            {has(color) ? "✓ " : "+ "}{color}
          </button>
        ))}
      </div>
    </div>
  );
}
