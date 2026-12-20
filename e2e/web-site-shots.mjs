// Website screenshots of the web app (web/public/img/app/web-<screen>-<light|dark>.webp), 19 Dec 2026.
// Uses a browser profile already signed in to the local stack (signin-profile.mjs) with the
// sample diary uploaded from the Simulator (SyncLiveUITests.testA1SignInNewAccount after
// scripts/sim-sample-photos.sh), so the web shows the same real photos as the iPhone shots.
//   node e2e/web-site-shots.mjs <profile-dir> [http://localhost:8788]
// Needs cwebp. Leaves the account on Classic and Ink.
import { chromium } from '@playwright/test';
import { execFileSync } from 'node:child_process';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const [dir, web = 'http://localhost:8788'] = process.argv.slice(2);
const out = new URL('../web/public/img/app/', import.meta.url).pathname;
const tmp = mkdtempSync(join(tmpdir(), 'folio-web-shots-'));
const context = await chromium.launchPersistentContext(dir, {
  executablePath: '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
  viewport: { width: 1200, height: 750 }, deviceScaleFactor: 2, locale: 'en-GB', reducedMotion: 'reduce',
});
const page = context.pages()[0] ?? await context.newPage();
const go = (to) => page.evaluate((path) => { history.pushState({}, '', path); dispatchEvent(new PopStateEvent('popstate')); }, to);
const settle = () => page.waitForTimeout(1500);

async function shot(name) {
  await settle();
  const png = join(tmp, `${name}.png`);
  await page.screenshot({ path: png });
  execFileSync('cwebp', ['-quiet', '-q', '80', '-resize', '1200', '0', png, '-o', join(out, `${name}.webp`)]);
  console.log(name);
}

async function design(name) {
  await go('/app/profile/design');
  await page.getByRole('radio', { name }).click();
  await page.waitForFunction((d) => document.documentElement.dataset.design === d, name.toLowerCase());
}

await page.goto(`${web}/app`);
await page.locator('.main').waitFor({ timeout: 30_000 });
await page.waitForTimeout(4000); // photos download and decrypt

for (const scheme of ['light', 'dark']) {
  await page.emulateMedia({ colorScheme: scheme });
  // Theme colour as the iPhone shots: Sage in light mode, Teal in dark.
  await go('/app/profile/appearance');
  await page.getByLabel('Theme colour').selectOption(scheme === 'light' ? 'sage' : 'teal');
  await design('Classic');
  await go('/app');
  await shot(`web-calendar-${scheme}`);
  // A page with photos: "Train to Edinburgh", two days ago.
  await go('/app/journal');
  await page.getByText('Train to Edinburgh').first().click();
  await shot(`web-entry-${scheme}`);
  await page.keyboard.press('Escape');
  await design('Daylight');
  await go('/app');
  await shot(`web-daylight-${scheme}`);
  await go('/app/tonight');
  await shot(`web-tonight-${scheme}`);
  await design('Atlas');
  await go('/app');
  await shot(`web-atlas-${scheme}`);
}
await design('Classic');
await go('/app/profile/appearance');
await page.getByLabel('Theme colour').selectOption('ink');
await settle();
await context.close();
