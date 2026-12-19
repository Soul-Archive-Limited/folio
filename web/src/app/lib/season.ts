/**
 * The season for Classic's seasonal layer, as `Season.swift`: from the month and the browser's
 * region (never location). Approximate by design: one season per country.
 */
export type Season = 'spring' | 'summer' | 'monsoon' | 'autumn' | 'winter';

const southern = new Set(['AU', 'NZ', 'AR', 'CL', 'UY', 'PY', 'ZA', 'LS', 'SZ', 'NA', 'BW', 'BR', 'FK']);
const indian = new Set(['IN', 'PK', 'BD', 'NP', 'BT']);
const wetSummer = new Set(['TH', 'MM', 'KH', 'LA', 'VN', 'PH', 'NG', 'GH', 'CI', 'SN', 'ML', 'BF', 'MX', 'GT',
  'BZ', 'HN', 'SV', 'NI', 'CR', 'PA', 'CU', 'JM', 'HT', 'DO', 'PR', 'TT', 'BS']);
const wetWinter = new Set(['SG', 'MY', 'ID', 'BN', 'LK', 'MV', 'TL']);

/** month: 1–12. */
export function seasonFor(month: number, region?: string): Season {
  const r = region?.toUpperCase();
  if (r && indian.has(r)) return month >= 3 && month <= 5 ? 'summer' : month >= 6 && month <= 9 ? 'monsoon' : month >= 10 && month <= 11 ? 'autumn' : 'winter';
  if (r && wetSummer.has(r)) return month >= 5 && month <= 10 ? 'monsoon' : 'summer';
  if (r && wetWinter.has(r)) return month >= 11 || month <= 3 ? 'monsoon' : 'summer';
  const m = r && southern.has(r) ? ((month + 5) % 12) + 1 : month;
  return m >= 3 && m <= 5 ? 'spring' : m >= 6 && m <= 8 ? 'summer' : m >= 9 && m <= 11 ? 'autumn' : 'winter';
}

/** Profile → Appearance → Season effect: auto (default), a chosen season, or off. */
export function seasonOf(setting: string | undefined, now = new Date(), region = new Intl.Locale(navigator.language).maximize().region): Season | undefined {
  if (setting === 'off') return undefined;
  if (setting === 'spring' || setting === 'summer' || setting === 'monsoon' || setting === 'autumn' || setting === 'winter') return setting;
  return seasonFor(now.getMonth() + 1, region);
}
