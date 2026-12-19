import type { LookData } from './payloads.ts';

/**
 * The three designs (Profile → Design), the same as the iPhone's `AppDesign`: one diary, three
 * ways to see it. The choice follows the account, so the web opens in the design you picked on
 * your iPhone and the other way round (DECISIONS 343–344).
 */
export type Design = 'classic' | 'daylight' | 'atlas';

export const designOf = (look: LookData | undefined): Design =>
  look?.design === 'daylight' || look?.design === 'atlas' ? look.design : 'classic';

export const DESIGNS: { id: Design; name: string; tagline: string; forWho: string; points: string[] }[] = [
  {
    id: 'classic', name: 'Classic', tagline: 'The Folio you know: a calm month with your pages and to-dos side by side.',
    forWho: 'For keeping a diary and a gratitude journal.',
    points: ['Photo days on the calendar', 'Pages and to-dos for the day beside the month', 'Profile as its own tab'],
  },
  {
    id: 'daylight', name: 'Daylight', tagline: 'Calendar first: round days under a soft sky, and the day laid out underneath.',
    forWho: 'For planning, work and busy weeks.',
    points: ['Round days with a dot for pages and to-dos', 'Journal and To-do for the day, with an add field', 'Tonight: close the day in a few seconds'],
  },
  {
    id: 'atlas', name: 'Atlas', tagline: 'Memories first: your month as photographs, always dark.',
    forWho: 'For memories, travel and photos.',
    points: ['The month’s photo as its cover', 'Days as a contact sheet', 'A day opens full screen', 'Months in Journal'],
  },
];

/** The kept-page title for a Tonight check-in, as `TonightCheckIn.title(for:)`. */
export const TONIGHT_TITLES: Record<number, string> = { 1: 'A rough day', 2: 'A low day', 3: 'An okay day', 4: 'A good day', 5: 'A great day' };
