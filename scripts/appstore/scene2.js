// App Store pictures, version 2: a sunlit wall that goes from deep green to warm paper, with leaf and
// window shadows, real phones and serif headlines. Same idea as scene.js: one strip, cut into pictures.
import * as L from './lib.js'; import * as M from './lib2.js'; const { THREE } = L;
import { words, pad, lang, raw } from './words.js';
export const P = pad ? 2064 : 1320, H = pad ? 2752 : 2868, N = 8, T = P * N;
const D = '#fbf5e6', K = '#1c2a22';
export const heads = [
 { t: 'The diary<br>you’ll <i>keep</i>', s: 'A private journal for every day.' }, { t: 'Your month,<br><i>in photos</i>', s: 'A calendar filled with your life.' }, { t: 'Only you<br>can <i>read it</i>', s: 'End-to-end encrypted. No ads.' },
 { t: 'How did<br>today <i>feel?</i>', s: 'One tap before bed.', y: pad ? 1700 : 1870 }, { t: 'This day,<br><i>a year ago</i>', s: 'Good days come back to you.', c: K }, { t: 'One tap<br><i>to write</i>', s: 'Words, photos, a place, a mood.', c: K }, { t: 'Every place,<br><i>remembered</i>', s: 'Your pages on a map.', y: pad ? 1700 : 1870, c: K }, { t: 'Make it<br><i>yours</i>', s: 'Three designs to choose from.', c: K } ];
if (lang) words[lang].heads.forEach(([t, s], i) => Object.assign(heads[i], { t, s }));
export async function build() {
  const S = {}, F = {};
  await Promise.all(['cal','calatlas','entryday','tonight','places','composer','memory','journalday','lock'].map(async (n) => S[n] = await L.tex(`${raw}/${pad ? 't' : 'p'}-${n}.jpg`)));
  await Promise.all([...Array(25)].map(async (_, i) => { F[i + 1] = await L.tex(`/photos/${String(i + 1).padStart(2, '0')}.jpg`); }));
  const s = new THREE.Scene(); s.userData = { sun: '#ffe3b4', power: 2.7 }; const put = (o, x, y, z = 0, rx = 0, ry = 0, rz = 0) => { o.position.set(x, -y, z); o.rotation.set(rx, ry, rz); s.add(o); return o; };
  s.add(M.wall(T, H, [[0,'#1f4d39'],[.36,'#215240'],[.46,'#3a6c52'],[.54,'#a9b699'],[.62,'#dcd5c2'],[1,'#e3dac6']]));
  // window light, then leaves in front of it
  const panes = []; for (let x = -400; x < T + 600; x += 2350) for (const [dx, w] of [[0, 560], [640, 560]]) for (const [y, h] of [[500, 900], [-480, 900], [-1460, 1100]]) panes.push([x + dx, y, w, h, 260]);
  put(M.windows(-3000, T + 3000, -5200, 2600, panes), 0, 0, 520);
  for (let x = -500, i = 0; x < T + 900; x += 1500, i++) put(M.branch(M.rnd(1700, 2100), 15, 620), x, i % 2 ? -420 : 520, 300, 0, 0, -M.rnd(.35, .8));
  const mosaic = (x, y, rows, cols, w, gap, rot) => { const g = new THREE.Group(); let i = 0; for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) { const [f, n] = days[i++ % days.length], t = M.day(F[f], n, w); t.position.set((c - (cols - 1) / 2) * (w + gap), ((rows - 1) / 2 - r) * (w + gap), 60); g.add(t); } put(g, x, y, 0, 0, 0, rot); };
  const days = [[19,9],[20,10],[13,17],[6,24],[17,1],[25,2],[21,6],[23,4],[12,25],[10,18],[1,31],[3,30],[8,21],[14,16],[15,14],[18,11],[5,26],[22,7]];
  if (pad) { padStage(S, F, put, mosaic); return s; }
  // 1 + 2: the calendar's days, grown large
  put(M.phone(S.cal, { w: 1010 }), 700, 2060, 330, 0, 0, -.1); mosaic(2120, 2260, 5, 4, 470, 40, -.1);
  // 3: the whole phone, locked
  put(M.phone(S.lock, { w: 870 }), 3440, 1890, 330, 0, 0, .06);
  // 4
  put(M.phone(S.tonight, { w: 1010, island: false }), 4640, 215, 60, 0, 0, .05); put(M.card(S.tonight, [61, 540, 1084, 593], 1160, 86), 4620, 1330, 330, 0, 0, -.02);
  // 5
  put(M.phone(S.memory, { w: 1000 }), 6080, 2090, 330, 0, 0, -.08);
  put(L.print(F[24], 560, 1.22), 5480, 1330, 120, 0, 0, .1);
  // 6
  put(M.phone(S.composer, { w: 980 }), 7300, 2060, 330, 0, 0, .06); put(M.card(S.composer, [37, 2338, 1132, 158], 1150, 78), 7330, 2560, 520, 0, 0, .06);
  // 7
  put(M.phone(S.places, { w: 1080, island: false }), 8600, 640, 330, 0, 0, .07);
  // 8
  put(M.phone(S.calatlas, { w: 760 }), 9600, 1830, 120, 0, 0, .1); put(M.phone(S.journalday, { w: 760 }), 10200, 1830, 120, 0, 0, -.1); put(M.phone(S.entryday, { w: 800, island: false }), 9900, 2070, 420);
  return s;
}

/** The unlock button's box on the iPad lock screen: its width follows the language. */
function unlockButton(image) {
  const c = document.createElement('canvas'); c.width = image.width; c.height = 1; const k = c.getContext('2d'); k.drawImage(image, 0, 2548, image.width, 1, 0, 0, image.width, 1);
  const d = k.getImageData(0, 0, image.width, 1).data, green = [...Array(image.width).keys()].filter((x) => d[x * 4 + 1] - d[x * 4] > 50), left = green[0];
  return [left, 2491, green.at(-1) - left + 1, 115];
}
function padStage(S, F, put, mosaic) {
  const ipad = (m, w) => M.phone(m, { w, ipad: true });
  mosaic(3096, 2330, 4, 4, 590, 50, -.07); put(ipad(S.entryday, 1640), 1010, 2080, 330, 0, 0, -.07);
  const button = unlockButton(S.lock.image);
  put(ipad(S.lock, 1660), P * 2.5 + 110, 2130, 330, 0, 0, .04); put(M.card(S.lock, button, button[2] * 2.033, 116), P * 2.5 + 60, 2330, 560, 0, 0, .04);
  put(ipad(S.tonight, 1620), P * 3.5, 260, 60, 0, 0, .035); put(M.card(S.tonight, [313, 424, 1436, 402], 1740, 92), P * 3.5, 1250, 330, 0, 0, -.015);
  put(L.print(F[24], 760, 1.2), 8380, 1500, 120, 0, 0, .09); put(ipad(S.memory, 1580), P * 4.5 + 130, 2040, 330, 0, 0, -.05);
  put(ipad(S.composer, 1600), P * 5.5 + 40, 2020, 300, 0, 0, .04); put(M.card(S.composer, [456, 716, 1154, 1290], 1260, 80), P * 5.5 + 30, 1900, 520, 0, 0, .04);
  put(ipad(S.places, 1700), P * 6.5 + 60, 430, 330, 0, 0, .04);
  put(ipad(S.calatlas, 1200), P * 7.5 - 480, 1780, 120, 0, 0, .07); put(ipad(S.journalday, 1200), P * 7.5 + 480, 1780, 120, 0, 0, -.07); put(ipad(S.entryday, 1240), P * 7.5, 2080, 420);
}
