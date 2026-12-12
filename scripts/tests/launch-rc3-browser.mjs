#!/usr/bin/env node
/** Bounded editorial and production-metadata checks; no scientific reruns. */
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync } from 'node:fs';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const output = path.join(root, 'launch/evidence/rc3-checks');
await mkdir(output, { recursive: true });
const config = JSON.parse(await readFile(path.join(root, 'launch/site/release-config.json'), 'utf8'));
const prefix = new URL(config.public_base_url).pathname;
const require = createRequire(import.meta.url);
let playwright;
for (const candidate of [process.env.PLAYWRIGHT_MODULE, 'playwright', path.join(process.env.HOME || '', '.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')].filter(Boolean)) {
  try { playwright = require(candidate); break; } catch {}
}
if (!playwright) throw new Error('Playwright unavailable; set PLAYWRIGHT_MODULE to an installed module.');
const chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE || (existsSync(chrome) ? chrome : undefined);
const report = { status: 'running', scope: 'RC3 editorial metadata, production subpath and controls smoke; no science generators run', production: config, checks: [], console_errors: [], page_errors: [], external_requests: [] };
const server = spawn('python3', ['scripts/preview-launch.py', '--port', '0', '--base-path', prefix], { cwd: root, stdio: ['ignore', 'pipe', 'pipe'] });
let serverLog = '';
server.stderr.on('data', data => { serverLog += data; });
let browser;
try {
  const local = await new Promise((resolve, reject) => {
    let buffer = '';
    const timeout = setTimeout(() => reject(new Error('Preview server did not start')), 10000);
    server.once('error', error => { clearTimeout(timeout); reject(error); });
    server.once('exit', code => { clearTimeout(timeout); reject(new Error(`Preview exited ${code}: ${serverLog}`)); });
    server.stdout.on('data', data => {
      buffer += data;
      const match = buffer.match(/Local preview: (http:\/\/[^\s]+)/);
      if (match) { clearTimeout(timeout); resolve(new URL(match[1])); }
    });
  });
  browser = await playwright.chromium.launch({ headless: true, ...(executablePath ? { executablePath } : {}) });
  report.browser = await browser.version();
  report.local_url = local.href;
  const context = await browser.newContext({ viewport: { width: 1440, height: 1000 }, deviceScaleFactor: 1 });
  const page = await context.newPage();
  page.on('console', message => { if (message.type() === 'error') report.console_errors.push(message.text()); });
  page.on('pageerror', error => report.page_errors.push(error.message));
  page.on('request', request => { if (new URL(request.url()).origin !== local.origin) report.external_requests.push(request.url()); });
  const response = await page.goto(local.href);
  assert.equal(response.status(), 200);
  const html = await response.text();
  report.page_sha256 = createHash('sha256').update(html).digest('hex');
  await page.waitForFunction(() => !document.getElementById('scenario').disabled && !document.getElementById('witness-arity').disabled);
  async function check(name, fn) {
    const result = await fn();
    report.checks.push({ name, status: 'passed', ...(result ? { result } : {}) });
    console.log(`PASS ${name}`);
  }
  await check('production metadata, date and manuscript status', async () => {
    const canonical = await page.locator('link[rel="canonical"]').getAttribute('href');
    const metadata = await page.locator('meta[property],meta[name]').evaluateAll(nodes => Object.fromEntries(nodes.map(node => [node.getAttribute('property') || node.getAttribute('name'), node.getAttribute('content')])));
    assert.equal(canonical, config.public_base_url);
    const image = `${config.public_base_url}social-preview.png`;
    const alt = 'What can thinking build? Transformer Learning Theory and Presentation and Query - Noumenal research.';
    for (const [key, value] of Object.entries({ 'og:url': config.public_base_url, 'og:image': image, 'twitter:image': image, 'og:image:width': '1200', 'og:image:height': '630', 'og:image:type': 'image/png', 'og:image:alt': alt, 'twitter:image:alt': alt, 'twitter:card': 'summary_large_image' })) assert.equal(metadata[key], value, key);
    assert.equal(await page.title(), 'What Can Thinking Build? | Noumenal');
    const eyebrow = await page.locator('.hero .eyebrow').textContent();
    assert.match(eyebrow, /RESEARCH DRAFT/);
    assert.match(eyebrow, /PUBLIC RELEASE/);
    const date = new Date(`${config.release_date}T00:00:00Z`);
    const renderedDate = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' }).format(date).toUpperCase();
    assert.ok(eyebrow.includes(renderedDate));
    assert.ok((await page.locator('footer').textContent()).includes('Research draft · Selected proof subset rechecked · Evidence and scope available.'));
    assert.doesNotMatch(html, /LOCAL RC2|Publication pending review|\{\{/);
    return { canonical, metadata, rendered_date: renderedDate };
  });
  await check('precise witness sentence and verified scope remain visible', async () => {
    const sentence = 'The witness composes specifically chosen layers into an iterated tent function; a threshold reads out a binary route.';
    assert.ok((await page.locator('main').textContent()).includes(sentence));
    assert.doesNotMatch(html, /Composing those layers produces an iterated tent function/);
    assert.equal((await page.locator('#formal-verification-status').textContent()).trim(), 'RECHECKED PROOF SUBSET');
    return { sentence };
  });
  await check('existing witness and recorded query controls smoke', async () => {
    await page.locator('#witness-arity').selectOption('2');
    await page.locator('#witness-depth').selectOption('3');
    assert.equal((await page.locator('#witness-changes').textContent()).trim(), '8');
    assert.equal((await page.locator('#witness-bound').textContent()).trim(), '≤ 7');
    await page.locator('#witness-arity').selectOption('3');
    await page.locator('#witness-depth').selectOption('2');
    await page.locator('#scenario').selectOption('0');
    await page.locator('#reveal').click();
    assert.equal((await page.locator('#reach').textContent()).trim(), '5');
    await page.locator('#scenario').selectOption('3');
    await page.locator('input[name="prediction"][value="16"]').check();
    await page.locator('#reveal').click();
    for (const [id, value] of Object.entries({ reach: '16', answers: '392', slots: '363' })) assert.equal((await page.locator(`#${id}`).textContent()).trim(), value);
    await page.locator('#previous').click();
    assert.equal((await page.locator('#reach').textContent()).trim(), '8');
    await page.locator('#next').click();
    assert.equal((await page.locator('#reach').textContent()).trim(), '16');
  });
  await check('local links and social image resolve at production subpath', async () => {
    const hrefs = await page.locator('a[href]').evaluateAll(nodes => nodes.map(node => node.getAttribute('href')));
    const checked = [];
    for (const href of new Set([...hrefs, 'social-preview.png'])) {
      const target = new URL(href, local);
      if (target.origin !== local.origin || href.startsWith('#')) continue;
      assert.ok(target.pathname.startsWith(prefix), href);
      assert.equal((await context.request.get(target.href)).status(), 200, href);
      checked.push(href);
    }
    assert.ok(checked.includes('formal-subset.tar.gz'));
    return { base_path: prefix, targets: checked };
  });
  // Honor the page's reduced-motion mode while capturing full-page images.
  // This prevents smooth scrolling from racing the screenshot's tiled capture.
  await page.emulateMedia({ reducedMotion: 'reduce' });
  for (const viewport of [{ width: 1440, height: 1000 }, { width: 390, height: 844 }, { width: 320, height: 700 }]) {
    await check(`layout at ${viewport.width}x${viewport.height}`, async () => {
      await page.setViewportSize(viewport);
      const sizes = await page.evaluate(() => ({ document: document.documentElement.scrollWidth, body: document.body.scrollWidth }));
      assert.ok(sizes.document <= viewport.width && sizes.body <= viewport.width, JSON.stringify(sizes));
      await page.evaluate(() => window.scrollTo(0, 0));
      if (viewport.width !== 320) await page.screenshot({ path: path.join(output, viewport.width === 1440 ? 'desktop.png' : 'phone.png'), fullPage: true, animations: 'disabled' });
      return { ...viewport, ...sizes };
    });
  }
  await check('no browser errors or external page requests', async () => {
    assert.deepEqual(report.console_errors, []);
    assert.deepEqual(report.page_errors, []);
    assert.deepEqual(report.external_requests, []);
  });
  report.status = 'passed';
  await context.close();
} catch (error) {
  report.status = 'failed';
  report.failure = error.stack;
  process.exitCode = 1;
  console.error(error.stack);
} finally {
  report.checked_at = new Date().toISOString();
  await writeFile(path.join(output, 'metadata-after.json'), `${JSON.stringify(report, null, 2)}\n`);
  if (browser) await browser.close();
  server.kill('SIGTERM');
}
