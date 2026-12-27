// App Store screenshots with a headline: puts the plain shots from scripts/appstore-shots.sh in
// a drawn iPhone or iPad on a flat brand colour, at Apple's sizes (1206 × 2622 and
// 2752 × 2064, JPEG, no alpha).
// Usage: node scripts/appstore-frames.mjs <shots-folder> <out-folder> [iphone|ipad]
// Needs a Chromium browser (BROWSER_PATH, Brave by default) and e2e's npm install.
import { mkdir, readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const { chromium } = createRequire(path.join(root, 'e2e/package.json'))('@playwright/test');
const [shots, out] = process.argv.slice(2, 4).map((p) => path.resolve(p));
const kind = process.argv[4] ?? 'iphone';
const [width, height] = kind === 'ipad' ? [2752, 2064] : [1206, 2622];

const paper = { bg: '#F6F3EC', ink: '#17161C', soft: '#5C5A60' };
const sage = { bg: '#2F7A4A', ink: '#FFFDF9', soft: '#DDEBE1' };
const mist = { bg: '#DCE7DD', ink: '#17301F', soft: '#46604E' };
const teal = { bg: '#0B3B3D', ink: '#FFFDF9', soft: '#B5D3D2' };

// In App Store order: the first three show in search results.
const iphone = [
  { name: '01-calendar', look: mist, title: 'Your life,<br>on a calendar', line: 'Every day you write becomes part of the picture.', shots: ['01-calendar'] },
  { name: '02-entry', look: paper, title: 'Keep the days<br>worth keeping', line: 'Words, photos, a mood and the place.', shots: ['04-entry-place'] },
  { name: '03-private', look: teal, title: 'Only you<br>can read it', line: 'Encrypted on your iPhone. No ads, no tracking.', shots: ['03-atlas'] },
  { name: '04-tonight', look: sage, title: 'How was<br>today?', line: 'Tap a face, add a line. That’s your diary done.', shots: ['06-tonight'] },
  { name: '05-write', look: paper, title: 'One tap<br>to write', line: 'Type, dictate, or scan an old paper page.', shots: ['10-composer'] },
  { name: '06-designs', look: mist, title: 'One diary,<br>three designs', line: 'Classic, Daylight and Atlas. Switch any time.', shots: ['02-daylight', '01-calendar', '03-atlas'] },
  { name: '07-photos', look: teal, title: 'Look back<br>and smile', line: 'Every photo you kept, on one wall.', shots: ['11-photos'] },
  { name: '08-places', look: paper, title: 'See where<br>it happened', line: 'Your pages on a map, only when you add a place.', shots: ['07-places'] },
  { name: '09-todo', look: sage, title: 'To-dos, if you<br>want them', line: 'Turn the page off and Folio is just your diary.', shots: ['08-todo'] },
];
const ipad = [
  { name: '01-calendar', look: mist, title: 'Your life, on a calendar', line: 'The month on one side, your day on the other.', shots: ['01-calendar'] },
  { name: '02-entry', look: paper, title: 'Keep the days worth keeping', line: 'Words, photos, a mood and the place.', shots: ['04-entry'] },
  { name: '03-private', look: teal, title: 'Only you can read it', line: 'Encrypted on your iPad. No ads, no tracking.', shots: ['03-atlas'] },
  { name: '04-tonight', look: sage, title: 'How was today?', line: 'Tap a face, add a line. That’s your diary done.', shots: ['09-tonight'] },
  { name: '05-journal', look: paper, title: 'Read your days back', line: 'Every page in order, with search across all of them.', shots: ['05-journal'] },
  { name: '06-designs', look: mist, title: 'One diary, three designs', line: 'Classic, Daylight and Atlas. Switch any time.', shots: ['02-daylight'] },
  { name: '07-places', look: paper, title: 'See where it happened', line: 'Your pages on a map, only when you add a place.', shots: ['06-places'] },
  { name: '08-todo', look: sage, title: 'To-dos, if you want them', line: 'Turn the page off and Folio is just your diary.', shots: ['08-todo'] },
];
const slides = kind === 'ipad' ? ipad : iphone;

const data = async (file, type) => `data:${type};base64,${(await readFile(file)).toString('base64')}`;
const font = await data(path.join(root, 'web/public/fonts/instrument-serif-latin-400-normal.woff2'), 'font/woff2');

const css = `
@font-face { font-family: Instrument; src: url(${font}); }
* { margin: 0; box-sizing: border-box; }
body { width: ${width}px; height: ${height}px; overflow: hidden; position: relative; text-align: center; }
h1 { font: 400 204px/0.94 Instrument; letter-spacing: -0.02em; padding-top: 122px; }
p { font: 500 48px/1.3 -apple-system, system-ui; letter-spacing: -0.01em; margin-top: 38px; padding: 0 60px; }
.phone { position: absolute; left: 50%; width: 904px; top: 662px; transform: translateX(-50%); padding: 17px; border-radius: 16.4% / 7.7%;
  background: #101013; box-shadow: 0 0 0 3px #3b3b40, 0 40px 90px rgb(0 0 0 / .22); }
.phone img { display: block; width: 100%; border-radius: 14.5% / 6.7%; }
/* Some Simulator shots come without the Dynamic Island, so it's drawn on all of them. */
.phone::after { content: ''; position: absolute; top: 2.9%; left: 50%; width: 29.5%; height: 4.2%; transform: translateX(-50%); border-radius: 99px; background: #000; }
.three .phone { width: 640px; top: 1010px; padding: 12px; }
.three .phone:nth-of-type(1) { left: 25%; top: 760px; }
.three .phone:nth-of-type(3) { left: 75%; top: 760px; }
.three .phone:nth-of-type(2) { z-index: 1; top: 1130px; }
.ipad h1 { font-size: 216px; padding-top: 104px; }
.ipad p { font-size: 58px; margin-top: 30px; }
.ipad .phone { width: 1944px; top: 530px; padding: 30px; border-radius: 3.6% / 4.75%; }
.ipad .phone img { border-radius: 2% / 2.67%; }
.ipad .phone::after { content: none; }`;

await mkdir(out, { recursive: true });
const browser = await chromium.launch({ executablePath: process.env.BROWSER_PATH ?? '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser' });
const page = await browser.newPage({ viewport: { width, height } });
for (const { name, look, title, line, shots: files } of slides) {
  const phones = await Promise.all(files.map(async (f) => `<div class="phone"><img src="${await data(path.join(shots, `${kind}-${f}.jpg`), 'image/jpeg')}"></div>`));
  await page.setContent(`<style>${css}</style><body class="${kind} ${files.length > 1 ? 'three' : ''}" style="background:${look.bg};color:${look.ink}">
    <h1>${title}</h1><p style="color:${look.soft}">${line}</p>${phones.join('')}</body>`);
  await page.evaluate(() => Promise.all([document.fonts.ready, ...[...document.images].map((i) => i.decode())]));
  await page.screenshot({ path: path.join(out, `${kind}-${name}.jpg`), type: 'jpeg', quality: 92 });
}
await browser.close();
