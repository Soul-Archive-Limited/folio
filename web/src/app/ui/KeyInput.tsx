import { useLayoutEffect, useRef, useState } from 'react';
import { typedKey } from '../lib/base32.ts';

interface Props { id: string; label: string; lines: number[][]; value: string; onChange: (value: string) => void; autoFocus?: boolean }

/** The whole key: two lines of 4-5-4 (`recoveryKeyLines`). */
export const KEY_LINES = [[4, 5, 4], [4, 5, 4]];

/**
 * Types a recovery key, or its last four, into boxes laid out the way the key is written, as the
 * iPhone's `KeyField`. One see-through input does the typing; the boxes under it show the result.
 */
export default function KeyInput({ id, label, lines, value, onChange, autoFocus }: Props) {
  const input = useRef<HTMLInputElement>(null);
  const boxes = useRef<HTMLDivElement>(null);
  const [cursor, setCursor] = useState({ start: 0, end: 0 });
  const [focused, setFocused] = useState(false);
  const limit = lines.flat().reduce((a, b) => a + b, 0);

  // React puts the cursor at the end when it corrects what was typed; put it back.
  useLayoutEffect(() => {
    if (document.activeElement === input.current) input.current?.setSelectionRange(cursor.start, cursor.end);
  }, [cursor]);

  function change(raw: string, position: number) {
    const clean = typedKey(raw);
    if (clean.length > limit && raw.length === value.length + 1) return setCursor({ ...cursor }); // full
    const next = clean.slice(0, limit);
    // Correcting one character: carry on from the end.
    const corrected = cursor.end - cursor.start === 1 && next.length === value.length && next !== value;
    const at = corrected ? next.length : Math.min(typedKey(raw.slice(0, position)).length, next.length);
    onChange(next);
    setCursor({ start: at, end: at });
  }

  function paste(event: React.ClipboardEvent) {
    const key = typedKey(event.clipboardData.getData('text'));
    if (key.length < limit) return;
    event.preventDefault(); // enough to fill the field replaces whatever was there
    onChange(key.slice(0, limit));
    setCursor({ start: limit, end: limit });
  }

  /** A click on a character selects it, to type over. */
  function pick(event: React.MouseEvent) {
    const slots = [...boxes.current!.querySelectorAll('.slot')];
    const index = slots.findIndex((slot) => {
      const box = slot.getBoundingClientRect();
      return event.clientX >= box.left && event.clientX < box.right && event.clientY >= box.top && event.clientY < box.bottom;
    });
    setCursor(index >= 0 && index < value.length ? { start: index, end: index + 1 } : { start: value.length, end: value.length });
  }

  let next = 0;
  return (
    <div className="key-input">
      <div ref={boxes} aria-hidden="true">
        {lines.map((groups, line) => (
          <div className="key-line" key={line}>
            {groups.map((count, group) => {
              const first = next;
              next += count;
              const active = focused && cursor.start >= first && cursor.start < next;
              return (
                <span className={`key-box${active ? ' active' : ''}`} key={group}>
                  {Array.from({ length: count }, (_, i) => first + i).map((i) => {
                    const here = focused && i === cursor.start;
                    return <span className={`slot${here ? (cursor.end > i ? ' picked' : ' cursor') : ''}`} key={i}>{value[i] ?? ''}</span>;
                  })}
                </span>
              );
            })}
          </div>
        ))}
      </div>
      <input ref={input} id={id} aria-label={label} value={value} autoFocus={autoFocus} autoComplete="off" autoCapitalize="characters" autoCorrect="off" spellCheck={false}
        onChange={(e) => change(e.target.value, e.target.selectionStart ?? e.target.value.length)} onPaste={paste} onClick={pick}
        onSelect={(e) => { const { selectionStart, selectionEnd } = e.currentTarget; if (selectionStart !== cursor.start || selectionEnd !== cursor.end) setCursor({ start: selectionStart ?? 0, end: selectionEnd ?? 0 }); }}
        onFocus={() => setFocused(true)} onBlur={() => setFocused(false)} />
    </div>
  );
}
