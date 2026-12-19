import assert from 'node:assert/strict';
import { test } from 'node:test';
import { seasonFor } from '../src/app/lib/season.ts';

// The same seasons as Season.swift.
test('seasons follow the month and the region', () => {
  assert.equal(seasonFor(12, 'GB'), 'winter');
  assert.equal(seasonFor(12, 'AU'), 'summer', 'six months later in the south');
  assert.equal(seasonFor(7, 'IN'), 'monsoon');
  assert.equal(seasonFor(10, 'IN'), 'autumn');
  assert.equal(seasonFor(8, 'TH'), 'monsoon');
  assert.equal(seasonFor(1, 'SG'), 'monsoon');
  assert.equal(seasonFor(4, undefined), 'spring');
});
