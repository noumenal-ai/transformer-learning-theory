// Independent small-input JavaScript binary64 execution of the exported matrices.
// This is neither exact-real arithmetic nor the NumPy/BLAS execution kernel.
const dot = (a, b) => a.reduce((total, value, index) => total + value * b[index], 0);
const project = (row, matrix) => matrix.map(weights => dot(row, weights));

export function fullForward(bits, architecture, mask = 'full') {
  if (!Array.isArray(bits) || bits.length > 12 || bits.some(x => x !== 0 && x !== 1)) {
    throw new Error('Use zero to twelve binary input tokens.');
  }
  if (!['full', 'causal'].includes(mask)) throw new Error('Unknown attention mask.');
  if (architecture.beta !== 1 || architecture.residual_dimension !== 7 || architecture.head_dimension !== 2) {
    throw new Error('Unexpected model contract.');
  }
  let states = [...bits, 1].map((bit, j) => {
    const r = j + 1;
    return [bit, j === bits.length ? 1 : 0, r * r, r * r * r, j % 2 ? 1 : -1, 0, 0];
  });
  const traces = [];
  for (const name of ['bottom', 'top']) {
    const head = architecture.matrices[name];
    const queries = states.map(row => project(row, head.WQ));
    const keys = states.map(row => project(row, head.WK));
    const values = states.map(row => project(row, head.WV));
    const next = states.map((row, i) => {
      const logits = keys.map((key, j) => mask === 'causal' && j > i ? -Infinity : dot(queries[i], key));
      const maximum = Math.max(...logits);
      const exponentials = logits.map(value => Math.exp(value - maximum));
      const total = exponentials.reduce((sum, value) => sum + value, 0);
      const weights = exponentials.map(value => value / total);
      const average = [0, 0];
      weights.forEach((weight, j) => values[j].forEach((value, d) => { average[d] += weight * value; }));
      const update = project(average, head.WO);
      if (i === states.length - 1) traces.push({layer: name, query: queries[i], logits, weights});
      return row.map((value, d) => value + update[d]);
    });
    states = next;
  }
  const score = dot(states.at(-1), architecture.readout) - architecture.threshold;
  const count = bits.reduce((sum, bit) => sum + bit, 0);
  return {score, count, expectedOdd: count % 2 === 1, signedMargin: (count % 2 ? 1 : -1) * score,
    reciprocal: states.at(-1)[5], states, traces};
}
