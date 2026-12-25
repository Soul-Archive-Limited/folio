import { useMemo, useRef, useState } from 'react';
import { addMonths, formatLong, localeFirstWeekday, type Month, monthGrid, monthKey, monthName, monthOf, todayKey, weekdayNames } from '../../lib/days.ts';
import { indexByDay, monthCover } from '../../lib/markers.ts';
import { ProfileButton } from '../Avatar.tsx';
import { DayCell } from '../calendar/DayCell.tsx';
import { OnThisDay } from '../calendar/DayPanel.tsx';
import { JumpPopover } from '../calendar/JumpPopover.tsx';
import { PhotoImg } from '../common.tsx';
import { useDiary } from '../context.tsx';
import { Icon } from '../Icons.tsx';
import { AtlasDay } from './AtlasDay.tsx';

const plural = (n: number, one: string) => `${n} ${one}${n === 1 ? '' : 's'}`;

/**
 * Atlas's calendar (SPEC §6.23), as `AtlasCalendarScreen`: the month's latest photo as its cover
 * with its whole name, the days as a contact sheet, Today and On this day. A day opens full
 * screen (`AtlasDay`).
 */
export default function AtlasCalendar({ selected, onSelect }: { selected: string; onSelect: (day: string) => void }) {
  const { store } = useDiary();
  const [month, setMonth] = useState<Month>(monthOf(selected));
  const [open, setOpen] = useState<string | null>(null);
  const [jumpOpen, setJumpOpen] = useState(false);
  const swipe = useRef<{ x: number; y: number } | null>(null);
  const index = useMemo(() => indexByDay(store), [store.revision]);
  const firstWeekday = store.settings?.firstWeekday ?? localeFirstWeekday();
  const today = todayKey();
  const key = monthKey(month);
  const cover = monthCover(store, index, key);
  const written = [...index.entries()].filter(([day, slot]) => day.startsWith(key) && slot.entries.length);
  const pages = written.reduce((sum, [, slot]) => sum + slot.entries.length, 0);
  const todaySlot = index.get(today);
  const openToday = todaySlot?.tasks.filter((t) => !t.data.isCompleted).length ?? 0;
  const pagesToday = todaySlot?.entries.length ?? 0;
  const show = (day: string) => { onSelect(day); setOpen(day); };

  return (
    <div className="scroll atlas-home">
      <div className="atlas-page">
        <h1 className="sr-only">Calendar</h1>
        <section className="atlas-hero" aria-label={`${monthName(month)} ${month.year}`}
          onPointerDown={(e) => { if (e.pointerType !== 'mouse') swipe.current = { x: e.clientX, y: e.clientY }; }}
          onPointerUp={(e) => {
            const start = swipe.current;
            swipe.current = null;
            if (!start) return;
            const dx = e.clientX - start.x;
            if (Math.abs(dx) > 40 && Math.abs(dx) > Math.abs(e.clientY - start.y)) setMonth(addMonths(month, dx < 0 ? 1 : -1));
          }}>
          {cover ? <PhotoImg key={cover} id={cover} rendition="display" className="atlas-cover" /> : <div className="atlas-cover empty" />}
          <div className="atlas-controls">
            <div style={{ position: 'relative' }}>
              <button className="atlas-pill" aria-expanded={jumpOpen} onClick={() => setJumpOpen(!jumpOpen)}>{month.year}<span className="sr-only">, choose a month</span></button>
              {jumpOpen && <JumpPopover month={month} index={index} onPick={(m) => { setMonth(m); setJumpOpen(false); }}
                onToday={() => { setJumpOpen(false); setMonth(monthOf(today)); }} onClose={() => setJumpOpen(false)} />}
            </div>
            <button className="atlas-round" aria-label="Previous month" onClick={() => setMonth(addMonths(month, -1))}><Icon name="chevronLeft" /></button>
            <button className="atlas-round" aria-label="Next month" onClick={() => setMonth(addMonths(month, 1))}><Icon name="chevronRight" /></button>
            <ProfileButton />
          </div>
          <div className="atlas-title">
            <p className="atlas-month">{monthName(month)}</p>
            <p className="callout">{pages ? `${plural(pages, 'page')} · ${plural(written.length, 'day')} written` : 'Nothing kept yet. Tap a day to start.'}</p>
          </div>
        </section>
        <div className="atlas-weekdays caption" aria-hidden="true">{weekdayNames(firstWeekday).map((w) => <span key={w}>{w.slice(0, 1)}</span>)}</div>
        <div className="atlas-grid" role="grid" aria-label={`${monthName(month)} ${month.year}`}>
          {Array.from({ length: 6 }, (_, week) => (
            <div key={week} role="row" className="grid-row">
              {monthGrid(month, firstWeekday).slice(week * 7, week * 7 + 7).map((day) => (
                <DayCell key={day} day={day} month={month} today={today} selected={false} index={index.get(day)} filter={null} showTiles design="atlas"
                  onSelect={() => show(day)} onMenu={() => show(day)} />
              ))}
            </div>
          ))}
        </div>
        <button className="atlas-today glass" onClick={() => show(today)}>
          <span className="atlas-today-date" aria-hidden="true"><small>{new Date().toLocaleDateString(undefined, { weekday: 'short' }).toUpperCase()}</small>{Number(today.slice(8))}</span>
          <span className="grow"><b className="headline">Today</b><span className="callout ink2">
            {store.showsTodo && `${openToday ? `${plural(openToday, 'to-do')} left` : 'Nothing left to do'} · `}{pagesToday ? plural(pagesToday, 'page') : 'no page yet'}</span></span>
          <Icon name="chevronRight" small />
        </button>
        <OnThisDay day={today} />
      </div>
      {open && <AtlasDay day={open} label={formatLong(open)} onClose={() => setOpen(null)} />}
    </div>
  );
}
