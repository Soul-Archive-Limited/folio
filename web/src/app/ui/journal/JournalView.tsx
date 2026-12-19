import { useMemo, useState } from 'react';
import { sameId } from '../../lib/bytes.ts';
import { addMonths, formatMonthYear, formatShort, monthKey, monthOf, todayKey } from '../../lib/days.ts';
import { designOf } from '../../lib/design.ts';
import { byTimeInDay } from '../../lib/markers.ts';
import { pageTitle, plainText } from '../../lib/markdown.ts';
import { CategoryChips, Empty, PhotoImg } from '../common.tsx';
import { useDiary } from '../context.tsx';
import { EntryCard } from '../EntryCard.tsx';
import { Icon } from '../Icons.tsx';
import { YearPixels } from './YearPixels.tsx';
import { PlacesList } from './PlacesList.tsx';

/** Journal (SPEC §6.6): Timeline with sticky months and cover cards, or every photo. Atlas adds Months, first (§6.23). */
export default function JournalView() {
  const { store, openComposer, openEntry, navigate, showDay } = useDiary();
  const atlas = designOf(store.settings?.look) === 'atlas';
  const [chosen, setMode] = useState<'months' | 'timeline' | 'photos' | 'year' | 'places'>(atlas ? 'months' : 'timeline');
  const mode = chosen === 'months' && !atlas ? 'timeline' : chosen;
  const [category, setCategory] = useState<string | null>(null);
  const entries = useMemo(() => store.entries()
    .filter((e) => !category || sameId(e.data.categoryID, category))
    .sort((a, b) => b.data.dayKey.localeCompare(a.data.dayKey) || byTimeInDay(b, a)), [store.revision, category]);
  const months = useMemo(() => {
    const groups: { key: string; items: typeof entries }[] = [];
    for (const e of entries) {
      const key = e.data.dayKey.slice(0, 7);
      if (groups[groups.length - 1]?.key !== key) groups.push({ key, items: [] });
      groups[groups.length - 1]!.items.push(e);
    }
    return groups;
  }, [entries]);
  const photos = useMemo(() => entries.flatMap((e) => store.photosOf(e.id).map((p) => ({ photo: p, entry: e }))), [entries]);
  const trashCount = store.trashed().entries.length;
  // Months fold (SPEC §6.6): this month and last open by default; a choice is remembered.
  const [folds, setFolds] = useState<Record<string, boolean>>(() => { try { return JSON.parse(localStorage.getItem('folio.journalFolds') ?? '{}'); } catch { return {}; } });
  const thisMonth = monthKey(monthOf(todayKey()));
  const lastMonth = monthKey(addMonths(monthOf(todayKey()), -1));
  const isOpen = (key: string) => folds[key] ?? (key === thisMonth || key === lastMonth || months.length <= 2);
  const fold = (key: string) => setFolds((now) => {
    const next = { ...now, [key]: !isOpen(key) };
    try { localStorage.setItem('folio.journalFolds', JSON.stringify(next)); } catch { /* private mode */ }
    return next;
  });

  return (
    <div className="scroll">
      <div className="page">
        <div className="page-title">
          <h1 className="title1">Journal</h1>
          <div className="segmented icons glass" role="group" aria-label="View">
            {atlas && <button aria-pressed={mode === 'months'} onClick={() => setMode('months')} title="Months"><Icon name="calendar" /><span className="sr-only">Months</span></button>}
            <button aria-pressed={mode === 'timeline'} onClick={() => setMode('timeline')} title="Timeline"><Icon name="timeline" /><span className="sr-only">Timeline</span></button>
            <button aria-pressed={mode === 'photos'} onClick={() => setMode('photos')} title="Photos"><Icon name="grid" /><span className="sr-only">Photos</span></button>
            <button aria-pressed={mode === 'year'} onClick={() => setMode('year')} title="Year in Pixels"><Icon name="pixels" /><span className="sr-only">Year in Pixels</span></button>
            <button aria-pressed={mode === 'places'} onClick={() => setMode('places')} title="Places"><Icon name="map" /><span className="sr-only">Places</span></button>
          </div>
        </div>
        <div style={{ display: 'flex', gap: 10, alignItems: 'center', marginBottom: 8, flexWrap: 'wrap' }}>
          <CategoryChips selected={category} onSelect={setCategory} />
          <button className="btn small" onClick={() => openComposer({ dayKey: undefined })} style={{ marginLeft: 'auto' }}><Icon name="calendar" small />Write for a past day</button>
        </div>
        {mode === 'year' ? (
          <YearPixels />
        ) : entries.length === 0 ? (
          <Empty icon="journal" text={category ? 'No pages in this category yet.' : 'Your journal is empty. Tap + to write your first page.'} />
        ) : mode === 'months' ? (
          // Every month written in, as its latest photo; tap → that month on the calendar.
          <div className="months-grid">
            {months.map((m) => {
              const cover = m.items.map((e) => store.photosOf(e.id)[0]).find(Boolean);
              return (
                <button key={m.key} className="month-cover" onClick={() => showDay(`${m.key}-01`)}>
                  {cover && <PhotoImg id={cover.id} rendition="display" />}
                  <span className="over"><b className="title2">{formatMonthYear(`${m.key}-01`)}</b><span className="callout">{m.items.length} {m.items.length === 1 ? 'page' : 'pages'}</span></span>
                </button>
              );
            })}
          </div>
        ) : mode === 'places' ? (
          <PlacesList entries={entries} />
        ) : mode === 'timeline' ? (
          months.map((m) => (
            <section key={m.key} aria-label={formatMonthYear(`${m.key}-01`)}>
              <h2 className="month-head">
                <button className="caption" aria-expanded={isOpen(m.key)} onClick={() => fold(m.key)}>
                  <span>{formatMonthYear(`${m.key}-01`)}</span><span className="count">{m.items.length}</span><i className="rule" aria-hidden="true" />
                  <Icon name={isOpen(m.key) ? 'chevronDown' : 'chevronRight'} small />
                </button>
              </h2>
              {isOpen(m.key) && m.items.map((e) => {
                const cover = store.photosOf(e.id)[0];
                if (!cover) return <EntryCard key={e.id} entry={e} showDate />;
                return (
                  <button key={e.id} className="cover" onClick={() => openEntry(e.id)}>
                    <PhotoImg id={cover.id} rendition="display" />
                    <span className="over">
                      <span className="caption" style={{ opacity: 0.85 }}>{formatShort(e.data.dayKey)}</span>
                      <span className="title2" style={{ display: 'block' }}>{pageTitle(e.data.title, e.data.bodyMarkdown)}</span>
                    </span>
                  </button>
                );
              })}
            </section>
          ))
        ) : photos.length === 0 ? (
          <Empty icon="photo" text="No photos yet." />
        ) : (
          <div className="masonry">
            {photos.map(({ photo, entry }) => (
              <button key={photo.id} onClick={() => openEntry(entry.id)} aria-label={`Photo from ${formatShort(entry.data.dayKey)}`}
                style={{ aspectRatio: `${photo.data.pixelWidth || 4} / ${photo.data.pixelHeight || 3}` }}>
                <PhotoImg id={photo.id} rendition="display" />
              </button>
            ))}
          </div>
        )}
        {trashCount > 0 && <p style={{ textAlign: 'center', marginTop: 24 }}><button className="link" onClick={() => navigate('/app/profile/deleted')}>Recently Deleted · {trashCount}</button></p>}
      </div>
    </div>
  );
}
