'use strict';
(() => {
  const element = id => document.getElementById(id);
  let data;
  let revealed = false;
  const selected = () => data.results[Number(element('scenario').value)];
  const reset = () => {
    revealed = false;
    const current = selected();
    element('rule-count').textContent = current.new_transitive_rule ? '3' : '2';
    element('initial-slots').textContent = current.passes[0].places;
    element('rule-description').textContent = current.new_transitive_rule
      ? 'The added rule combines two ancestor answers. Empty entries supply extra slots for open questions.'
      : 'The original rules extend answers through parent facts. Empty entries supply extra slots for open questions.';
    element('rule-code').replaceChildren();
    element('rule-code').append(document.createTextNode(current.new_transitive_rule ? 'ancestor(x, z) + ancestor(z, y)' : 'parent(x, z) + ancestor(z, y)'));
    element('rule-code').append(document.createElement('br'));
    const result = document.createElement('span');
    result.textContent = 'yields ancestor(x, y)';
    element('rule-code').append(result);
    document.querySelectorAll('input[name="prediction"]').forEach(input => { input.checked = false; });
    element('prediction-feedback').textContent = '';
    element('replay-status').textContent = 'READY TO REPLAY';
    element('reveal').textContent = 'Reveal the four passes';
    element('chart').innerHTML = '<p>What can the program reach?</p><div class="question-mark" aria-hidden="true">?</div><p>Choose a configuration, then reveal its recorded result.</p>';
    element('chart').setAttribute('aria-label', 'Results are hidden until you reveal the passes');
    document.querySelector('.pass-controls').hidden = true;
    document.querySelector('.run-stats').hidden = true;
  };
  const render = () => {
    if (!revealed) return;
    const current = selected();
    const pass = Number(element('pass').value);
    const result = current.passes[pass - 1];
    const x = index => 52 + index * 127;
    const y = value => 220 - value * 11;
    const points = current.longest_links.slice(0, pass).map((value, index) => `${x(index)},${y(value)}`).join(' ');
    const labels = [0,4,8,12,16].map(value => `<line x1="42" y1="${y(value)}" x2="452" y2="${y(value)}" stroke="#e0e7f0"/><text x="30" y="${y(value)+4}" text-anchor="end">${value}</text>`).join('');
    const ticks = [1,2,3,4].map((value, index) => `<text x="${x(index)}" y="250" text-anchor="middle">Pass ${value}</text>`).join('');
    const dots = current.longest_links.slice(0, pass).map((value, index) => `<g class="result-point" style="animation-delay:${index*90}ms"><circle class="chart-point" cx="${x(index)}" cy="${y(value)}" r="5"/><text x="${x(index)}" y="${y(value)-14}" text-anchor="middle" fill="#245edb" font-size="18">${value}</text></g>`).join('');
    element('chart').innerHTML = `<svg viewBox="0 0 480 270" role="img" aria-label="Longest links through pass ${pass}: ${current.longest_links.slice(0,pass).join(', ')}" style="font-family:ui-monospace,monospace;font-size:12px;fill:#4f6177">${labels}<polyline class="chart-line" points="${points}"/>${dots}${ticks}</svg>`;
    element('chart').removeAttribute('aria-label');
    element('pass-label').textContent = pass;
    element('reach').textContent = result.longest_link;
    element('answers').textContent = result.answer_count;
    element('slots').textContent = result.places;
    element('previous').disabled = pass === 1;
    element('next').disabled = pass === 4;
    element('replay-status').textContent = `RECORDED PASS ${pass} OF 4`;
    document.querySelector('.pass-controls').hidden = false;
    document.querySelector('.run-stats').hidden = false;
  };
  element('scenario').addEventListener('change', reset);
  element('reveal').addEventListener('click', () => {
    revealed = true;
    element('pass').value = 4;
    const actual = selected().longest_links[3];
    const prediction = document.querySelector('input[name="prediction"]:checked');
    element('prediction-feedback').textContent = prediction ? (Number(prediction.value) === actual ? `That matches: ${actual} links at pass four.` : `The recorded result is ${actual} links at pass four.`) : `The recorded result is ${actual} links at pass four.`;
    element('reveal').textContent = 'Replay the four passes';
    render();
  });
  element('pass').addEventListener('input', render);
  for (const [id, change] of [['previous', -1], ['next', 1]]) element(id).addEventListener('click', () => {
    element('pass').value = Math.min(4, Math.max(1, Number(element('pass').value) + change));
    render();
  });
  fetch('demo/summary.json').then(response => {
    if (!response.ok) throw new Error(`Saved results: HTTP ${response.status}`);
    return response.json();
  }).then(result => {
    if (!Array.isArray(result.results) || result.results.length !== 5 || !result.results.every(condition => condition.passes.length === 4 && condition.longest_links.length === 4)) throw new Error('Incomplete saved results');
    data = result;
    element('scenario').disabled = false;
    element('reveal').disabled = false;
    reset();
  }).catch(() => {
    element('load-error').hidden = false;
    element('replay-status').textContent = 'REPLAY UNAVAILABLE';
  });
})();
