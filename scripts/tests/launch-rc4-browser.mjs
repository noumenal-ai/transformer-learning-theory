#!/usr/bin/env node
/** RC4 browser regression checks. Historical RC2/RC3 receipts are never overwritten. */
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { existsSync, createReadStream } from 'node:fs';
import { readFile, writeFile, mkdir, stat } from 'node:fs/promises';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const output = path.join(root, 'launch/evidence/rc4-checks/browser');
await mkdir(output, { recursive: true });
const require = createRequire(import.meta.url);
const candidates = [process.env.PLAYWRIGHT_MODULE, 'playwright', path.join(process.env.HOME || '', '.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')].filter(Boolean);
let playwright;
for (const candidate of candidates) {
  try { playwright = require(candidate); break; } catch {}
}
if (!playwright) throw new Error('Playwright unavailable; set PLAYWRIGHT_MODULE to an installed Playwright module.');
const systemChrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE || (existsSync(systemChrome) ? systemChrome : undefined);
const browser = await playwright.chromium.launch({ headless: true, ...(executablePath ? { executablePath } : {}) });
const production = JSON.parse(await readFile(path.join(root, 'launch/site/release-config.json'), 'utf8'));
const base = new URL(process.env.LAUNCH_PREVIEW_URL || `http://127.0.0.1:8002${new URL(production.public_base_url).pathname}`);
const expected = JSON.parse(await readFile(path.join(root, 'launch/demo/summary.json'), 'utf8'));
const witnessExpected = JSON.parse(await readFile(path.join(root, 'launch/demo/depth_witness_results.json'), 'utf8'));
const report = { status: 'running', checked_at: new Date().toISOString(), preview_url: base.href, production_url: production.public_base_url, browser: await browser.version(), viewport_checks: [], checks: [], failures: [], console_errors: [], page_errors: [], external_requests: [] };
let server;

async function check(name, fn) {
  try {
    const result = await fn();
    report.checks.push({ name, status: 'passed', ...(result ? { result } : {}) });
    console.log(`PASS ${name}`);
  } catch (error) {
    report.checks.push({ name, status: 'failed', error: error.message });
    report.failures.push({ name, error: error.message });
    console.error(`FAIL ${name}: ${error.message}`);
  }
}
async function loaded(page, url = base.href) {
  const response = await page.goto(url);
  assert.equal(response.status(), 200);
  await page.waitForFunction(() => !document.getElementById('scenario').disabled);
  await page.waitForFunction(() => !document.getElementById('witness-arity').disabled);
}
async function selectReveal(page, index = 3, prediction) {
  await page.locator('#scenario').selectOption(String(index));
  if (prediction !== undefined) await page.locator(`input[name="prediction"][value="${prediction}"]`).check();
  await page.locator('#reveal').click();
}
async function assertValues(page, record) {
  for (const [id, expectedValue] of Object.entries({ reach: record.longest_link, answers: record.answer_count, slots: record.places, 'pass-label': record.pass })) {
    assert.equal((await page.locator(`#${id}`).textContent()).trim(), String(expectedValue), `${id} differs at pass ${record.pass}`);
  }
  assert.equal(await page.locator('#previous').isDisabled(), record.pass === 1);
  assert.equal(await page.locator('#next').isDisabled(), record.pass === 4);
}
async function assertWitness(page, arity, depth) {
  const condition = witnessExpected.conditions.find(row => row.arity === arity && row.depth === depth);
  assert.equal((await page.locator('#witness-changes').textContent()).trim(), String(condition.route_changes));
  assert.equal((await page.locator('#witness-bound').textContent()).trim(), `≤ ${condition.shallower_bound}`);
  const chart = page.locator('#witness-chart svg');
  assert.equal(await chart.getAttribute('role'), 'img');
  assert.equal(await chart.getAttribute('aria-label'), `Tent function composed ${depth} times with ${arity} branches. Its threshold route changes ${condition.route_changes} times on the exact grid.`);
  assert.equal(await chart.locator('circle').count(), condition.points.length);
  assert.equal((await chart.locator('polyline').getAttribute('points')).trim().split(/\s+/).length, condition.points.length);
}

