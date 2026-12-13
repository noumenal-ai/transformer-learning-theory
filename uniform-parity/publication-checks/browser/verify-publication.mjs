#!/usr/bin/env node
/** Publication-only regression checks; historical research receipts stay intact. */
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {createRequire} from 'node:module';
import {existsSync} from 'node:fs';
import {readFile, writeFile} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {execFileSync} from 'node:child_process';

const here=path.dirname(fileURLToPath(import.meta.url));
const supplement=path.resolve(here,'../..');
const publicBase='https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/';
assert.ok(process.env.UNIFORM_PUBLICATION_BASE_URL, 'Set UNIFORM_PUBLICATION_BASE_URL to the prepared publication preview.');
const base=new URL(process.env.UNIFORM_PUBLICATION_BASE_URL);
const expectedArchives={
  'Noumenal_Uniform_Parity_Minimal_Proof.zip':process.env.EXPECTED_MINIMAL_SHA256,
  'Noumenal_Uniform_Research_Supplement.zip':process.env.EXPECTED_COMPLETE_SHA256,
};
for(const [name,hash] of Object.entries(expectedArchives)) assert.match(hash||'',/^[0-9a-f]{64}$/,`Full reviewed hash required: ${name}`);
const require=createRequire(import.meta.url);
let playwright;
for(const candidate of [process.env.PLAYWRIGHT_MODULE,'playwright',path.join(process.env.HOME||'','.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')].filter(Boolean)) {
  try {playwright=require(candidate);break;} catch {}
}
if(!playwright) throw new Error('Use an installed Playwright module.');
const chrome='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const executablePath=process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE||(existsSync(chrome)?chrome:undefined);
const browser=await playwright.chromium.launch({headless:true,...(executablePath?{executablePath}:{})});
const data=JSON.parse(await readFile(path.join(supplement,'experiments/demo_trace.json')));
const report={status:'running',checked_at:new Date().toISOString(),preview_base:base.href,public_base:publicBase,
  browser:browser.version(),checks:[],failures:[],console_errors:[],page_errors:[],external_requests:[],viewports:[]};
