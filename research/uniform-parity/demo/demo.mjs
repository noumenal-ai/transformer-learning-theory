import {fullForward} from './matrix-engine.mjs';
const $ = id => document.getElementById(id);
const svgNS = 'http://www.w3.org/2000/svg';
let data;
let bits = [1, 0, 1, 1, 0, 1, 0, 0];
let elapsed = 0;
let timer = null;
let lastTick = 0;
let currentChapter = -1;
const scenes = [
  {start: 0, id: 'input', text: 'Can the same tiny attention network tell whether the number of ones is odd, however long the sequence gets?'},
  {start: 8, id: 'architecture', text: 'Two attention layers, one head each. The matrices stay fixed. Positions contain explicit quadratic, cubic and alternating features.'},
  {start: 20, id: 'theorem', text: 'Lean connects the literal matrices to an all-length exact-real proof: the signed output margin is greater than one half.'},
  {start: 31, id: 'execution', text: 'Now replay a full-network computation at 4,096 ones. Float64 answers correctly. This float32 execution selects the neighboring address and answers incorrectly.'},
  {start: 44, id: 'precision', text: 'The weights are fixed, but the positional numbers grow. The measured arithmetic loses the differences that separate neighboring addresses.'},
  {start: 55, id: 'evidence', text: 'Inspect the proof, code, full trace and prior constructions. This is a capability theorem and an implementation observation, with different guarantees.'},
];
const format = value => `${value >= 0 ? '+' : '−'}${Math.abs(value).toFixed(9)}`;
const formatWeight = value => value > 0 && value < .00001 ? value.toExponential(5) : value.toFixed(9);

