import type { LookData } from './payloads';

/**
 * Theme colour on the web, the same as the iPhone's (ThemeColor / CustomThemePalette): a
 * ready-made theme is a data-accent value tokens.css knows; "Your colour" is worked out here
 * with the same contrast rules and written into a small stylesheet.
 */
type RGB = [number, number, number];

const lightPage: RGB = [0.969, 0.965, 0.984];
const darkPage: RGB = [0.07, 0.07, 0.11];
const white: RGB = [1, 1, 1];

function luminance(c: RGB): number {
  const ch = (v: number) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
  return 0.2126 * ch(c[0]) + 0.7152 * ch(c[1]) + 0.0722 * ch(c[2]);
}

function contrast(a: RGB, b: RGB): number {
  const [x, y] = [luminance(a), luminance(b)];
  return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}

function mixed(c: RGB, amount: number): RGB {
  const target = amount < 0 ? 0 : 1;
  const t = Math.abs(amount);
  return c.map((v) => v + (target - v) * t) as RGB;
}

function readable(c: RGB, page: RGB, towardWhite: boolean, minimum: number): RGB {
  let step = 0;
  let candidate = c;
  while (contrast(candidate, page) < minimum && step < 1) {
    step += 0.05;
    candidate = mixed(c, towardWhite ? step : -step);
  }
  return candidate;
}

const hex = (c: RGB) => `#${c.map((v) => Math.round(Math.min(1, Math.max(0, v)) * 255).toString(16).padStart(2, '0')).join('')}`;

export function parseHex(value: string | undefined): RGB | undefined {
  if (!value || !/^#?[0-9a-f]{6}$/i.test(value)) return undefined;
  const n = parseInt(value.replace('#', ''), 16);
  return [(n >> 16) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255];
}

/** The custom theme's CSS variables for light and dark, as on the iPhone. */
export function customPalette(c: RGB) {
  const strong = hex(readable(c, white, false, 4.5));
  return {
    light: { accent: hex(c), strong, text: hex(readable(c, lightPage, false, 4.5)) },
    dark: { accent: hex(luminance(c) < 0.18 ? readable(c, darkPage, true, 3) : c), strong, text: hex(readable(c, darkPage, true, 4.5)) },
  };
}

/** Puts the account's theme colour on the page. */
export function applyThemeColor(look: LookData | undefined) {
  const root = document.documentElement;
  const choice = look?.themeColor;
  const custom = choice === 'custom' ? parseHex(look?.themeCustomColor) : undefined;
  if (choice && choice !== 'ink' && (choice !== 'custom' || custom)) root.dataset.accent = choice;
  else delete root.dataset.accent;
  let style = document.getElementById('folio-custom-theme');
  if (!custom) { style?.remove(); return; }
  if (!style) {
    style = document.createElement('style');
    style.id = 'folio-custom-theme';
    document.head.append(style);
  }
  const p = customPalette(custom);
  const vars = (m: typeof p.light) => `--accent: ${m.accent}; --accent-strong: ${m.strong}; --accent-text: ${m.text};`;
  style.textContent = `:root[data-accent='custom'] { ${vars(p.light)} }
@media (prefers-color-scheme: dark) { :root[data-accent='custom']:not([data-theme='light']) { ${vars(p.dark)} } }
:root[data-theme='dark'][data-accent='custom'] { ${vars(p.dark)} }`;
}
