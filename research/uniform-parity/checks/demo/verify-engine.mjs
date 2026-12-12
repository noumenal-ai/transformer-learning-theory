#!/usr/bin/env node
/** Finite checks of the separate browser binary64 program, not a theorem proof. */
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFile, writeFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import {fullForward} from '../../demo/matrix-engine.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const dataFile = path.resolve(here, '../../experiments/demo_trace.json');
const dataBytes = await readFile(dataFile);
const data = JSON.parse(dataBytes);
const snapshot = JSON.stringify(data);
const fixture = data.small_fixture;
const results = {status: 'running', checked_at: new Date().toISOString(), node: process.version,
  scope: 'Independent browser JavaScript binary64 program. Finite selected checks, not exact-real proof or NumPy kernel certification.',
  data_sha256: createHash('sha256').update(dataBytes).digest('hex'), checks: [], finite_exhaustive: []};
const close = (actual, expected, epsilon, label) => assert.ok(Math.abs(actual-expected) <= epsilon, `${label}: ${actual} vs ${expected}`);

for (const mask of ['full', 'causal']) {
  const actual = fullForward(fixture.input.bits, data.architecture, mask);
  const top = actual.traces[1];
  close(actual.score, fixture.score, 1e-12, `${mask} fixture score`);
  close(actual.reciprocal, fixture.t, 1e-14, `${mask} fixture reciprocal`);
  assert.equal(fixture.near_target.length, 9);
  let maxLogitError = 0, maxWeightError = 0;
  fixture.near_target.forEach(point => {
    maxLogitError = Math.max(maxLogitError, Math.abs(top.logits[point.index] - point.logit));
    maxWeightError = Math.max(maxWeightError, Math.abs(top.weights[point.index] - point.weight));
    close(top.logits[point.index], point.logit, 1e-11, `${mask} fixture logit ${point.index}`);
    close(top.weights[point.index], point.weight, 1e-12, `${mask} fixture weight ${point.index}`);
  });
  results.checks.push({name: `${mask} n8 NumPy fixture`, passed: true, score: actual.score,
    score_error: actual.score-fixture.score, maximum_logit_error: maxLogitError, maximum_weight_error: maxWeightError});
}

let total = 0;
for (let n = 0; n <= 8; n++) {
  for (const mask of ['full', 'causal']) {
    let minimum = Infinity;
    for (let word = 0; word < 2**n; word++) {
      const bits = Array.from({length: n}, (_, index) => (word >> index) & 1);
      const output = fullForward(bits, data.architecture, mask);
      assert.equal(output.count, bits.reduce((sum, bit) => sum+bit, 0));
      assert.ok(output.signedMargin > .5, `n${n} word${word} ${mask}: margin ${output.signedMargin}`);
      assert.equal(output.states.length, n+1);
      assert.ok(output.states.every(row => row.length === 7 && row.every(Number.isFinite)));
      assert.equal(output.traces.length, 2);
      for (const trace of output.traces) {
        assert.equal(trace.weights.length, n+1);
        close(trace.weights.reduce((sum, value) => sum+value, 0), 1, 1e-12, 'normalized query weights');
      }
      minimum = Math.min(minimum, output.signedMargin);
      total++;
    }
    results.finite_exhaustive.push({n, mask, input_count: 2**n, minimum_signed_margin: minimum, failures: 0});
  }
}
assert.equal(total, 1022);
results.checks.push({name: 'All n0..8 inputs with both masks', passed: true, forward_count: total});

for (const bits of [Array(13).fill(0), [2], [true], '101']) {
  assert.throws(() => fullForward(bits, data.architecture), /zero to twelve binary/);
}
assert.throws(() => fullForward([], data.architecture, 'unknown'), /Unknown attention mask/);
assert.throws(() => fullForward([], {...data.architecture, beta: 2}), /Unexpected model contract/);
results.checks.push({name: 'Invalid inputs and incompatible model contracts are rejected', passed: true});
assert.equal(JSON.stringify(data), snapshot);
assert.deepEqual(await readFile(dataFile), dataBytes);
results.checks.push({name: 'Matrix/evidence input is unchanged by every forward', passed: true});
results.status = 'passed';
await writeFile(path.join(here, 'engine-results.json'), `${JSON.stringify(results, null, 2)}\n`);
console.log(JSON.stringify({status: results.status, groups: results.checks.length,
  finite_exhaustive_forwards: total, fixture_forwards: 2,
  minimum_signed_margin: Math.min(...results.finite_exhaustive.map(row => row.minimum_signed_margin))}, null, 2));
