// Renders the App Store pictures (docs/appstore/) from scene.js with three.js in a Chromium browser.
// Usage: node scripts/appstore/render.mjs [iphone|ipad] [samples=160]
// Needs web/node_modules and e2e/node_modules, Manrope in /Library/Fonts, and BROWSER_PATH (Brave
// by default). Raw app screens: scripts/appstore-shots.sh. Lettering outlines (glyphs.json):
//   swift scripts/appstore/glyphs.swift <Fraunces 9pt SuperSoft BlackItalic.ttf> diary photos … > glyphs.json
import { createServer } from 'node:http';
import { mkdir, readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import path from 'node:path';

const here = import.meta.dirname, root = path.resolve(here, '../..'), out = path.join(root, 'docs/appstore');
const { chromium } = createRequire(path.join(root, 'e2e/package.json'))('@playwright/test');
const [kind = 'iphone', samples = '160'] = process.argv.slice(2);
const pad = kind === 'ipad', width = pad ? 2064 : 1320, height = pad ? 2752 : 2868, count = pad ? 7 : 8;

const mounts = { '/three/': path.join(root, 'web/node_modules/three'), '/raw/': path.join(out, 'raw'), '/photos/': path.join(out, 'photos'),
  '/fonts/': '/Library/Fonts', '/brand/': path.join(root, 'docs/brand'), '/': here };
const types = { '.js': 'text/javascript', '.html': 'text/html', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg', '.ttf': 'font/ttf' };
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
await page.goto(`http://127.0.0.1:${server.address().port}/index.html${pad ? '?pad' : ''}`);
await page.waitForFunction('window.ready');
await mkdir(out, { recursive: true });
for (let i = 0; i < count; i++) {
  await page.evaluate(([index, n]) => window.panel(index, n), [i, Number(samples)]);
  await page.screenshot({ path: path.join(out, `${kind}-${i + 1}.jpg`), type: 'jpeg', quality: 94 });
  console.log(`docs/appstore/${kind}-${i + 1}.jpg`);
}
await browser.close();
server.close();