const format=value=>`${value>=0?'+':'−'}${Math.abs(value).toFixed(9)}`;
const sha=value=>createHash('sha256').update(value).digest('hex');
async function check(name,callback){
  try {const result=await callback();report.checks.push({name,status:'passed',...(result?{result}:{})});console.log(`PASS ${name}`);}
  catch(error){report.checks.push({name,status:'failed',error:error.message});report.failures.push({name,error:error.message});console.error(`FAIL ${name}: ${error.message}`);}
}
function observe(page){
  page.on('console',message=>{if(message.type()==='error')report.console_errors.push(message.text());});
  page.on('pageerror',error=>report.page_errors.push(error.message));
  page.on('request',request=>{if(new URL(request.url()).origin!==base.origin)report.external_requests.push(request.url());});
}
async function load(page,relative=''){
  const response=await page.goto(new URL(relative,base).href);assert.equal(response.status(),200);
  if(relative==='demo/')await page.waitForFunction(()=>!document.getElementById('mask').disabled);
}
try {
  const context=await browser.newContext({viewport:{width:1440,height:1000},reducedMotion:'reduce'});
  const entry=await context.newPage();const demo=await context.newPage();observe(entry);observe(demo);
  await load(entry);await load(demo,'demo/');

  await check('research home exposes the uniform-parity demonstration entry',async()=>{
    const home=await context.newPage();observe(home);
    const response=await home.goto(new URL('../',base).href);assert.equal(response.status(),200);
    const entry=home.locator('#uniform-parity-entry');assert.equal(await entry.count(),1);
    const link=entry.locator('a');assert.equal(await link.getAttribute('href'),'uniform-parity/demo/');
    assert.equal(new URL(await link.getAttribute('href'),home.url()).href,new URL('demo/',base).href);
    await home.close();
  });

  await check('public entry and demo use canonical share metadata and the preserved figure',async()=>{
    for(const [page,suffix]of[[entry,''],[demo,'demo/']]){
      const canonical=publicBase+suffix;
      assert.equal(await page.locator('link[rel="canonical"]').getAttribute('href'),canonical);
      assert.equal(await page.locator('meta[property="og:url"]').getAttribute('content'),canonical);
      const image=publicBase+'evidence/received/uniform_numeric/uniform_precision_boundary.png';
      assert.equal(await page.locator('meta[property="og:image"]').getAttribute('content'),image);
      assert.equal(await page.locator('meta[name="twitter:image"]').getAttribute('content'),image);
      assert.equal(await page.locator('meta[property="og:image:width"]').getAttribute('content'),'2640');
      assert.equal(await page.locator('meta[property="og:image:height"]').getAttribute('content'),'1520');
      assert.equal(await page.locator('meta[name="twitter:card"]').getAttribute('content'),'summary_large_image');
      assert.match(await page.locator('meta[property="og:image:alt"]').getAttribute('content'),/Recorded full-network parity execution/);
    }
    const response=await context.request.get(new URL('evidence/received/uniform_numeric/uniform_precision_boundary.png',base).href);
    assert.equal(response.status(),200);const bytes=await response.body();
    assert.equal(bytes.readUInt32BE(16),2640);assert.equal(bytes.readUInt32BE(20),1520);
    assert.equal(sha(bytes),sha(await readFile(path.join(supplement,'evidence/received/uniform_numeric/uniform_precision_boundary.png'))));
    return {entry:publicBase,demo:publicBase+'demo/',image_sha256:sha(bytes)};
  });

  await check('publication labels preserve material assumptions and proof setup qualification',async()=>{
    for(const page of[entry,demo]){
      const text=await page.locator('body').textContent();
      assert.doesNotMatch(text,/LOCAL RESEARCH SUPPLEMENT|FOR REVIEW|Unpublished research supplement/);
      assert.match(text,/alternating parity feature and unbounded quadratic\/cubic values/);
      assert.match(text,/Historical priority remains unresolved/);
    }
    assert.match(await entry.locator('body').textContent(),/successful cold-network dependency setup is not claimed/);
    assert.match(await entry.locator('body').textContent(),/not an archive of the current deployment/);
    assert.match(await demo.locator('#run-provenance').textContent(),/Local CPU run/);
    assert.match(await demo.locator('#input').textContent(),/separate JavaScript binary64 implementation/);
    assert.match(await demo.locator('#execution').textContent(),/SAVED CPU RESULTS · FULL NETWORK/);
  });

  await check('both downloads have the exact reviewed archive hashes',async()=>{
    const verified=[];
    for(const[name,expected]of Object.entries(expectedArchives)){
      const relative=`downloads/${name}`;const response=await context.request.get(new URL(relative,base).href);
      assert.equal(response.status(),200,relative);const bytes=await response.body();assert.equal(sha(bytes),expected,relative);
      assert.ok(bytes.subarray(0,2).equals(Buffer.from('PK')));
      assert.equal(await entry.locator(`a[href="${relative}"]`).count(),1);
      verified.push({path:relative,bytes:bytes.length,sha256:sha(bytes)});
    }
    const text=await entry.locator('.entry-downloads').textContent();assert.match(text,/reviewed source snapshot/i);assert.match(text,/17bf29d/);
    return verified;
  });

  await check('all entry and demo local links resolve under the company project path',async()=>{
    const verified=[];
    for(const page of[entry,demo]){
      const hrefs=await page.locator('a[href]').evaluateAll(elements=>elements.map(element=>element.getAttribute('href')));
      for(const href of new Set(hrefs)){
        const url=new URL(href,page.url());if(url.origin!==base.origin)continue;
        if(url.pathname===new URL(page.url()).pathname&&url.hash)assert.equal(await page.locator(`[id="${url.hash.slice(1)}"]`).count(),1,href);
        else{const response=await context.request.get(url.href);assert.equal(response.status(),200,href);assert.ok((await response.body()).length>0);}
        verified.push(url.pathname+url.hash);
      }
    }
    return [...new Set(verified)];
  });

  await check('live browser fixture, bit interaction and tour remain functional',async()=>{
    assert.equal(await demo.locator('#live-score').textContent(),format(data.small_fixture.score));
    await demo.locator('#bits button').first().click();assert.equal(await demo.locator('#live-count').textContent(),'3');
    assert.equal(await demo.locator('#live-status').getAttribute('data-correct'),'true');
    await demo.locator('#mask').selectOption('causal');assert.equal(await demo.locator('#live-status').getAttribute('data-correct'),'true');
    await demo.locator('[data-seek="31"]').click();assert.equal(await demo.locator('#tour-time').inputValue(),'31');
    assert.match(await demo.locator('#narration').textContent(),/recorded|replay/i);
    await demo.locator('#reset-tour').click();assert.equal(await demo.locator('#tour-time').inputValue(),'0');
  });

  await check('recorded new and older results retain exact reviewed values',async()=>{
    for(const row of data.uniform_cases){const suffix=row.dtype==='float64'?'64':'32';assert.equal(await demo.locator(`#score${suffix}`).textContent(),format(row.score));
      assert.ok((await demo.locator(`#maximum${suffix}`).textContent()).includes((row.maximum_indices[0]+1).toLocaleString('en-US')));}
    for(const row of data.older_rc4_cases)assert.ok((await demo.locator('#rc4-comparison').textContent()).includes(format(row.score)));
  });

  for(const viewport of[{width:1440,height:1000},{width:390,height:844},{width:320,height:700}]){
    await check(`entry and demo layout at ${viewport.width}x${viewport.height}`,async()=>{
      for(const[relative,label]of[['','entry'],['demo/','demo']]){
        const fresh=await browser.newContext({viewport,reducedMotion:'reduce',deviceScaleFactor:1});const page=await fresh.newPage();observe(page);await load(page,relative);
        await page.locator('details').evaluateAll(elements=>elements.forEach(element=>{element.open=true;}));
        const widths=await page.evaluate(()=>({document:document.documentElement.scrollWidth,body:document.body.scrollWidth}));
        assert.ok(widths.document<=viewport.width&&widths.body<=viewport.width,JSON.stringify(widths));report.viewports.push({page:label,...viewport,...widths});
        await page.locator('details').evaluateAll(elements=>elements.forEach(element=>{element.open=false;}));
        await page.evaluate(()=>{scrollTo(0,0);return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));});
        await page.screenshot({path:path.join(here,`${label}-${viewport.width}.png`),fullPage:true,animations:'disabled'});await fresh.close();
      }
    });
  }

  await check('failed trace fetch retains public-facing fallback',async()=>{
    const failed=await browser.newContext();const page=await failed.newPage();const errors=[];page.on('pageerror',error=>errors.push(error.message));
    await page.route('**/experiments/demo_trace.json',route=>route.fulfill({status:503,body:'Simulated unavailable trace'}));
    await page.goto(new URL('demo/',base).href);await page.locator('#load-error').waitFor({state:'visible'});
    assert.match(await page.locator('#load-error').textContent(),/Reload this page/);assert.equal(await page.locator('#mask').isDisabled(),true);assert.deepEqual(errors,[]);await failed.close();
  });

  await check('reviewed programs, styles and numerical payload remain byte-identical',async()=>{
    const files=['demo/demo.mjs','demo/matrix-engine.mjs','demo/style.css','experiments/demo_trace.json'];
    const verified=[];
    for(const relative of files){const file=path.join(supplement,relative);const old=execFileSync('git',['show',`17bf29d:research/uniform-parity/${relative}`],{cwd:supplement});
      assert.deepEqual(await readFile(file),old);verified.push({path:relative,sha256:sha(old)});}
    return verified;
  });

  await check('normal publication preview has no browser errors or external requests',async()=>{
    assert.deepEqual(report.console_errors,[]);assert.deepEqual(report.page_errors,[]);assert.deepEqual(report.external_requests,[]);
  });
  await context.close();report.status=report.failures.length?'failed':'passed';
}catch(error){report.status='failed';report.failures.push({name:'setup',error:error.message});}
finally{await writeFile(path.join(here,'results.json'),JSON.stringify(report,null,2)+'\n');await browser.close();process.exitCode=report.failures.length?1:0;}
