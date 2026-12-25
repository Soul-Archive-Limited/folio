import { useMemo, useState } from 'react';
import { addDays, formatLong, localeFirstWeekday, monthGrid, monthName, monthOf, todayKey, weekdayNames } from '../../lib/days.ts';
import { designOf, TONIGHT_TITLES } from '../../lib/design.ts';
import { escape } from '../../lib/markdown.ts';
import { indexByDay, markerFor } from '../../lib/markers.ts';
import { PhotoImg } from '../common.tsx';
import { useDiary } from '../context.tsx';
import { EntryCard } from '../EntryCard.tsx';
import { MoodFaces, MoodGlyph, moodOf } from '../Mood.tsx';
import { TaskRow } from '../todo/TaskRow.tsx';

const KEPT = 'folio.tonightKept';
const keptIds = (): Record<string, string> => { try { return JSON.parse(localStorage.getItem(KEPT) ?? '{}'); } catch { return {}; } };

/** Day N of the year, as Atlas's title (`TonightDayCount.year`). */
const dayOfYear = (day: string) => Math.round((Date.parse(day) - Date.parse(`${day.slice(0, 4)}-01-01`)) / 86_400_000) + 1;

/**
 * Tonight (Daylight and Atlas, SPEC §6.23), as `TonightScreen`: how the day felt and one line,
 * kept as an ordinary page on today ("A good day"); today's open to-dos with move to tomorrow;
 * this month's days so far. No streaks, no scores.
 */
export default function TonightView() {
  const { store, openEntry, showDay, toast } = useDiary();
  const today = todayKey();
  const atlas = designOf(store.settings?.look) === 'atlas';
  const [mood, setMood] = useState<number>();
  const [line, setLine] = useState('');
  const index = useMemo(() => indexByDay(store), [store.revision]);
  const todays = index.get(today);
  const keptId = keptIds()[today];
  const kept = todays?.entries.find((e) => e.id === keptId);
  const open = (todays?.tasks ?? []).filter((t) => !t.data.isCompleted);
  const backdrop = todays?.entries.map((e) => store.photosOf(e.id)[0]?.id).find(Boolean)
    ?? [...index.keys()].sort().reverse().map((day) => markerFor(store, index.get(day)).thumbnailPhotoId).find(Boolean);
  const month = monthOf(today);
  const days = Array.from({ length: Number(today.slice(8)) }, (_, i) => `${today.slice(0, 8)}${String(i + 1).padStart(2, '0')}`);
  const written = days.filter((d) => index.get(d)?.entries.length).length;
  const moodTitle = moodOf(mood)?.title;
  const firstWeekday = store.settings?.firstWeekday ?? localeFirstWeekday();
  const leading = monthGrid(month, firstWeekday).indexOf(days[0]!);

  function keep() {
    if (!mood) return;
    const now = new Date();
    const id = store.put('entry', { title: TONIGHT_TITLES[mood]!, bodyMarkdown: escape(line.trim()), dayKey: today, mood,
      minutesFromMidnight: now.getHours() * 60 + now.getMinutes(), createdAt: Date.now(), categoryID: store.settings?.defaultCategoryID });
    // Only the last week is remembered, as on the iPhone.
    const recent = Object.fromEntries(Object.entries(keptIds()).filter(([day]) => day >= addDays(today, -7)));
    try { localStorage.setItem(KEPT, JSON.stringify({ ...recent, [today]: id })); } catch { /* private mode */ }
    setMood(undefined);
    setLine('');
    toast('Today is kept');
  }

  function moveToTomorrow(ids: string[]) {
    for (const id of ids) store.put('task', { dayKey: addDays(today, 1) }, id);
    toast(ids.length === 1 ? 'Moved to tomorrow' : `${ids.length} to-dos moved to tomorrow`);
  }

  return (
    <div className="scroll tonight">
      {backdrop && <div className="tonight-backdrop" aria-hidden="true"><PhotoImg id={backdrop} rendition="display" /></div>}
      <div className="page tonight-page">
        <header className="tonight-head">
          <h1 className="tonight-title">{atlas ? `Day ${dayOfYear(today)}` : 'Tonight'}</h1>
          <p className="callout ink2">{atlas ? `of ${today.slice(0, 4)} · ` : ''}{formatLong(today)}</p>
        </header>
        {kept ? (
          <section className="tonight-card">
            <p className="headline tonight-kept">Today is kept</p>
            <EntryCard entry={kept} />
            <p className="callout ink2">See you tomorrow. Add more to today any time with +.</p>
          </section>
        ) : (
          <section className="tonight-card checkin" aria-label="How was today?">
            <h2 className="tonight-ask">How was today?</h2>
            <p className="callout ink2">{mood ? 'Add a line if you like.' : 'Pick the face that fits.'}</p>
            <MoodFaces value={mood} onChange={setMood} size={52} label="How was today?" />
            {mood && (
              <div className="tonight-more">
                <textarea className="tonight-line" rows={1} placeholder="One line about today (optional)" aria-label="One line about today (optional)"
                  value={line} maxLength={2000} onChange={(e) => setLine(e.target.value)} />
                <button className="tonight-keep" onClick={keep}>Keep today as {moodTitle}</button>
                <p className="tonight-foot ink2">It's saved as a page on today, like any other.</p>
              </div>
            )}
          </section>
        )}
        {open.length > 0 && (
          <section className="tonight-card" aria-label="Still open today">
            <div className="tonight-row"><h2 className="headline">Still open</h2>
              <button className="text-btn" onClick={() => moveToTomorrow(open.map((t) => t.id))}>{open.length > 1 ? 'Move all to tomorrow' : 'Move to tomorrow'}</button></div>
            {/* Each row's menu has Tomorrow too. */}
            {open.map((t) => <TaskRow key={t.id} task={t} menu onToggle={() => store.setTaskDone(t.id, true)} />)}
          </section>
        )}
        <section className="tonight-card" aria-label={`${monthName(month)} so far`}>
          <div className="tonight-row"><h2 className="headline">{monthName(month)}</h2><span className="callout ink2">{written} of {days.length} days written</span></div>
          <div className="tonight-days">
            {weekdayNames(firstWeekday).map((w) => <span key={w} className="caption ink3" aria-hidden="true">{w.slice(0, 1)}</span>)}
            {days.map((d, i) => {
              const felt = moodOf([...(index.get(d)?.entries ?? [])].reverse().find((e) => moodOf(e.data.mood))?.data.mood);
              const photo = markerFor(store, index.get(d)).thumbnailPhotoId;
              const has = !!index.get(d)?.entries.length;
              return (
                <button key={d} className={`tonight-day${has ? ' written' : ''}${d === today ? ' today' : ''}`} style={i === 0 ? { gridColumnStart: leading + 1 } : undefined}
                  aria-label={`${formatLong(d)}${has ? ', written' : ''}${felt ? `, ${felt.title}` : ''}`} onClick={() => showDay(d)}>
                  <i>{felt ? <MoodGlyph mood={felt.value} size={34} /> : photo && <PhotoImg id={photo} rendition="thumb" />}</i><span>{Number(d.slice(8))}</span>
                </button>
              );
            })}
          </div>
        </section>
      </div>
    </div>
  );
}
