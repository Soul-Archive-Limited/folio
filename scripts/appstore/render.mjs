// Renders the App Store pictures and banners (docs/appstore/v1, v2) with three.js in a Chromium browser.
// Usage: node scripts/appstore/render.mjs [iphone|ipad|header|search] [v2|v1] [samples=160] [de|es|it|pt-BR|ja]
// With a language (v2 only), its words come from words.js and the pictures go to docs/appstore/v2-<language>.
// header is the product page banner (21:9) and search the search results picture (3:2): banner.js.
// v1 is scene.js (playful), v2 is scene2.js (calm, serif).
// Needs web/node_modules and e2e/node_modules, Manrope in /Library/Fonts, and BROWSER_PATH (Brave
// by default). Raw app screens: scripts/appstore-shots.sh. Lettering outlines (glyphs.json):
//   swift scripts/appstore/glyphs.swift <Fraunces 9pt SuperSoft BlackItalic.ttf> diary photos … > glyphs.json
import { createServer } from 'node:http';
import { mkdir, readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import path from 'node:path';

const here = import.meta.dirname, root = path.resolve(here, '../..'), docs = path.join(root, 'docs/appstore');
const { chromium } = createRequire(path.join(root, 'e2e/package.json'))('@playwright/test');
const [kind = 'iphone', version = 'v2', samples = '160', lang] = process.argv.slice(2);
const pad = kind === 'ipad', banner = { header: [3840, 1646], search: [3840, 2560] }[kind];
const [width, height] = banner ?? (pad ? [2064, 2752] : [1320, 2868]), count = banner ? 1 : pad && version === 'v1' ? 7 : 8;
const out = path.join(docs, lang ? `${version}-${lang}` : version);

const mounts = { '/three/': path.join(root, 'web/node_modules/three'), '/raw/': path.join(docs, 'raw'), '/raw-v2/': path.join(docs, 'raw-v2'), '/photos/': path.join(docs, 'photos'), '/web-fonts/': path.join(root, 'web/public/fonts'),
  '/fonts/': '/Library/Fonts', '/brand/': path.join(root, 'docs/brand'), '/': here };
const types = { '.js': 'text/javascript', '.html': 'text/html', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg', '.ttf': 'font/ttf', '.woff2': 'font/woff2' };
const server = createServer(async (request, response) => {
  const url = decodeURIComponent(new URL(request.url, 'http://x').pathname), mount = Object.keys(mounts).find((m) => url.startsWith(m));
  try {
    const body = await readFile(path.join(mounts[mount], path.normalize(`/${url.slice(mount.length)}`)));
    response.setHeader('content-type', types[path.extname(url)] ?? 'application/octet-stream').end(body);
  } catch { response.writeHead(404).end(); }
});
await new Promise((ready) => server.listen(0, '127.0.0.1', ready));

const browser = await chromium.launch({
  executablePath: process.env.BROWSER_PATH ?? '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
  args: ['--use-angle=metal', '--enable-gpu', '--ignore-gpu-blocklist'],
});
const page = await browser.newPage({ viewport: { width, height } });
page.on('pageerror', (error) => { console.error(error.message); process.exitCode = 1; });
await page.goto(`http://127.0.0.1:${server.address().port}/${banner ? `banner.html?${kind}` : `${version === 'v1' ? 'index' : 'index2'}.html?${pad ? 'pad' : ''}`}${lang ? `&lang=${lang}` : ''}`);
await page.waitForFunction('window.ready');
await mkdir(out, { recursive: true });
for (let i = 0; i < count; i++) {
  await page.evaluate(([index, n]) => window.panel(index, n), [i, Number(samples)]);
  const name = banner ? `${kind}.png` : `${kind}-${i + 1}.jpg`; // Apple takes the header as PNG only
  await page.screenshot({ path: path.join(out, name), ...(banner ? { type: 'png' } : { type: 'jpeg', quality: 94 }) });
  console.log(path.relative(root, path.join(out, name)));
}
await browser.close();
server.close();
