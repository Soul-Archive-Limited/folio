import assert from 'node:assert/strict';
import { test } from 'node:test';
import { customPalette, parseHex } from '../src/app/lib/theme.ts';

// The web works out "Your colour" with the iPhone's rules (CustomThemePalette).
test('a custom colour keeps readable text in light and dark', () => {
  const pink = parseHex('E0407A');
  assert.ok(pink);
  const p = customPalette(pink);
  assert.equal(p.light.accent, '#e0407a');
  assert.notEqual(p.light.text, p.light.accent, 'pink text is darkened until it reads on the light page');
  assert.notEqual(p.dark.text, p.light.text, 'and lightened on the dark page');
});

test('a very dark custom colour is lifted so it shows on the dark page', () => {
  const p = customPalette(parseHex('101020')!);
  assert.notEqual(p.dark.accent, '#101020');
  assert.equal(p.light.accent, '#101020');
});

test('only six-digit hex colours are accepted', () => {
  assert.equal(parseHex('zzz'), undefined);
  assert.equal(parseHex(undefined), undefined);
  assert.deepEqual(parseHex('#FF0000'), [1, 0, 0]);
});
