#!/usr/bin/env node
/** Browser checks for the local uniform-parity research demonstration. */
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
import {existsSync} from 'node:fs';
import {readFile, writeFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import {fullForward} from '../../demo/matrix-engine.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const preliminary = process.argv.includes('--preliminary');
const require = createRequire(import.meta.url);
const candidates = [process.env.PLAYWRIGHT_MODULE, 'playwright',
  path.join(process.env.HOME || '', '.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')].filter(Boolean);
let playwright;
for (const candidate of candidates) { try {playwright = require(candidate); break;} catch {} }
if (!playwright) throw new Error('Set PLAYWRIGHT_MODULE to an existing Playwright installation.');
const systemChrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE || (existsSync(systemChrome) ? systemChrome : undefined);
const browser = await playwright.chromium.launch({headless: true, ...(executablePath ? {executablePath} : {})});
const base = new URL(process.env.UNIFORM_DEMO_URL || 'http://127.0.0.1:8003/demo/');
const data = JSON.parse(await readFile(path.resolve(here, '../../experiments/demo_trace.json')));
const outputSuffix = preliminary ? '.preliminary' : '';
const report = {status: 'running', stage: preliminary ? 'interactive checks before linked documentation finalized' : 'final',
  checked_at: new Date().toISOString(), url: base.href, browser: browser.version(), checks: [], failures: [],
  page_errors: [], console_errors: [], external_requests: [], viewport_checks: []};
const formatted = value => `${value >= 0 ? '+' : '−'}${Math.abs(value).toFixed(9)}`;
const close = (actual, expected, tolerance=1e-12) => assert.ok(Math.abs(actual-expected) <= tolerance, `${actual} vs ${expected}`);

async function check(name, callback) {
  try {
    const result = await callback();
    report.checks.push({name, status: 'passed', ...(result ? {result} : {})});
    console.log(`PASS ${name}`);
  } catch (error) {
    report.checks.push({name, status: 'failed', error: error.message});
    report.failures.push({name, error: error.message});
    console.error(`FAIL ${name}: ${error.message}`);
  }
}
async function load(page) {
  const response = await page.goto(base.href);
  assert.equal(response.status(), 200);
  await page.waitForFunction(() => !document.getElementById('mask').disabled);
}
async function actualBits(page) {
  return await page.locator('#bits button').evaluateAll(buttons => buttons.map(button => Number(button.textContent)));
}
async function checkLive(page) {
  const bits = await actualBits(page);
  const mask = await page.locator('#mask').inputValue();
  const expected = fullForward(bits, data.architecture, mask);
  assert.equal(await page.locator('#live-length').textContent(), String(bits.length));
  assert.equal(await page.locator('#live-count').textContent(), String(expected.count));
  assert.equal(await page.locator('#live-expected').textContent(), expected.expectedOdd ? 'Odd' : 'Even');
  assert.equal(await page.locator('#live-score').textContent(), formatted(expected.score));
  assert.equal(await page.locator('#live-status').getAttribute('data-correct'), 'true');
  close(Number(await page.locator('#live-status').getAttribute('data-score')), expected.score);
  assert.equal(await page.locator('#add-bit').isDisabled(), bits.length === 12);
  assert.equal(await page.locator('#remove-bit').isDisabled(), bits.length === 0);
}

try {
  const context = await browser.newContext({viewport: {width: 1440, height: 1000}, deviceScaleFactor: 1});
  const page = await context.newPage();
  page.on('pageerror', error => report.page_errors.push(error.message));
  page.on('console', message => { if (message.type() === 'error') report.console_errors.push(message.text()); });
  page.on('request', request => { if (new URL(request.url()).origin !== base.origin) report.external_requests.push(request.url()); });
  await load(page);

  await check('initial live fixture matches recorded NumPy float64 score and scope labels', async () => {
    assert.deepEqual(await actualBits(page), data.small_fixture.input.bits);
    await checkLive(page);
    close(Number(await page.locator('#live-status').getAttribute('data-score')), data.small_fixture.score);
    assert.match(await page.locator('#input').textContent(), /separate JavaScript binary64 implementation/);
    assert.match(await page.locator('#execution').textContent(), /SAVED CPU RESULTS · FULL NETWORK/);
    assert.match(await page.locator('.hero .material').textContent(), /alternating parity feature and unbounded quadratic\/cubic values/);
  });

  await check('bit keyboard edits, add/remove bounds and both masks update the matrix result', async () => {
    const first = page.locator('#bits button').first();
    await first.focus(); await page.keyboard.press('Space');
    assert.equal(await first.getAttribute('aria-pressed'), 'false');
    assert.equal(await page.evaluate(() => document.activeElement.getAttribute('aria-label')), 'Input bit 1, value 0');
    await checkLive(page);
    for (let count=7; count>=0; count--) {
      await page.locator('#remove-bit').click();
      assert.equal(await page.locator('#bits button').count(), count);
      for (const mask of ['full', 'causal']) {await page.locator('#mask').selectOption(mask); await checkLive(page);}
    }
    assert.match(await page.locator('#bits').textContent(), /Empty bit input/);
    for (let count=1; count<=12; count++) {
      await page.locator('#add-bit').click();
      assert.equal(await page.locator('#bits button').count(), count);
      for (const mask of ['full', 'causal']) {await page.locator('#mask').selectOption(mask); await checkLive(page);}
    }
    return {lengths: '0 through 12', masks: ['full', 'causal'], keyboard_bit_flip: true};
  });

  await check('six chapter buttons set narration, selected chapter and time', async () => {
    const expected = [[0,'same tiny attention network'],[8,'matrices stay fixed'],[20,'all-length exact-real proof'],
      [31,'Float64 answers correctly'],[44,'positional numbers grow'],[55,'Inspect the proof']];
    for (const [second, phrase] of expected) {
      await page.locator(`[data-seek="${second}"]`).click();
      assert.equal(await page.locator('#tour-time').inputValue(), String(second));
      assert.equal(await page.locator('[data-seek][aria-current="step"]').count(), 1);
      assert.equal(await page.locator('[data-seek][aria-current="step"]').getAttribute('data-seek'), String(second));
      assert.ok((await page.locator('#narration').textContent()).includes(phrase));
      assert.equal(await page.locator('#play-tour').getAttribute('aria-pressed'), 'false');
    }
  });

  await check('tour range keyboard seeking and restart reset chapter and clock', async () => {
    await page.locator('#tour-time').focus(); await page.keyboard.press('End');
    assert.equal(await page.locator('#tour-clock').textContent(), '1:00 / 1:00');
    await page.keyboard.press('Home'); await page.keyboard.press('ArrowRight');
    assert.equal(await page.locator('#tour-time').inputValue(), '1');
    await page.locator('#reset-tour').click();
    assert.equal(await page.locator('#tour-clock').textContent(), '0:00 / 1:00');
    assert.equal(await page.locator('[aria-current="step"]').getAttribute('data-seek'), '0');
  });

  await check('tour plays, pauses and stops at sixty seconds', async () => {
    await page.locator('#play-tour').click();
    await page.waitForFunction(() => Number(document.getElementById('tour-time').value) >= 1);
    await page.locator('#play-tour').click();
    const paused = await page.locator('#tour-time').inputValue();
    await page.waitForTimeout(180);
    assert.equal(await page.locator('#tour-time').inputValue(), paused);
    await page.locator('#tour-time').focus(); await page.keyboard.press('End'); await page.keyboard.press('ArrowLeft');
    assert.equal(await page.locator('#tour-time').inputValue(), '59');
    await page.locator('#play-tour').click();
    await page.waitForFunction(() => document.getElementById('play-tour').getAttribute('aria-pressed') === 'false', undefined, {timeout: 4000});
    assert.equal(await page.locator('#tour-time').inputValue(), '60');
    assert.equal(await page.locator('#tour-clock').textContent(), '1:00 / 1:00');
    await page.locator('#reset-tour').click();
  });

  await check('all eight matrix displays retain the exact 112-slot architecture', async () => {
    const actual = await page.locator('#matrices pre').allTextContents();
    const expected = Object.values(data.architecture.matrices).flatMap(head => Object.values(head));
    assert.equal(actual.length, 8);
    actual.forEach((text, i) => assert.deepEqual((text.match(/-?\d+/g) || []).map(Number), expected[i].flat()));
    assert.equal(actual.flatMap(text => text.match(/-?\d+/g) || []).length, 112);
  });

  await check('saved float32/float64 scores, accessible charts and top-two table match the new trace', async () => {
    for (const row of data.uniform_cases) {
      const suffix = row.dtype === 'float64' ? '64' : '32';
      assert.equal(await page.locator(`#score${suffix}`).textContent(), formatted(row.score));
      assert.ok((await page.locator(`#maximum${suffix}`).textContent()).includes(`r = ${row.maximum_indices.map(j => (j+1).toLocaleString('en-US')).join(', ')}`));
      assert.equal(await page.locator(`#attention${suffix} svg`).getAttribute('role'), 'img');
      assert.match(await page.locator(`#attention${suffix} title`).textContent(), /target address 4097/);
    }
    const rows = await page.locator('#top-addresses tr').evaluateAll(elements => elements.map(row => [...row.children].map(cell => cell.textContent)));
    const expected = data.uniform_cases.flatMap(row => row.top_two_attention_addresses.map((point, rank) => ({dtype: row.dtype, point, rank: rank+1})));
    assert.equal(rows.length, 4);
    rows.forEach((row, i) => {
      const e=expected[i]; assert.deepEqual(row.slice(0,5), [e.dtype,String(e.rank),String(e.point.index),String(e.point.position_r),String(e.point.logit)]);
      close(Number(row[5]), e.point.weight, 5.1e-10);
    });
    assert.equal(await page.locator('#cubic-value').textContent(), '68,769,820,673');
  });

  await check('older RC4 results remain separately labeled with platform differences', async () => {
    const container = page.locator('#precision details');
    assert.match(await container.textContent(), /length- and target-dependent/);
    assert.match(await container.textContent(), /n = 8,192, k = 4,096/);
    const paragraphs = await page.locator('#rc4-comparison p').allTextContents();
    assert.equal(paragraphs.length, 2);
    paragraphs.forEach((text, i) => {
      assert.ok(text.includes(formatted(data.older_rc4_cases[i].score)));
      assert.ok(text.includes(data.older_rc4_cases[i].maximum_indices.join(', ')));
      assert.match(text, /Platform differences are observations/);
    });
  });

  await page.reload();
  await page.waitForFunction(() => !document.getElementById('mask').disabled);
  await page.emulateMedia({reducedMotion: 'reduce'});
  for (const viewport of [{width:1440,height:1000},{width:390,height:844},{width:320,height:700}]) {
    await check(`no overflow with expanded evidence at ${viewport.width}x${viewport.height}`, async () => {
      // Fresh viewport contexts avoid Chromium full-page tiling artifacts after resizing.
      const captureContext = await browser.newContext({viewport, deviceScaleFactor:1, reducedMotion:'reduce'});
      const capturePage = await captureContext.newPage();
      capturePage.on('pageerror', error => report.page_errors.push(error.message));
      capturePage.on('console', message => {if(message.type()==='error') report.console_errors.push(message.text());});
      capturePage.on('request', request => {if(new URL(request.url()).origin!==base.origin) report.external_requests.push(request.url());});
      await load(capturePage);
      await capturePage.locator('details').evaluateAll(elements => elements.forEach(element => {element.open=true;}));
      const widths = await capturePage.evaluate(() => ({client:document.documentElement.clientWidth,document:document.documentElement.scrollWidth,body:document.body.scrollWidth}));
      report.viewport_checks.push({...viewport,...widths});
      assert.ok(widths.document <= viewport.width && widths.body <= viewport.width, JSON.stringify(widths));
      await capturePage.locator('details').evaluateAll(elements => elements.forEach(element => {element.open=false;}));
      await capturePage.evaluate(() => {scrollTo(0,0); return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));});
      await capturePage.screenshot({path:path.join(here, `${viewport.width===1440?'desktop':viewport.width===390?'phone':'narrow-phone'}${outputSuffix}.png`),fullPage:true,animations:'disabled'});
      await captureContext.close();
    });
  }

  await check('reduced-motion chapter navigation leaves the heading below the sticky tour', async () => {
    await page.locator('[data-seek="20"]').click();
    const positions = await page.evaluate(() => ({section:document.getElementById('theorem').getBoundingClientRect().top,
      tour:document.querySelector('.tour-shell').getBoundingClientRect().bottom,scroll:getComputedStyle(document.documentElement).scrollBehavior}));
    assert.equal(positions.scroll, 'auto');
    assert.ok(positions.section >= positions.tour-1, JSON.stringify(positions));
    return positions;
  });

  await check('unavailable JSON leaves explicit fallback and disabled numerical controls', async () => {
    const failed = await browser.newContext({viewport:{width:390,height:844}});
    const fallback = await failed.newPage(); const errors=[];
    fallback.on('pageerror', error=>errors.push(error.message));
    await fallback.route('**/experiments/demo_trace.json', route=>route.fulfill({status:503,body:'Simulated unavailable trace'}));
    await fallback.goto(base.href);
    await fallback.locator('#load-error').waitFor({state:'visible'});
    for (const id of ['play-tour','reset-tour','tour-time','mask','add-bit','remove-bit']) assert.equal(await fallback.locator(`#${id}`).isDisabled(),true);
    assert.match(await fallback.locator('#live-status').textContent(),/Live computation unavailable/);
    assert.equal(await fallback.locator('#theorem h2').isVisible(),true);
    assert.deepEqual(errors,[]);
    await failed.close();
  });

  await check('JavaScript-disabled page preserves theorem, assumptions and evidence links', async () => {
    const disabled = await browser.newContext({javaScriptEnabled:false}); const fallback=await disabled.newPage();
    await fallback.goto(base.href);
    assert.equal(await fallback.locator('noscript .error').isVisible(),true);
    assert.equal(await fallback.locator('#theorem h2').isVisible(),true);
    assert.equal(await fallback.locator('#play-tour').isDisabled(),true);
    assert.equal(await fallback.locator('#mask').isDisabled(),true);
    assert.equal(await fallback.locator('a[href="../docs/STATEMENT_AND_SCOPE.md"]').count(),3);
    await disabled.close();
  });

  if (!preliminary) {
    await check('all local evidence links resolve as files or section targets', async () => {
      const targets=await page.locator('a[href]').evaluateAll(elements=>elements.map(element=>element.getAttribute('href')));
      const verified=[];
      for (const target of new Set(targets)) {
        const url=new URL(target,base);
        if(url.origin!==base.origin) continue;
        if(url.pathname===base.pathname&&url.hash) assert.equal(await page.locator(`[id="${url.hash.slice(1)}"]`).count(),1,target);
        else {const response=await context.request.get(url.href);assert.equal(response.status(),200,`${target}: HTTP ${response.status()}`);assert.ok((await response.body()).length>0);}
        verified.push(target);
      }
      return verified;
    });
  }
  await check('normal page has no browser errors or external requests', async () => {
    assert.deepEqual(report.page_errors,[]);assert.deepEqual(report.console_errors,[]);assert.deepEqual(report.external_requests,[]);
  });
  await context.close();
  report.status=report.failures.length?'failed':'passed';
} catch(error) {
  report.status='failed';report.failures.push({name:'uncaught test setup failure',error:error.message});
} finally {
  await writeFile(path.join(here,`browser-results${outputSuffix}.json`),`${JSON.stringify(report,null,2)}\n`);
  await browser.close();
  process.exitCode=report.failures.length?1:0;
}
