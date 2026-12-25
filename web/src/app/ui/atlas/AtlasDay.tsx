import { useEffect, useMemo, useState } from 'react';
import { createPortal } from 'react-dom';
import { formatDayMonth, parseDayKey, todayKey } from '../../lib/days.ts';
import { escape, pageTitle, plainText } from '../../lib/markdown.ts';
import { byTimeInDay } from '../../lib/markers.ts';
import { OnThisDay } from '../calendar/DayPanel.tsx';
import { DayTaskAdd } from '../calendar/DayTaskAdd.tsx';
import { PhotoImg } from '../common.tsx';
import { useDiary } from '../context.tsx';
import { Icon } from '../Icons.tsx';
import { TaskRow } from '../todo/TaskRow.tsx';

/**
 * An Atlas day, full screen (SPEC §6.23, `AtlasDayView`): weekday, big date, the day's pages as
 * cards with "Add a page", On this day, its to-dos with the inline add, and "One more line about
 * this day…", which saves a page on the day.
 */
export function AtlasDay({ day, label, onClose }: { day: string; label: string; onClose: () => void }) {
  const { store, openComposer, openEntry, toast } = useDiary();
  const [line, setLine] = useState('');
  const entries = useMemo(() => store.entries().filter((e) => e.data.dayKey === day).sort(byTimeInDay), [store.revision, day]);
  const tasks = store.tasks().filter((t) => t.data.dayKey === day);
  const date = parseDayKey(day);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape' && !document.querySelector('.sheet, .modal')) onClose(); };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  function saveLine(event: React.FormEvent) {
    event.preventDefault();
    const text = line.trim();
    if (!text) return;
    const now = new Date();
    store.put('entry', { title: '', bodyMarkdown: escape(text), dayKey: day, createdAt: Date.now(),
      minutesFromMidnight: day === todayKey() ? now.getHours() * 60 + now.getMinutes() : undefined, categoryID: store.settings?.defaultCategoryID });
    setLine('');
    toast(`Saved to ${formatDayMonth(day)}`);
  }

  // On the page itself, above the tab bar, as the iPhone's day covers the whole screen.
  return createPortal(
    <div className="atlas-day" role="dialog" aria-modal="true" aria-label={label}>
      <div className="atlas-day-scroll">
        <button className="atlas-round back" aria-label="Back to the month" autoFocus onClick={onClose}><Icon name="chevronLeft" /></button>
        <p className="caption ink2">{date.toLocaleDateString(undefined, { weekday: 'long' })}</p>
        <h2 className="atlas-date">{date.toLocaleDateString(undefined, { day: 'numeric', month: 'long' })}</h2>
        <div className="atlas-cards">
          {entries.map((e) => {
            const photo = store.photosOf(e.id)[0];
            return (
              <button key={e.id} className={`atlas-card${photo ? ' photo' : ''}`} onClick={() => openEntry(e.id)}>
                {photo ? <PhotoImg id={photo.id} rendition="display" /> : <span className="atlas-card-text">{plainText(e.data.bodyMarkdown).slice(0, 160)}</span>}
                {/* A text card already shows the words; a title is added only when the page has one. */}
                {(photo || e.data.title.trim()) && <b>{pageTitle(e.data.title, e.data.bodyMarkdown, store.photosOf(e.id).length)}</b>}
              </button>
            );
          })}
          <button className="atlas-card add" onClick={() => openComposer({ dayKey: day })}>
            <Icon name="plus" /><b>Add a page</b><small className="ink2">Photos, mood, place</small>
          </button>
        </div>
        <OnThisDay day={day} />
        {store.showsTodo && (
          <>
            <h3 className="caption ink2 atlas-label">To-do</h3>
            {tasks.map((t) => <TaskRow key={t.id} task={t} onToggle={() => store.setTaskDone(t.id, !t.data.isCompleted)} />)}
            <DayTaskAdd day={day} />
          </>
        )}
      </div>
      <form className="atlas-line glass" onSubmit={saveLine}>
        <input aria-label="One more line about this day" placeholder="One more line about this day…" value={line} maxLength={2000} onChange={(e) => setLine(e.target.value)} />
        <button className="atlas-round" aria-label="Save" disabled={!line.trim()}><Icon name="check" /></button>
      </form>
    </div>,
    document.body,
  );
}
