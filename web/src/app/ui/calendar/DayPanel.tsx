import { formatLong, todayKey } from '../../lib/days.ts';
import type { Design } from '../../lib/design.ts';
import { pageTitle } from '../../lib/markdown.ts';
import type { DayIndex } from '../../lib/markers.ts';
import { useDiary } from '../context.tsx';
import { EntryCard } from '../EntryCard.tsx';
import { MoodGlyph } from '../Mood.tsx';
import { TaskRow } from '../todo/TaskRow.tsx';
import { DayTaskAdd } from './DayTaskAdd.tsx';

/** The selected day's pages and tasks (SPEC §6.2). Tasks tick in place and stay. */
export function DayPanel({ day, index, hidden, design = 'classic' }: { day: string; index?: DayIndex; hidden: boolean; design?: Design }) {
  const { store, openTask, openComposer } = useDiary();
  const entries = index?.entries ?? [];
  const tasks = index?.tasks ?? [];
  if (design === 'daylight') {
    // Daylight (SPEC §6.23): the day on a white sheet — Journal, then To-do with its own add field.
    return (
      <section className="day-panel dl-sheet" aria-label={formatLong(day)} style={hidden ? { visibility: 'hidden' } : undefined}>
        <header><h2 className="title2">{formatLong(day)}</h2></header>
        <div className="body" key={day}>
          <OnThisDay day={day} />
          <div className="dl-section-head"><h3 className="caption">Journal</h3>
            {entries.length > 0 && <button className="text-btn" onClick={() => openComposer({ dayKey: day })}>+ Write</button>}</div>
          {entries.length ? entries.map((e, i) => <EntryCard key={e.id} entry={e} style={{ animationDelay: `${i * 30}ms` }} />) : (
            <button className="dl-write" onClick={() => openComposer({ dayKey: day })}>{day === todayKey() ? "Write today's page" : 'Write a page for this day'}</button>
          )}
          {store.showsTodo && (
            <>
              <div className="dl-section-head"><h3 className="caption">To-do</h3></div>
              {tasks.map((t) => <TaskRow key={t.id} task={t} onToggle={() => store.setTaskDone(t.id, !t.data.isCompleted)} />)}
              <DayTaskAdd day={day} />
            </>
          )}
        </div>
      </section>
    );
  }
  return (
    <section className="day-panel glass" aria-label={formatLong(day)} style={hidden ? { visibility: 'hidden' } : undefined}>
      <header>
        <h2 className="title2">{formatLong(day)}</h2>
      </header>
      <div className="body" key={day}>
        <OnThisDay day={day} />
        {entries.length === 0 && tasks.length === 0 ? (
          // One calm line (Batch K): a page comes from the floating +, so only "Add task" is here.
          <p className="day-empty callout ink2">
            Nothing written yet. {store.showsTodo && <button className="text-btn" onClick={() => openTask({ dayKey: day })}>Add task</button>}
          </p>
        ) : (
          <>
            {entries.length > 0 && <h3 className="caption ink3 section-label">Pages</h3>}
            {entries.map((e, i) => <EntryCard key={e.id} entry={e} style={{ animationDelay: `${i * 30}ms` }} />)}
            {tasks.length > 0 && <h3 className="caption ink3 section-label">Tasks</h3>}
            {tasks.map((t, i) => (
              <TaskRow key={t.id} task={t} style={{ animationDelay: `${(entries.length + i) * 30}ms` }}
                onToggle={() => store.setTaskDone(t.id, !t.data.isCompleted)} />
            ))}
          </>
        )}
      </div>
    </section>
  );
}

/** Pages from this date in earlier years, newest first (Batch J). */
export function OnThisDay({ day }: { day: string }) {
  const { store, openEntry } = useDiary();
  const earlier = store.entries().filter((e) => e.data.dayKey.slice(5) === day.slice(5) && e.data.dayKey < day)
    .sort((a, b) => b.data.dayKey.localeCompare(a.data.dayKey));
  if (!earlier.length) return null;
  return (
    <div className="on-this-day">
      <h3 className="caption" style={{ color: 'var(--accent-text)' }}>On this day</h3>
      {earlier.slice(0, 3).map((e) => (
        <button key={e.id} onClick={() => openEntry(e.id)}>
          <b>{e.data.dayKey.slice(0, 4)}</b><span>{pageTitle(e.data.title, e.data.bodyMarkdown)}</span>{e.data.mood ? <MoodGlyph mood={e.data.mood} size={16} /> : null}
        </button>
      ))}
      {earlier.length > 3 && <p className="caption ink3">and {earlier.length - 3} more</p>}
    </div>
  );
}
