import { expect, type Page, test } from '@playwright/test';
import { addTask, go, openDiary, projectContext, sheetsClosed } from './helpers.ts';

// A long link or word wraps (or ends in "…") instead of running off its card (December 2026).
const word = 'Donaudampfschifffahrtselektrizitätenhauptbetriebswerkbauunterbeamtengesellschaft';
const link = `https://example.com/${'a-very-long-path/'.repeat(8)}`;

/** Shown text that passes the edge of the screen or of a box around it. */
const spills = (page: Page) => page.evaluate((needles) => {
  const found: string[] = [];
  const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let node = walker.nextNode(); node; node = walker.nextNode()) {
    const box = node.parentElement!;
    if (!needles.some((n) => node!.textContent!.includes(n)) || !box.checkVisibility() || box.closest('.sr-only')) continue;
    const range = document.createRange();
    range.selectNodeContents(node);
    const right = range.getBoundingClientRect().right;
    let edge = innerWidth, ellipsis = false;
    for (let el: HTMLElement | null = box; el; el = el.parentElement) {
      if (getComputedStyle(el).textOverflow === 'ellipsis') ellipsis = true;
      if (!['inline', 'contents'].includes(getComputedStyle(el).display)) edge = Math.min(edge, el.getBoundingClientRect().right);
    }
    if (!ellipsis && right > edge + 1) found.push(`${box.tagName}.${box.className} in .${box.parentElement!.className}: ${Math.round(right - edge)}px`);
  }
  return found;
}, [word.slice(0, 20), 'example.com']);

test('long words and links stay inside their cards', async ({ browser }, info) => {
  const page = await (await projectContext(browser, info)).newPage();
  await openDiary(page);
  await page.locator('.cell.today').first().click();
  await page.keyboard.press('n');
  const sheet = page.locator('.sheet');
  await sheet.getByLabel('Title').fill(word);
  await sheet.getByRole('textbox', { name: /What (happened|do you remember|'s planned)/ }).click();
  await page.keyboard.insertText(`${word} ${link}`);
  expect.soft(await spills(page), 'composer').toEqual([]);
  await sheet.getByRole('button', { name: 'Save' }).click();
  await sheetsClosed(page);
  await addTask(page, word);
  expect.soft(await spills(page), 'day').toEqual([]);
  await go(page, '/app/todo');
  await expect(page.getByText(word).first()).toBeVisible();
  expect.soft(await spills(page), 'to-do').toEqual([]);
  await go(page, '/app/journal');
  await page.getByRole('button', { name: new RegExp(word) }).first().click();
  await page.waitForTimeout(600);
  expect.soft(await spills(page), 'journal and page').toEqual([]);
  if (info.project.name === 'phone') {
    const sheetBox = await page.locator('.sheet').boundingBox();
    expect.soft(sheetBox?.width, 'the page fills a phone from edge to edge').toBe(await page.evaluate(() => innerWidth));
  }
  await page.screenshot({ path: `test-results/screens/${info.project.name}-longwords.png` });
  await page.keyboard.press('Escape');
  await page.keyboard.press('/');
  await page.getByRole('searchbox', { name: 'Search' }).fill('Donaudampf');
  await expect(page.getByRole('dialog', { name: 'Search' }).getByText(new RegExp(word.slice(0, 20))).first()).toBeVisible();
  await page.waitForTimeout(600); // the panel slides in
  await page.screenshot({ path: `test-results/screens/${info.project.name}-longwords-search.png` });
  expect.soft(await spills(page), 'search').toEqual([]);
  await page.context().close();
});
