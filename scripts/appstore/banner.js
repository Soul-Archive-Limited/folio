// The App Store product page header (21:9) and the search results picture (3:2), in the look of
// scene2.js. Apple crops both on some devices, so the words and the phone stay inside its safe
// areas: 1646×661 at (1097, 493) and 2168×1030 at (836, 765).
import * as L from './lib.js'; import * as M from './lib2.js'; const { THREE } = L;
import { words, search, lang, raw } from './words.js';
export const P = 3840, H = search ? 2560 : 1646;
export const head = search
  ? { t: 'Your days,<br><i>kept</i>', css: 'left:850px;top:930px;font-size:330px' }
  : { t: 'Your days,<br><i>kept</i>', css: 'left:0;right:0;top:482px;text-align:center;font-size:352px' };
if (lang) head.t = words[lang].banner;
// October 2026, with the same photo on each day as the app's own calendar screen.
const days = { 1: 17, 2: 25, 4: 23, 6: 21, 7: 22, 9: 19, 10: 20, 11: 18, 13: 16, 14: 15, 16: 14, 17: 13, 18: 10, 19: 11, 21: 8, 24: 6, 25: 12, 26: 5, 27: 9, 28: 4, 29: 2, 30: 3, 31: 1 };
export async function build() {
  const F = {}, s = new THREE.Scene(); s.userData = { sun: '#ffe3b4', power: 2.7 };
  await Promise.all(Object.values(days).map(async (i) => { F[i] = await L.tex(`/photos/${String(i).padStart(2, '0')}.jpg`); }));
  const put = (o, x, y, z = 0, rz = 0) => { o.position.set(x, -y, z); o.rotation.z = rz; s.add(o); return o; };
  s.add(M.wall(P, H, [[0, '#215240'], [.5, '#2a5f49'], [1, '#215240']]));
  put(M.windows(-3000, P + 3000, -5200, 2600, [[-300, 700, 620, 1500, 300], [420, 700, 620, 1500, 300], [1750, 700, 620, 1500, 300], [2470, 700, 620, 1500, 300]]), 0, 0, 520);
  put(M.branch(2100, 15, 620), -500, search ? 300 : -260, 300, -.5); put(M.branch(1900, 14, 600), 2300, -420, 300, -.42);
  // The calendar, grown large: weekday columns `from`…`to` (0 is Monday). Days without a photo are
  // quiet squares, as in the app.
  const month = (x, y, from, to, size, rot) => { const g = new THREE.Group(), step = size * 1.09;
    for (let r = 0; r < 5; r++) for (let c = from; c <= to; c++) { const d = r * 7 + c - 2, n = d < 1 ? d + 30 : d > 31 ? d - 31 : d, t = days[d] ? M.day(F[days[d]], n, size) : M.quietDay(n, size); t.position.set((c - (from + to) / 2) * step, (2 - r) * step, 60); g.add(t); }
    put(g, x, y, 0, rot); };
  if (search) {
    month(-20, 1280, 1, 2, 560, -.07);
    month(3560, 1280, 4, 6, 560, -.07);
    put(M.phone(await L.tex(`${raw}/p-cal.jpg`), { w: 1080 }), 2500, 1800, 330, -.07);
  } else {
    month(420, 800, 0, 2, 420, -.07);
    month(3420, 846, 4, 6, 420, -.07);
  }
  return s;
}