try {
  {
    const context = await browser.newContext({ viewport: { width: 1440, height: 1000 }, deviceScaleFactor: 1 });
    const page = await context.newPage();
    page.on('pageerror', error => report.page_errors.push(error.message));
    page.on('console', message => { if (message.type() === 'error') report.console_errors.push(message.text()); });
    page.on('request', request => { if (new URL(request.url()).origin !== base.origin) report.external_requests.push(request.url()); });
    await loaded(page);

    await check('attention head/depth result leads with exact model and review scope', async () => {
      const title = await page.locator('#formal-title').innerText();
      assert.equal(title.replace(/\s+/g, ' ').trim(), 'What can one more attention layer buy?');
      assert.match(await page.locator('[data-claim="R01"]').textContent(), /parity on n ≥ 2 bits, one layer needs n heads; two layers need only one head each/);
      assert.match(await page.locator('[data-claim="R02"]').textContent(), /supplied review records successful Lean checks in separate 4\.31 and 4\.29 environments/);
      assert.match(await page.locator('[data-claim="R04"]').textContent(), /no MLP or normalization/);
      assert.match(await page.locator('[data-claim="R04"]').textContent(), /Parameters may depend on input length and the target function/);
      assert.match(await page.locator('[data-claim="R11"]').textContent(), /one-layer head law is prior work/);
      assert.match(await page.locator('[data-claim="R12"]').textContent(), /private original sources are not included/);
      const order = await page.locator('main > section[id]').evaluateAll(elements => elements.map(element => element.id));
      assert.ok(order.indexOf('formal-result') < order.indexOf('numerical-boundary'));
      assert.ok(order.indexOf('numerical-boundary') < order.indexOf('routing-result'));
      assert.ok(order.indexOf('routing-result') < order.indexOf('demonstration'));
      return { section_order: order, verification: 'supplied Lean review plus local integrity and selected numerical rerun' };
    });

    await check('uniform margin and seven-coordinate resource contract remain explicit', async () => {
      const margin = await page.locator('[data-claim="R06"]').innerText();
      assert.match(margin, /λ = 2/);
      assert.match(margin, /margin > ½/);
      assert.match(margin, /signed exact-real margin greater than 1\/2 at every input length/);
      const matrix = await page.locator('[data-claim="R07"]').textContent();
      assert.match(matrix, /residual dimension seven, head dimension two, and one head in each of two layers/);
      assert.match(matrix, /Seven is a sufficient dimension, not a proved minimum/);
      assert.match(await page.locator('[data-claim="R08"]').textContent(), /n \+ 1 target-dependent positional labels/);
      await page.locator('.resource-comparison summary').click();
      const rows = await page.locator('.resource-comparison tbody tr').evaluateAll(elements => elements.map(element => [...element.querySelectorAll('th,td')].map(cell => cell.textContent.trim())));
      assert.deepEqual(rows, [
        ['Original canonical witness', '4(n + 2)', '4(n + 2)', 'n + 1'],
        ['Uniform-margin refinement', '4(n + 2)', '4(n + 2)', '2'],
        ['Direct constant-width realization', '7', '2', '2']
      ]);
      await page.locator('.resource-comparison summary').click();
      return { resource_rows: rows, minimum_dimension_claimed: false };
    });

    await check('numerical failure, figure, control and erratum keep separate scopes', async () => {
      assert.match(await page.locator('[data-claim="R13"]').textContent(), /n = 16,384, k = 8,192 and λ = 16,385/);
      assert.match(await page.locator('[data-claim="R13"]').textContent(), /five equal maximal logits/);
      assert.match(await page.locator('[data-claim="R13"]').textContent(), /wrong sign, about −0\.60/);
      assert.match(await page.locator('[data-claim="R15"]').textContent(), /λ = 2.*has not received the same independent rounding reconstruction/);
      assert.match(await page.locator('[data-claim="R16"]').textContent(), /changes the floating-point program/);
      assert.match(await page.locator('[data-claim="R16"]').textContent(), /not an execution of the new seven-coordinate matrices/);
      const figure = page.locator('.precision-figure img');
      await figure.scrollIntoViewIfNeeded();
      await figure.evaluate(image => image.decode());
      assert.match(await figure.getAttribute('alt'), /8190 through 8194/);
      assert.deepEqual(await figure.evaluate(image => [image.naturalWidth, image.naturalHeight]), [2640, 1770]);
      const errata = page.locator('a[href="evidence/MANUSCRIPT_ERRATUM_2026-12-12.md"]');
      assert.ok(await errata.count() >= 1);
      const response = await context.request.get(new URL(await errata.first().getAttribute('href'), base).href);
      assert.equal(response.status(), 200);
      const text = await response.text();
      assert.match(text, /float32/);
      assert.match(text, /ModelStore/);
      return { figure_dimensions: [2640, 1770], erratum_status: response.status() };
    });

    await check('production metadata and reviewed editorial correction are retained', async () => {
      assert.equal(await page.locator('link[rel="canonical"]').getAttribute('href'), production.public_base_url);
      assert.equal(production.public_base_url, 'https://noumenal-ai.github.io/transformer-learning-theory/');
      const imageUrl = new URL('social-preview.png', production.public_base_url).href;
      const metadata = { 'og:url': production.public_base_url, 'og:image': imageUrl, 'og:image:width': '1200', 'og:image:height': '630', 'og:image:type': 'image/png', 'twitter:image': imageUrl, 'twitter:card': 'summary_large_image' };
      for (const [key, value] of Object.entries(metadata)) {
        assert.equal(await page.locator(`meta[property="${key}"],meta[name="${key}"]`).getAttribute('content'), value, key);
      }
      const alt = await page.locator('meta[property="og:image:alt"]').getAttribute('content');
      assert.ok(alt.length > 30);
      assert.equal(await page.locator('meta[name="twitter:image:alt"]').getAttribute('content'), alt);
      const image = await context.request.get(new URL('social-preview.png', base).href);
      assert.equal(image.status(), 200);
      const imageBytes = await image.body();
      assert.equal(imageBytes.readUInt32BE(16), 1200);
      assert.equal(imageBytes.readUInt32BE(20), 630);
      const html = await page.content();
      assert.ok(!html.includes('{{'));
      assert.match(html, /RESEARCH DRAFT/);
      assert.match(html, /PUBLIC RELEASE/);
      assert.match(html, /12 DECEMBER 2026/);
      assert.match(await page.locator('[data-claim="Q05"]').textContent(), /The witness composes specifically chosen layers into an iterated tent function; a threshold reads out a binary route\./);
      assert.doesNotMatch(html, /Composing those layers produces an iterated tent function/);
      return { canonical: production.public_base_url, image: imageUrl, dimensions: [1200, 630] };
    });

    await check('all six constructive witness configurations match exact saved data', async () => {
      for (const condition of witnessExpected.conditions) {
        await page.locator('#witness-arity').selectOption(String(condition.arity));
        await page.locator('#witness-depth').selectOption(String(condition.depth));
        await assertWitness(page, condition.arity, condition.depth);
      }
      return { configurations: 6, metrics: ['observed route changes', 'source theorem bound', 'accessible chart label', 'sample count'] };
    });

    await check('constructive witness selectors work by keyboard', async () => {
      await page.locator('#witness-arity').selectOption('3');
      await page.locator('#witness-depth').selectOption('2');
      await page.locator('#witness-arity').focus();
      await page.keyboard.press('2');
      await assertWitness(page, 2, 2);
      await page.keyboard.press('Tab');
      assert.equal(await page.evaluate(() => document.activeElement.id), 'witness-depth');
      await page.keyboard.press('3');
      await assertWitness(page, 2, 3);
      await page.locator('#witness-arity').selectOption('3');
      await page.locator('#witness-depth').selectOption('2');
    });

    await check('all five scenarios and all four passes match the source trace', async () => {
      for (let index = 0; index < expected.results.length; index++) {
        const condition = expected.results[index];
        await page.locator('#scenario').selectOption(String(index));
        assert.equal(await page.locator('.run-stats').isVisible(), false);
        assert.equal(await page.locator('.pass-controls').isVisible(), false);
        assert.equal((await page.locator('#initial-slots').textContent()).trim(), String(condition.passes[0].places));
        assert.equal((await page.locator('#rule-count').textContent()).trim(), condition.new_transitive_rule ? '3' : '2');
        await page.locator(`input[name="prediction"][value="${condition.longest_links[3]}"]`).check();
        await page.locator('#reveal').click();
        assert.match(await page.locator('#prediction-feedback').textContent(), /That matches/);
        for (let pass = 4; pass >= 1; pass--) {
          await assertValues(page, condition.passes[pass - 1]);
          if (pass > 1) await page.locator('#previous').click();
        }
        for (let pass = 2; pass <= 4; pass++) {
          await page.locator('#next').click();
          await assertValues(page, condition.passes[pass - 1]);
        }
      }
      return { scenarios: 5, passes_per_scenario: 4, metrics: ['longest reach', 'answers returned', 'state slots', 'rule count', 'initial slots'] };
    });

    await check('configuration reset, incorrect prediction, and replay', async () => {
      await page.locator('#scenario').selectOption('0');
      assert.equal(await page.locator('input[name="prediction"]:checked').count(), 0);
      assert.equal(await page.locator('#prediction-feedback').textContent(), '');
      await selectReveal(page, 0, 16);
      assert.equal(await page.locator('#prediction-feedback').textContent(), 'The recorded result is 5 links at pass four.');
      await page.locator('#previous').click();
      await page.locator('#reveal').click();
      await assertValues(page, expected.results[0].passes[3]);
      await selectReveal(page, 3);
    });

    await check('keyboard prediction, reveal, range and pass buttons', async () => {
      await page.locator('#scenario').selectOption('3');
      await page.locator('input[name="prediction"][value="16"]').focus();
      await page.keyboard.press('Space');
      assert.equal(await page.locator('input[name="prediction"][value="16"]').isChecked(), true);
      await page.keyboard.press('Tab');
      assert.equal(await page.evaluate(() => document.activeElement.id), 'reveal');
      await page.keyboard.press('Enter');
      await page.locator('#pass').focus();
      await page.keyboard.press('Home');
      await assertValues(page, expected.results[3].passes[0]);
      await page.keyboard.press('ArrowRight');
      await assertValues(page, expected.results[3].passes[1]);
      await page.locator('#next').focus();
      await page.keyboard.press('Enter');
      await assertValues(page, expected.results[3].passes[2]);
    });

    await page.emulateMedia({ reducedMotion: 'reduce' });
    for (const viewport of [{ width: 1440, height: 1000 }, { width: 390, height: 844 }, { width: 320, height: 700 }]) {
      await check(`no horizontal overflow at ${viewport.width}x${viewport.height}`, async () => {
        await page.setViewportSize(viewport);
        await selectReveal(page, 3, 16);
        await page.locator('details.results-details').evaluateAll(elements => elements.forEach(element => { element.open = true; }));
        const widths = await page.evaluate(() => ({ client: document.documentElement.clientWidth, document: document.documentElement.scrollWidth, body: document.body.scrollWidth }));
        report.viewport_checks.push({ ...viewport, ...widths });
        assert.ok(widths.document <= viewport.width && widths.body <= viewport.width, JSON.stringify(widths));
        await page.locator('details.results-details').evaluateAll(elements => elements.forEach(element => { element.open = false; }));
        await page.evaluate(() => window.scrollTo(0, 0));
        if (viewport.width !== 320) await page.screenshot({ path: path.join(output, viewport.width === 1440 ? 'desktop.png' : 'phone.png'), fullPage: true, animations: 'disabled' });
        else await page.screenshot({ path: path.join(output, 'narrow-phone.png'), fullPage: true, animations: 'disabled' });
      });
    }

    await check('reduced-motion preference disables chart animation and smooth scrolling', async () => {
      await page.emulateMedia({ reducedMotion: 'reduce' });
      await selectReveal(page, 3);
      const styles = await page.evaluate(() => ({ scroll: getComputedStyle(document.documentElement).scrollBehavior, points: [...document.querySelectorAll('.result-point')].map(element => getComputedStyle(element).animationName), schematic: [...document.querySelectorAll('.hero-figure .arc')].map(element => getComputedStyle(element).animationName) }));
      assert.equal(styles.scroll, 'auto');
      assert.ok(styles.points.length === 4 && styles.points.every(name => name === 'none'));
      assert.ok(styles.schematic.length === 3 && styles.schematic.every(name => name === 'none'));
      return styles;
    });

    await check('all local landing-page links and social image resolve', async () => {
      const targets = await page.locator('a[href],meta[property="og:image"]').evaluateAll(elements => elements.map(element => element.getAttribute('href') || element.getAttribute('content')));
      const verified = [];
      for (const target of new Set(targets)) {
        const url = new URL(target, base);
        if (url.origin !== base.origin) continue;
        if (url.pathname === base.pathname && url.hash) {
          assert.equal(await page.locator(`[id="${url.hash.slice(1)}"]`).count(), 1, target);
        } else {
          const response = await context.request.get(url.href);
          assert.equal(response.status(), 200, `${target}: HTTP ${response.status()}`);
        }
        verified.push(target);
      }
      return verified;
    });

    await check('JavaScript-disabled fallback retains complete table and research access', async () => {
      const disabled = await browser.newContext({ javaScriptEnabled: false, viewport: { width: 390, height: 844 } });
      const fallback = await disabled.newPage();
      await fallback.goto(base.href);
      assert.equal(await fallback.locator('noscript .notice').isVisible(), true);
      assert.equal(await fallback.locator('#reveal').isDisabled(), true);
      await fallback.locator('#demonstration .results-details summary').click();
      assert.equal(await fallback.locator('#demonstration .results-details tbody tr').count(), 5);
      assert.equal(await fallback.locator('#demonstration .results-details tbody').isVisible(), true);
      const tableRows = await fallback.locator('#demonstration .results-details tbody tr').evaluateAll(rows => rows.map(row => [...row.querySelectorAll('td')].map(cell => Number(cell.textContent))));
      assert.deepEqual(tableRows, expected.results.map(condition => condition.longest_links));
      assert.equal(await fallback.locator('a[href="presentation-and-query/"]').isVisible(), true);
      assert.equal(await fallback.locator('#witness-arity').isDisabled(), true);
      assert.equal(await fallback.locator('#witness-depth').isDisabled(), true);
      assert.match(await fallback.locator('#witness-chart').textContent(), /changes 9 times.*bound is 8/);
      assert.equal((await fallback.locator('#witness-changes').textContent()).trim(), '9');
      assert.equal((await fallback.locator('#witness-bound').textContent()).trim(), '≤ 8');
      assert.equal(await fallback.locator('#formal-title').isVisible(), true);
      assert.match(await fallback.locator('[data-claim="R06"]').textContent(), /margin > ½/);
      assert.match(await fallback.locator('[data-claim="R07"]').textContent(), /7 coordinates/);
      assert.match(await fallback.locator('[data-claim="R13"]').textContent(), /five equal maximal logits/);
      assert.ok(await fallback.locator('a[href="evidence/MANUSCRIPT_ERRATUM_2026-12-12.md"]').count() >= 1);
      await disabled.close();
    });

    await check('failed result fetch exposes fallback without an uncaught script error', async () => {
      const failedContext = await browser.newContext();
      const fallback = await failedContext.newPage();
      const errors = [];
      fallback.on('pageerror', error => errors.push(error.message));
      await fallback.route('**/demo/summary.json', route => route.fulfill({ status: 503, body: 'Simulated unavailable saved results' }));
      await fallback.goto(base.href);
      await fallback.locator('#load-error').waitFor({ state: 'visible' });
      assert.equal(await fallback.locator('#replay-status').textContent(), 'REPLAY UNAVAILABLE');
      assert.equal(await fallback.locator('#reveal').isDisabled(), true);
      assert.equal(await fallback.locator('#scenario').isDisabled(), true);
      await fallback.locator('#demonstration .results-details summary').click();
      assert.equal(await fallback.locator('#demonstration .results-details tbody').isVisible(), true);
      assert.deepEqual(errors, []);
      await failedContext.close();
    });

    await check('witness controls remain disabled until data arrives', async () => {
      const loadingContext = await browser.newContext();
      const loading = await loadingContext.newPage();
      let pendingRoute;
      await loading.route('**/demo/depth_witness_results.json', route => { pendingRoute = route; });
      await loading.goto(base.href);
      assert.equal(await loading.locator('#witness-arity').isDisabled(), true);
      assert.equal(await loading.locator('#witness-depth').isDisabled(), true);
      assert.match(await loading.locator('#witness-chart').textContent(), /changes 9 times.*bound is 8/);
      await pendingRoute.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(witnessExpected) });
      await loading.waitForFunction(() => !document.getElementById('witness-arity').disabled);
      await assertWitness(loading, 3, 2);
      await loadingContext.close();
    });

    await check('failed witness fetch retains static evidence and query replay', async () => {
      const failedContext = await browser.newContext();
      const fallback = await failedContext.newPage();
      const errors = [];
      fallback.on('pageerror', error => errors.push(error.message));
      await fallback.route('**/demo/depth_witness_results.json', route => route.fulfill({ status: 503, body: 'Simulated unavailable witness' }));
      await fallback.goto(base.href);
      await fallback.locator('#witness-error').waitFor({ state: 'visible' });
      assert.equal(await fallback.locator('#witness-arity').isDisabled(), true);
      assert.equal(await fallback.locator('#witness-depth').isDisabled(), true);
      assert.match(await fallback.locator('#witness-chart').textContent(), /changes 9 times.*bound is 8/);
      assert.equal(await fallback.getByRole('link', { name: 'Inspect the complete finite examples' }).isVisible(), true);
      await fallback.waitForFunction(() => !document.getElementById('scenario').disabled);
      await selectReveal(fallback, 3, 16);
      await assertValues(fallback, expected.results[3].passes[3]);
      assert.deepEqual(errors, []);
      await failedContext.close();
    });

    await check('relative paths work under the configured production subpath', async () => {
      const builtRoot = path.join(root, '.launch-build');
      const prefix = new URL(production.public_base_url).pathname;
      const mime = { '.html': 'text/html', '.css': 'text/css', '.js': 'text/javascript', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.pdf': 'application/pdf' };
      server = http.createServer(async (request, response) => {
        try {
          const pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
          if (!pathname.startsWith(prefix)) { response.writeHead(404); response.end(); return; }
          let target = path.resolve(builtRoot, pathname.slice(prefix.length));
          if (target !== builtRoot && !target.startsWith(`${builtRoot}${path.sep}`)) { response.writeHead(403); response.end(); return; }
          if ((await stat(target)).isDirectory()) target = path.join(target, 'index.html');
          const info = await stat(target);
          response.writeHead(200, { 'Content-Type': mime[path.extname(target)] || 'text/plain', 'Content-Length': info.size });
          createReadStream(target).pipe(response);
        } catch { response.writeHead(404); response.end(); }
      });
      await new Promise((resolve, reject) => { server.once('error', reject); server.listen(Number(process.env.LAUNCH_SUBPATH_PORT || 0), '127.0.0.1', resolve); });
      const url = `http://127.0.0.1:${server.address().port}${prefix}`;
      const nested = await context.newPage();
      const failed = [];
      nested.on('pageerror', error => failed.push(error.message));
      await loaded(nested, url);
      await selectReveal(nested, 3, 16);
      await assertValues(nested, expected.results[3].passes[3]);
      await assertWitness(nested, 3, 2);
      const hrefs = await nested.locator('a[href]').evaluateAll(elements => elements.map(element => element.getAttribute('href')).filter(href => !href.startsWith('#') && !href.startsWith('http')));
      for (const href of new Set(hrefs)) {
        const target = new URL(href, url);
        assert.ok(target.pathname.startsWith(prefix), href);
        const result = await context.request.get(target.href);
        assert.equal(result.status(), 200, `${href}: HTTP ${result.status()}`);
      }
      assert.deepEqual(failed, []);
      await nested.close();
      await new Promise(resolve => server.close(resolve));
      server = undefined;
      return { base_path: prefix, relative_links_checked: new Set(hrefs).size };
    });

    await check('normal preview has no console or page errors', async () => {
      assert.deepEqual(report.page_errors, []);
      assert.deepEqual(report.console_errors, []);
      assert.equal((await page.locator('#formal-verification-status').textContent()).trim(), 'RECHECKED PROOF SUBSET');
      assert.doesNotMatch(await page.locator('#formal-verification-detail').textContent(), /in progress|pending/i);
      assert.equal(await page.locator('a[href$="formal-subset.tar.gz"]').count(), 1);
    });
    await check('launch-page rendering makes no external requests', async () => {
      assert.deepEqual(report.external_requests, []);
    });
    await context.close();
    report.status = report.failures.length ? 'failed' : 'passed';
    await writeFile(path.join(output, 'results.json'), `${JSON.stringify(report, null, 2)}\n`);
    process.exitCode = report.failures.length ? 1 : 0;
  }
} finally {
  if (server) await new Promise(resolve => server.close(resolve));
  await browser.close();
}
