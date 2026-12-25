import AxeBuilder from '@axe-core/playwright';
import { expect, type Page, test } from '@playwright/test';
import { go, openDiary, projectContext, sheetsClosed, synced, watchConsole } from './helpers.ts';

/**
 * Daylight, Atlas and Tonight on the web (DECISIONS 344): Profile → Design switches the design
 * for the account; each design's calendar, day, add field and Tonight work; no console noise and
 * axe with no serious issues. Puts Classic back at the end, so the other specs see the diary as before.
 */
test.describe.serial('Designs', () => {
  let page: Page;
  let problems: string[];
  test.beforeAll(async ({ browser }, info) => {
    page = await (await projectContext(browser, info, { bypassCSP: true })).newPage();
    problems = watchConsole(page);
    await openDiary(page);
  });
  test.afterAll(async () => {
    await choose(page, 'Classic');
    await synced(page);
    await page.context().close();
  });

  async function choose(p: Page, name: 'Classic' | 'Daylight' | 'Atlas') {
    await go(p, '/app/profile/design');
    await p.getByRole('radio', { name }).click();
    await expect(p.locator('html')).toHaveAttribute('data-design', name.toLowerCase());
  }

  async function noSeriousAxe() {
    const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
    const serious = results.violations.filter((v) => v.impact === 'serious' || v.impact === 'critical');
    expect(serious.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).slice(0, 3).join(' | ')}`)).toEqual([]);
  }

  test('Daylight: round days, the day with its own add field, Tonight', async ({}, info) => {
    await choose(page, 'Daylight');
    await go(page, '/app');
    await expect(page.locator('.cell.dl').first()).toBeVisible();
    await page.locator('.cell.dl.today').click();
    const sheet = page.locator('.dl-sheet');
    await expect(sheet.getByRole('heading', { name: 'To-do' })).toBeVisible();
    const todo = `Water the plants (${info.project.name})`;
    await sheet.getByLabel('Add a to-do for this day').fill(todo);
    await sheet.getByLabel('Add a to-do for this day').press('Enter');
    await expect(sheet.getByText(todo)).toBeVisible();
    for (const scheme of ['light', 'dark'] as const) {
      await page.emulateMedia({ colorScheme: scheme });
      await page.waitForTimeout(400);
      await page.screenshot({ path: `test-results/designs/${info.project.name}-${scheme}-daylight.png` });
      await noSeriousAxe();
    }

    await go(page, '/app/tonight');
    await expect(page.getByRole('heading', { name: 'Tonight' })).toBeVisible();
    await page.screenshot({ path: `test-results/designs/${info.project.name}-tonight-ask.png`, fullPage: true });
    await noSeriousAxe();
    await page.getByRole('radio', { name: 'Good' }).click();
    await page.waitForTimeout(400);
    await page.screenshot({ path: `test-results/designs/${info.project.name}-tonight-chosen.png` });
    await page.getByLabel('One line about today (optional)').fill('A quiet evening.');
    await page.getByRole('button', { name: 'Keep today as Good' }).click();
    await expect(page.getByText('Today is kept').first()).toBeVisible();
    await expect(page.getByText('A good day').first()).toBeVisible();
    await page.screenshot({ path: `test-results/designs/${info.project.name}-tonight.png` });
    await noSeriousAxe();
  });

  test('To-do off hides the page and every task, and on brings them back', async ({}, info) => {
    const todo = `Water the plants (${info.project.name})`;
    const setting = page.getByLabel('Show To-do');
    await go(page, '/app/profile/todo');
    await setting.uncheck();
    await page.screenshot({ path: `test-results/designs/${info.project.name}-todo-off.png` });
    await noSeriousAxe();
    await go(page, '/app');
    await expect(page.locator('.dl-sheet')).toBeVisible();
    await expect(page.locator('.dl-sheet').getByRole('heading', { name: 'To-do' })).toHaveCount(0);
    await expect(page.getByText(todo)).toHaveCount(0);
    await expect(page.getByRole('button', { name: 'To-do' })).toHaveCount(0);
    await go(page, '/app/profile/todo');
    await setting.check();
    await go(page, '/app/todo');
    await expect(page.getByText(todo).first()).toBeVisible();
  });

  test('Atlas: dark, the month as a cover, a day full screen with one more line', async ({}, info) => {
    await choose(page, 'Atlas');
    await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
    await go(page, '/app');
    await expect(page.locator('.atlas-hero')).toBeVisible();
    await page.screenshot({ path: `test-results/designs/${info.project.name}-atlas.png` });
    await noSeriousAxe();

    await page.locator('.cell.at.today').click();
    const day = page.getByRole('dialog');
    await expect(day.getByRole('button', { name: /Add a page/ })).toBeVisible();
    const line = `The light on the water (${info.project.name}).`;
    await day.getByLabel('One more line about this day').fill(line);
    await day.getByRole('button', { name: 'Save' }).click();
    await expect(page.getByText(/^Saved to /)).toBeVisible();
    await expect(day.getByText(line)).toBeVisible();
    await page.screenshot({ path: `test-results/designs/${info.project.name}-atlas-day.png` });
    await noSeriousAxe();
    await page.keyboard.press('Escape');
    await expect(day).toHaveCount(0);

    await go(page, '/app/journal');
    await expect(page.getByRole('button', { name: 'Months' })).toHaveAttribute('aria-pressed', 'true');
    await go(page, '/app/tonight');
    await expect(page.getByRole('heading', { name: /^Day \d+$/ })).toBeVisible();
    await sheetsClosed(page);
    expect(problems, 'console errors or warnings').toEqual([]);
  });
});