function pauseTour() {
  if (timer !== null) cancelAnimationFrame(timer);
  timer = null;
  $('play-tour').textContent = 'Play 60-second tour';
  $('play-tour').setAttribute('aria-pressed', 'false');
}
function setTime(value, scroll = false) {
  elapsed = Math.max(0, Math.min(60, value));
  $('tour-time').value = String(elapsed);
  const second = Math.floor(elapsed);
  $('tour-clock').textContent = `${Math.floor(second / 60)}:${String(second % 60).padStart(2, '0')} / 1:00`;
  const chapter = scenes.findLastIndex(scene => elapsed >= scene.start);
  if (chapter !== currentChapter) {
    currentChapter = chapter;
    $('narration').textContent = scenes[chapter].text;
    document.querySelectorAll('[data-seek]').forEach((button, index) => {
      button.classList.toggle('active', index === chapter);
      if (index === chapter) button.setAttribute('aria-current', 'step'); else button.removeAttribute('aria-current');
    });
    if (scroll) $(scenes[chapter].id).scrollIntoView({behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth', block: 'start'});
  }
  if (elapsed >= 60) pauseTour();
}
function tick(now) {
  const seconds = (now - lastTick) / 1000;
  lastTick = now;
  setTime(elapsed + seconds, true);
  if (elapsed < 60 && timer !== null) timer = requestAnimationFrame(tick);
}
$('play-tour').addEventListener('click', () => {
  if (timer !== null) { pauseTour(); return; }
  if (elapsed >= 60) setTime(0);
  $('play-tour').textContent = 'Pause tour';
  $('play-tour').setAttribute('aria-pressed', 'true');
  $(scenes[Math.max(currentChapter, 0)].id).scrollIntoView({behavior: 'instant', block: 'start'});
  lastTick = performance.now();
  timer = requestAnimationFrame(tick);
});
$('reset-tour').addEventListener('click', () => { pauseTour(); currentChapter = -1; setTime(0, true); });
$('tour-time').addEventListener('input', () => { pauseTour(); currentChapter = -1; setTime(Number($('tour-time').value), true); });
document.querySelectorAll('[data-seek]').forEach(button => button.addEventListener('click', () => {
  pauseTour(); currentChapter = -1; setTime(Number(button.dataset.seek), true);
}));
document.addEventListener('visibilitychange', () => { if (document.hidden) pauseTour(); });

function runSmallInput() {
  const result = fullForward(bits, data.architecture, $('mask').value);
  $('live-length').textContent = String(bits.length);
  $('live-count').textContent = String(result.count);
  $('live-expected').textContent = result.expectedOdd ? 'Odd' : 'Even';
  $('live-score').textContent = format(result.score);
  $('live-status').textContent = result.signedMargin > 0 ? 'Correct sign for this live input.' : 'Incorrect sign for this live input.';
  $('live-status').dataset.correct = String(result.signedMargin > 0);
  $('live-status').dataset.score = String(result.score);
  $('add-bit').disabled = bits.length === 12;
  $('remove-bit').disabled = bits.length === 0;
}
function renderBits(focusIndex) {
  $('bits').replaceChildren();
  bits.forEach((value, index) => {
    const button = document.createElement('button');
    button.textContent = String(value);
    button.setAttribute('aria-label', `Input bit ${index + 1}, value ${value}`);
    button.setAttribute('aria-pressed', String(value === 1));
    button.addEventListener('click', () => { pauseTour(); bits[index] = 1 - bits[index]; renderBits(index); });
    $('bits').append(button);
  });
  if (bits.length === 0) {
    const text = document.createElement('p'); text.className = 'small'; text.textContent = 'Empty bit input. The distinguished query remains.'; $('bits').append(text);
  }
  runSmallInput();
  if (focusIndex !== undefined) $('bits').querySelectorAll('button')[focusIndex]?.focus();
}
$('add-bit').addEventListener('click', () => { pauseTour(); if (bits.length < 12) bits.push(1); renderBits(); });
$('remove-bit').addEventListener('click', () => { pauseTour(); bits.pop(); renderBits(); });
$('mask').addEventListener('change', () => { pauseTour(); runSmallInput(); });

function makeSVG(tag, attributes, text) {
  const element = document.createElementNS(svgNS, tag);
  for (const [key, value] of Object.entries(attributes)) element.setAttribute(key, String(value));
  if (text !== undefined) element.textContent = text;
  return element;
}
function plotAttention(row, target) {
  const svg = makeSVG('svg', {viewBox: '0 0 430 235', role: 'img'});
  const title = makeSVG('title', {}, `${row.dtype} attention: maximum at address ${row.maximum_indices.map(j => j + 1).join(', ')}, target address ${row.k + 1}.`);
  svg.append(title);
  const points = row.near_target.filter(point => point.index >= row.k - 3);
  const left = 48, width = 350, top = 15, height = 150, stride = width / points.length;
  for (const tick of [0, .5, 1]) {
    const y = top + height * (1 - tick);
    svg.append(makeSVG('line', {x1: left, x2: left + width, y1: y, y2: y, stroke: '#dde4e4'}));
    svg.append(makeSVG('text', {x: left - 10, y: y + 4, 'text-anchor': 'end', fill: '#52666f', 'font-size': 11}, `${tick * 100}%`));
  }
  points.forEach((point, i) => {
    const x = left + stride * i + 10, barWidth = stride - 20;
    if (point.is_target) svg.append(makeSVG('rect', {x: x - 5, y: top - 5, width: barWidth + 10, height: height + 10, fill: 'none', stroke: '#306e57', 'stroke-width': 2, rx: 3}));
    svg.append(makeSVG('rect', {x, y: top + height * (1 - point.weight), width: barWidth, height: height * point.weight, fill: row.dtype === 'float64' ? '#1d637f' : '#b84d28', rx: 2}));
    svg.append(makeSVG('text', {x: x + barWidth / 2, y: top + height + 24, 'text-anchor': 'middle', fill: '#172c37', 'font-size': 12}, String(point.position_r)));
  });
  svg.append(makeSVG('text', {x: left + width / 2, y: 220, 'text-anchor': 'middle', fill: '#52666f', 'font-size': 11}, 'One-based attention address r'));
  target.replaceChildren(svg);
}
function renderEvidence() {
  const p = data.provenance;
  const backend = p.blas.toLowerCase().includes('accelerate') ? 'Apple Accelerate' : 'BLAS recorded in receipt';
  $('run-provenance').textContent = `Local CPU run ${p.started_utc.slice(0, 10)} · Python ${p.python} · NumPy ${p.numpy} · ${backend} · ${p.machine} · thread caps 1 · query block ${p.query_block_size}`;
  for (const [name, head] of Object.entries(data.architecture.matrices)) {
    for (const [matrixName, values] of Object.entries(head)) {
      const article = document.createElement('article'); const h = document.createElement('h4'); const pre = document.createElement('pre');
      h.textContent = `${name} · ${matrixName} · ${values.length} × ${values[0].length}`;
      pre.textContent = values.map(row => `[ ${row.map(value => String(value).padStart(3)).join(' ')} ]`).join('\n');
      article.append(h, pre); $('matrices').append(article);
    }
  }
  const table = $('top-addresses'); table.replaceChildren();
  for (const row of data.uniform_cases) {
    const suffix = row.dtype === 'float64' ? '64' : '32';
    $(`score${suffix}`).textContent = format(row.score);
    $(`verdict${suffix}`).textContent = `${row.correct ? 'Correct' : 'Incorrect'} · ${row.score > 0 ? 'odd' : 'even'} output`;
    $(`maximum${suffix}`).textContent = `Maximum at address r = ${row.maximum_indices.map(j => (j + 1).toLocaleString('en-US')).join(', ')}. Target weight: ${(row.target_attention_weight * 100).toFixed(5)}%.`;
    plotAttention(row, $(`attention${suffix}`));
    row.top_two_attention_addresses.forEach((point, index) => {
      const tr = document.createElement('tr');
      for (const value of [row.dtype, index + 1, point.index, point.position_r, String(point.logit), formatWeight(point.weight)]) {
        const cell = document.createElement('td'); cell.textContent = String(value); tr.append(cell);
      }
      table.append(tr);
    });
  }
  const f32 = data.uniform_cases.find(row => row.dtype === 'float32');
  const f64 = data.uniform_cases.find(row => row.dtype === 'float64');
  const r = f32.k + 1;
  $('cubic-value').textContent = (BigInt(r) ** 3n).toLocaleString('en-US');
  $('cubic-description').textContent = `r³ at the target address r = ${r.toLocaleString('en-US')}. This integer enters a state with only seven coordinates.`;
  $('mechanism-summary').textContent = `The local float32 reciprocal implies a count of ${f32.implied_count.toFixed(9)}. Yet its largest formed logit is at r = ${f32.maximum_indices[0] + 1}, while float64 selects the correct r = ${f64.maximum_indices[0] + 1}. The trace diagnoses a precision cost in the polynomial positions and large dot products, not a failure of the exact-real theorem.`;
  $('rc4-comparison').replaceChildren();
  for (const row of data.older_rc4_cases) {
    const paragraph = document.createElement('p');
    paragraph.textContent = `${row.dtype}: raw score ${format(row.score)}; ${row.correct ? 'correct' : 'incorrect'} sign; maximum count indices j = ${row.maximum_indices.join(', ')}. Supplied reference score ${format(row.reference_comparison.reference_score)}. Platform differences are observations, not failed reproduction assertions.`;
    $('rc4-comparison').append(paragraph);
  }
}
async function init() {
  const response = await fetch('../experiments/demo_trace.json');
  if (!response.ok) throw new Error('Trace unavailable.');
  data = await response.json();
  if (data.schema_version !== 1 || data.uniform_cases.length !== 2) throw new Error('Unexpected evidence schema.');
  renderEvidence(); renderBits();
  for (const id of ['play-tour', 'reset-tour', 'tour-time', 'mask']) $(id).disabled = false;
  setTime(0);
}
init().catch(() => { $('load-error').hidden = false; $('live-status').textContent = 'Live computation unavailable; inspect the linked source and saved trace.'; });
