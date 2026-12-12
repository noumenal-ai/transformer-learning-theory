'use strict';
(() => {
  const element = id => document.getElementById(id);
  let results;
  const render = () => {
    const arity = Number(element('witness-arity').value);
    const depth = Number(element('witness-depth').value);
    const condition = results.conditions.find(row => row.arity === arity && row.depth === depth);
    if (!condition) throw new Error('Missing witness condition');
    const x = value => 35 + 430 * value;
    const y = value => 166 - 126 * value;
    const points = condition.points.map(point => `${x(point.x_num / point.x_den)},${y(point.y_num / point.y_den)}`).join(' ');
    const dots = condition.points.map(point => `<circle cx="${x(point.x_num / point.x_den)}" cy="${y(point.y_num / point.y_den)}" r="2.7" fill="#245edb"/>`).join('');
    element('witness-chart').innerHTML = `<svg viewBox="0 0 500 210" role="img" aria-label="Tent function composed ${depth} times with ${arity} branches. Its threshold route changes ${condition.route_changes} times on the exact grid." style="font:12px ui-monospace,monospace;fill:#4f6177"><line x1="35" y1="166" x2="465" y2="166" stroke="#b9c9dd"/><line x1="35" y1="40" x2="465" y2="40" stroke="#d4deea"/><line x1="35" y1="103" x2="465" y2="103" stroke="#9b5921" stroke-dasharray="5 4"/><text x="10" y="170">0</text><text x="10" y="44">1</text><text x="3" y="107">½</text><text x="35" y="194" text-anchor="middle">0</text><text x="465" y="194" text-anchor="middle">1</text><text x="250" y="194" text-anchor="middle">input x</text><polyline points="${points}" fill="none" stroke="#245edb" stroke-width="2.5"/>${dots}</svg>`;
    element('witness-changes').textContent = condition.route_changes;
    element('witness-bound').textContent = `≤ ${condition.shallower_bound}`;
  };
  for (const id of ['witness-arity', 'witness-depth']) element(id).addEventListener('change', render);
  fetch('demo/depth_witness_results.json').then(response => {
    if (!response.ok) throw new Error('Witness output unavailable');
    return response.json();
  }).then(data => {
    if (!Array.isArray(data.conditions) || data.conditions.length !== 6) throw new Error('Witness output incomplete');
    results = data;
    render();
    element('witness-arity').disabled = false;
    element('witness-depth').disabled = false;
  }).catch(() => { element('witness-error').hidden = false; });
})();
