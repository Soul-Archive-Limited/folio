import { useState } from 'react';
import { parseQuickAdd } from '../../lib/quickadd.ts';
import { todayKey } from '../../lib/days.ts';
import { useDiary } from '../context.tsx';
import { Icon } from '../Icons.tsx';

/**
 * "Add a to-do for this day" (Daylight and Atlas, SPEC §6.23): understands dates and times like
 * the To-do bar, but a line that names no day goes on this day, never the inbox.
 */
export function DayTaskAdd({ day }: { day: string }) {
  const { store } = useDiary();
  const [text, setText] = useState('');
  function add(event: React.FormEvent) {
    event.preventDefault();
    const now = new Date();
    const parsed = parseQuickAdd(text, todayKey(), now.getHours() * 60 + now.getMinutes(), /-US$/.test(navigator.language));
    if (!parsed.title) return;
    const sortIndex = Math.max(-1, ...store.tasks().map((t) => t.data.sortIndex)) + 1;
    store.put('task', { title: parsed.title.slice(0, 200), dayKey: parsed.dayKey ?? day, minutesFromMidnight: parsed.minutesFromMidnight,
      isCompleted: false, sortIndex, createdAt: Date.now(), categoryID: store.settings?.defaultCategoryID });
    setText('');
  }
  return (
    <form className="day-add" onSubmit={add}>
      <input aria-label="Add a to-do for this day" placeholder="Add a to-do for this day" value={text} maxLength={200} onChange={(e) => setText(e.target.value)} />
      <button className="day-add-go" aria-label="Add" disabled={!text.trim()}><Icon name="plus" small /></button>
    </form>
  );
}
