/** Mood (Batch J): five steps, each with Folio's own face, the same as the iPhone's `MoodGlyph`. */
export const MOODS = [
  { value: 1, title: 'Rough', color: 'var(--mood-rough)' },
  { value: 2, title: 'Low', color: 'var(--mood-low)' },
  { value: 3, title: 'Okay', color: 'var(--mood-okay)' },
  { value: 4, title: 'Good', color: 'var(--mood-good)' },
  { value: 5, title: 'Great', color: 'var(--mood-great)' },
] as const;

/** A synced mood, or undefined when missing or off the scale (a crafted record). */
export const moodOf = (value: unknown) => MOODS.find((m) => m.value === value);

const INK = 'rgb(41 31 51 / 0.86)';
const MOUTHS: Record<number, string> = { 1: 'M33 75Q50 54 67 75', 2: 'M36 70Q50 60 64 70', 3: 'M36 66H64', 4: 'M32 61Q50 81 68 61' };

/** The face on a 100-unit square, the same shapes as `MoodGlyph.swift`; brows and cheeks from 24 px up. */
export function MoodGlyph({ mood, size = 18 }: { mood?: number; size?: number }) {
  const m = moodOf(mood);
  if (!m) return null;
  const small = size < 24;
  const eye = { r: small ? 6.5 : 5.5, cy: m.value === 1 ? 46 : 42 };
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true" style={{ flex: 'none' }}
      fill="none" stroke={INK} strokeWidth={small ? 9 : 6.5} strokeLinecap="round" strokeLinejoin="round">
      <circle cx="50" cy="50" r="50" fill={m.color} stroke="none" />
      {m.value === 5 ? <path d="M23 45Q32 31 41 45M59 45Q68 31 77 45" />
        : <g fill={INK} stroke="none"><circle cx="34" {...eye} /><circle cx="66" {...eye} /></g>}
      {!small && m.value === 1 && <path d="M24 35L39 28M76 35L61 28" strokeWidth="5" />}
      {!small && m.value >= 4 && <g fill="rgb(237 69 89 / 0.35)" stroke="none"><ellipse cx="20" cy="58" rx="7" ry="5" /><ellipse cx="80" cy="58" rx="7" ry="5" /></g>}
      {m.value === 5 ? <path d="M29 57H71C69 89 31 89 29 57Z" fill={INK} stroke="none" /> : <path d={MOUTHS[m.value]} />}
    </svg>
  );
}

/** The five faces in a row: the chosen one lifts and the others fade; clicking it again clears it. */
export function MoodFaces({ value, onChange, size, label }: { value?: number; onChange: (mood: number | undefined) => void; size: number; label: string }) {
  return (
    <div className={`mood-faces${value ? ' chosen' : ''}`} role="radiogroup" aria-label={label}>
      {MOODS.map((m) => (
        <button key={m.value} role="radio" aria-checked={value === m.value} onClick={() => onChange(value === m.value ? undefined : m.value)}>
          <MoodGlyph mood={m.value} size={size} /><span>{m.title}</span>
        </button>
      ))}
    </div>
  );
}
