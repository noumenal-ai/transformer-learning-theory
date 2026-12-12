#!/usr/bin/env node
/** Browser checks for the static launch release. No deployment or model calls. */
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { existsSync, createReadStream } from 'node:fs';
import { readFile, writeFile, mkdir, stat } from 'node:fs/promises';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const output = path.join(root, 'launch/evidence/browser-checks');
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
const base = new URL(process.env.LAUNCH_PREVIEW_URL || 'http://127.0.0.1:8000/');
const expected = JSON.parse(await readFile(path.join(root, 'launch/demo/summary.json'), 'utf8'));
const report = { status: 'running', browser: await browser.version(), viewport_checks: [], checks: [], failures: [], console_errors: [], page_errors: [], external_requests: [] };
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

try {
  if (process.argv.includes('--render-social')) {
    const page = await browser.newPage({ viewport: { width: 1200, height: 630 }, deviceScaleFactor: 1 });
    await page.setContent(await readFile(path.join(output, 'social-preview-source.html'), 'utf8'));
    await page.screenshot({ path: path.join(root, 'launch/site/social-preview.png') });
    console.log('Rendered launch/site/social-preview.png');
  } else {
    const context = await browser.newContext({ viewport: { width: 1440, height: 1000 }, deviceScaleFactor: 1 });
    const page = await context.newPage();
    page.on('pageerror', error => report.page_errors.push(error.message));
    page.on('console', message => { if (message.type() === 'error') report.console_errors.push(message.text()); });
    page.on('request', request => { if (new URL(request.url()).origin !== base.origin) report.external_requests.push(request.url()); });
    await loaded(page);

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

    for (const viewport of [{ width: 1440, height: 1000 }, { width: 390, height: 844 }, { width: 320, height: 700 }]) {
      await check(`no horizontal overflow at ${viewport.width}x${viewport.height}`, async () => {
        await page.setViewportSize(viewport);
        await selectReveal(page, 3, 16);
        await page.locator('.results-details').evaluate(element => { element.open = true; });
        const widths = await page.evaluate(() => ({ client: document.documentElement.clientWidth, document: document.documentElement.scrollWidth, body: document.body.scrollWidth }));
        report.viewport_checks.push({ ...viewport, ...widths });
        assert.ok(widths.document <= viewport.width && widths.body <= viewport.width, JSON.stringify(widths));
        await page.locator('.results-details').evaluate(element => { element.open = false; });
        await page.evaluate(() => window.scrollTo(0, 0));
        if (viewport.width !== 320) await page.screenshot({ path: path.join(output, viewport.width === 1440 ? 'desktop.png' : 'phone.png'), fullPage: true, animations: 'disabled' });
        else await page.screenshot({ path: path.join(output, 'narrow-phone.png'), fullPage: true, animations: 'disabled' });
      });
    }

    await check('reduced-motion preference disables chart animation and smooth scrolling', async () => {
      await page.emulateMedia({ reducedMotion: 'reduce' });
      await selectReveal(page, 3);
      const styles = await page.evaluate(() => ({ scroll: getComputedStyle(document.documentElement).scrollBehavior, points: [...document.querySelectorAll('.result-point')].map(element => getComputedStyle(element).animationName) }));
      assert.equal(styles.scroll, 'auto');
      assert.ok(styles.points.length === 4 && styles.points.every(name => name === 'none'));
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
      await fallback.locator('.results-details summary').click();
      assert.equal(await fallback.locator('tbody tr').count(), 5);
      assert.equal(await fallback.locator('tbody').isVisible(), true);
      const tableRows = await fallback.locator('tbody tr').evaluateAll(rows => rows.map(row => [...row.querySelectorAll('td')].map(cell => Number(cell.textContent))));
      assert.deepEqual(tableRows, expected.results.map(condition => condition.longest_links));
      assert.equal(await fallback.getByRole('link', { name: 'Read the preserved article' }).isVisible(), true);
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
      await fallback.locator('.results-details summary').click();
      assert.equal(await fallback.locator('tbody').isVisible(), true);
      assert.deepEqual(errors, []);
      await failedContext.close();
    });

    await check('relative paths work under /review-candidate/', async () => {
      const builtRoot = path.join(root, '.launch-build');
      const prefix = '/review-candidate/';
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
      await new Promise((resolve, reject) => { server.once('error', reject); server.listen(Number(process.env.LAUNCH_SUBPATH_PORT || 8001), '127.0.0.1', resolve); });
      const url = `http://127.0.0.1:${server.address().port}${prefix}`;
      const nested = await context.newPage();
      const failed = [];
      nested.on('pageerror', error => failed.push(error.message));
      await loaded(nested, url);
      await selectReveal(nested, 3, 16);
      await assertValues(nested, expected.results[3].passes[3]);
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
