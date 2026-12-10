#!/bin/bash
cd "$HOME/Documents/AI-Workspace/local-web/live-bahn-p0901-integration/app" && \
NODE_PATH="$HOME/.local/live-bahn-perf/node_modules" \
LB_PERF_PHASE=baseline \
node <<'JS'
(async function main() {
'use strict';

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const cp = require('node:child_process');
const crypto = require('node:crypto');
const { URL: NodeURL } = require('node:url');
const { chromium } = require('playwright-core');

const DEV_URL = 'http://127.0.0.1:18865/';
const ORIGIN = new NodeURL(DEV_URL).origin;
const CYCLES = 20;
const SETTLE = 2000;
const SAMPLE = 1500;
const COOLDOWN = 35000;
const PHASE = process.env.LB_PERF_PHASE || 'baseline';

const views = [
  ['City', 'view-city'],
  ['Studio', 'view-studio'],
  ['LED', 'view-led'],
  ['SVG', 'view-schematic']
];

const sleep = ms =>
  new Promise(resolve => setTimeout(resolve, ms));

function cmd(bin,args) {
  try {
    return cp.execFileSync(bin,args,{
      encoding:'utf8',
      timeout:5000,
      stdio:['ignore','pipe','ignore']
    }).trim();
  } catch {
    return null;
  }
}

function round(n,d=2) {
  return Number.isFinite(n)
    ? Number(n.toFixed(d))
    : null;
}

function diff(a,b) {
  return Number.isFinite(a) && Number.isFinite(b)
    ? round(a-b)
    : null;
}

function mib(n) {
  return Number.isFinite(n)
    ? round(n/1048576)
    : null;
}

function stats(values) {
  const a=values.filter(Number.isFinite)
    .sort((x,y)=>x-y);

  if(!a.length) return null;

  return {
    count:a.length,
    min:round(a[0]),
    median:round(
      (a[Math.floor((a.length-1)/2)]+
       a[Math.ceil((a.length-1)/2)])/2
    ),
    p95:round(a[Math.ceil(a.length*.95)-1]),
    max:round(a.at(-1))
  };
}

function fileHash(rel) {
  try {
    return crypto.createHash('sha256')
      .update(fs.readFileSync(rel))
      .digest('hex');
  } catch {
    return null;
  }
}

const report={
  test:'LIVE-BAHN-TURBO-01',
  protocol:'baseline-v2.2',
  issue:'wink2003/live-bahn#2',
  phase:PHASE,
  started_at:new Date().toISOString(),
  status:'RUNNING',
  config:{
    url:DEV_URL,
    cycles:CYCLES,
    settle_ms:SETTLE,
    sample_ms:SAMPLE,
    cooldown_ms:COOLDOWN,
    viewport:[1440,900],
    headless:false,
    interaction:'visible_quick_layer_buttons'
  },
  host:{
    model:cmd('sysctl',['-n','hw.model']),
    architecture:os.arch(),
    os:os.release(),
    node:process.version,
    ram_mib:mib(os.totalmem()),
    cpu_count:os.cpus().length
  },
  git:{
    head:cmd('git',['rev-parse','HEAD']),
    branch:cmd('git',['branch','--show-current']),
    status:cmd('git',['status','--short'])
  },
  source_hashes:Object.fromEntries([
    'scripts/native_live.py',
    'scripts/native_live.js',
    'scripts/native_live_ui.html',
    'scripts/native_live_ui.css',
    'scripts/native_live_ui.js',
    'scripts/city_map.js',
    'scripts/led_board.js',
    'scripts/station_board.js',
    'studio-assets/studio_view.mjs'
  ].map(p=>[p,fileHash(p)])),
  listener:cmd('/usr/sbin/lsof',[
    '-nP','-iTCP:18865','-sTCP:LISTEN'
  ]),
  navigation:{},
  samples:[],
  errors:[]
};

const stamp=new Date().toISOString()
  .replace(/[:.]/g,'-');

const output=path.join(
  os.homedir(),
  'Desktop',
  `LIVE-BAHN-TURBO-${PHASE}-${stamp}.json`
);

function save() {
  const tmp=output+'.tmp';

  fs.writeFileSync(
    tmp,
    JSON.stringify(report,null,2),
    {mode:0o600}
  );

  fs.renameSync(tmp,output);
}

function processMetrics(rootPid) {
  const raw=cmd('/bin/ps',[
    '-axo','pid=,ppid=,rss=,%cpu=,command='
  ]);

  if(!raw||!rootPid) return null;

  const rows=raw.split('\n').flatMap(line=>{
    const m=line.match(
      /^\s*(\d+)\s+(\d+)\s+(\d+)\s+([\d.]+)\s+(.*)$/
    );

    return m?[{
      pid:Number(m[1]),
      ppid:Number(m[2]),
      rss:Number(m[3]),
      cpu:Number(m[4]),
      command:m[5]
    }]:[];
  });

  if(!rows.some(p=>p.pid===rootPid))
    return null;

  const ids=new Set([rootPid]);
  let changed=true;

  while(changed) {
    changed=false;

    for(const p of rows) {
      if(ids.has(p.ppid)&&!ids.has(p.pid)) {
        ids.add(p.pid);
        changed=true;
      }
    }
  }

  const owned=rows.filter(p=>ids.has(p.pid));

  const gpu=owned.filter(p=>
    p.command.includes('--type=gpu-process')
  );

  const renderers=owned.filter(p=>
    p.command.includes('--type=renderer')
  );

  const sum=(a,k)=>
    a.reduce((s,p)=>s+p[k],0);

  return {
    process_count:owned.length,
    rss_mib:round(sum(owned,'rss')/1024),
    cpu_percent:round(sum(owned,'cpu')),
    gpu_rss_mib:gpu.length
      ? round(sum(gpu,'rss')/1024)
      : null,
    gpu_cpu_percent:gpu.length
      ? round(sum(gpu,'cpu'))
      : null,
    renderer_rss_mib:renderers.length
      ? round(sum(renderers,'rss')/1024)
      : null,
    renderer_count:renderers.length
  };
}

let browser;
let server;
let page;
let cdp;
let rootPid=null;
let stopping=false;
let pageErrors=0;

const totals=Object.create(null);
const pending=new Map();

const snapshot=()=>
  JSON.parse(JSON.stringify(totals));

function delta(a,b) {
  const out={};

  for(const k of Object.keys(b)) {
    out[k]={};

    for(const field of Object.keys(b[k])) {
      out[k][field]=
        b[k][field]-(a[k]?.[field]||0);
    }
  }

  return out;
}

async function cleanup() {
  if(browser)
    await browser.close().catch(()=>{});

  if(server)
    await server.close().catch(()=>{});
}

process.once('SIGINT',async()=>{
  stopping=true;
  report.status='INTERRUPTED';
  report.finished_at=new Date().toISOString();
  report.network=snapshot();

  try{save()}catch{}

  console.log('\nINTERRUPTED');
  console.log('REPORT:',output);

  await cleanup();
  process.exit(130);
});

function assertLocal() {
  if(new NodeURL(page.url()).origin!==ORIGIN)
    throw Error('Unexpected non-local navigation');
}

async function diagnostics() {
  if(!page||page.isClosed()) return null;

  try {
    return await page.evaluate(()=>{
      const describe=el=>{
        const r=el.getBoundingClientRect();

        return {
          id:el.id,
          target:el.dataset.viewTarget||null,
          pressed:el.getAttribute('aria-pressed'),
          hidden:el.hidden,
          visible:r.width>0&&r.height>0,
          display:getComputedStyle(el).display
        };
      };

      return {
        pathname:location.pathname,
        visibility:document.visibilityState,
        main_mode:document.querySelector('main')
          ?.className||null,
        panel_open:document.querySelector(
          '#panel-toggle'
        )?.getAttribute('aria-expanded'),
        quick_buttons:[...document.querySelectorAll(
          '#quick-layer-options [data-view-target]'
        )].map(describe),
        internal_buttons:[...document.querySelectorAll(
          'button[id^="view-"]'
        )].map(describe),
        has_live_engine:!!window.liveTest,
        has_studio:!!window.studioTest,
        has_led:!!window.ledBoardTest
      };
    });
  } catch {
    return null;
  }
}

try {
  save();

  console.log('\n=== LIVE BAHN TURBO v2.2 ===');
  console.log('DEV:',DEV_URL);
  console.log('Git:',report.git.head);
  console.log('Report:',output);

  const executable=chromium.executablePath();

  if(!fs.existsSync(executable))
    throw Error('Chromium executable missing');

  server=await chromium.launchServer({
    executablePath:executable,
    headless:false,
    timeout:30000,
    handleSIGINT:false
  });

  rootPid=server.process().pid;

  browser=await chromium.connect(
    server.wsEndpoint(),
    {timeout:30000}
  );

  report.browser={
    version:browser.version(),
    playwright:require(
      'playwright-core/package.json'
    ).version,
    root_pid:rootPid
  };

  const context=await browser.newContext({
    viewport:{width:1440,height:900},
    deviceScaleFactor:1
  });

  await context.addInitScript(()=>{
    const originalRAF=
      window.requestAnimationFrame.bind(window);

    window.__turbo={
      raf:0,
      longtasks:0,
      longtask_ms:0,
      webgl_created:0,
      webgl_lost:0,
      webgl_restored:0
    };

    window.__turboProbeRAF=originalRAF;

    window.requestAnimationFrame=function(cb) {
      return originalRAF(ts=>{
        window.__turbo.raf++;
        cb(ts);
      });
    };

    const seen=new WeakSet();

    const originalGetContext=
      HTMLCanvasElement.prototype.getContext;

    HTMLCanvasElement.prototype.getContext=
      function(type,...args) {
        const ctx=originalGetContext.call(
          this,type,...args
        );

        if(ctx&&
           /^(webgl2?|experimental-webgl)$/
             .test(String(type))&&
           !seen.has(ctx)) {

          seen.add(ctx);
          window.__turbo.webgl_created++;

          this.addEventListener(
            'webglcontextlost',
            ()=>window.__turbo.webgl_lost++
          );

          this.addEventListener(
            'webglcontextrestored',
            ()=>window.__turbo.webgl_restored++
          );
        }

        return ctx;
      };

    try {
      new PerformanceObserver(list=>{
        for(const e of list.getEntries()) {
          window.__turbo.longtasks++;
          window.__turbo.longtask_ms+=e.duration;
        }
      }).observe({entryTypes:['longtask']});
    } catch {}
  });

  page=await context.newPage();

  cdp=await context.newCDPSession(page);

  await cdp.send('Performance.enable');
  await cdp.send('Network.enable');

  await cdp.send('Network.setBlockedURLs',{
    urls:[
      '*://bahn.opik.net/*',
      '*://*.bahn.opik.net/*'
    ]
  });

  page.on('pageerror',()=>{
    pageErrors++;
  });

  function bucket(raw) {
    const u=new NodeURL(raw);
    const p=u.pathname;

    if(u.origin!==ORIGIN)
      return 'external';

    if(p.includes('/api/live'))
      return 'live-api';

    if(p.includes('/tiles/')||
       p.endsWith('.glb'))
      return '3d-tiles';

    if(p.endsWith('.svg'))return 'svg';
    if(p.endsWith('.json'))return 'json';
    if(/\.(js|mjs)$/.test(p))return 'javascript';
    if(p.endsWith('.css'))return 'css';
    if(p==='/')return 'html';

    return 'other';
  }

  function netBucket(k) {
    return totals[k]||={
      requests:0,
      responses:0,
      bytes:0,
      failed:0,
      canceled:0,
      cache_hits:0,
      redirects:0,
      http_errors:0
    };
  }

  cdp.on('Network.requestWillBeSent',e=>{
    if(!/^https?:/.test(e.request.url))return;

    const prev=pending.get(e.requestId);

    if(prev&&e.redirectResponse) {
      netBucket(prev.k).redirects++;

      netBucket(prev.k).bytes+=
        e.redirectResponse.encodedDataLength||0;
    }

    const k=bucket(e.request.url);
    netBucket(k).requests++;

    pending.set(e.requestId,{
      k,cached:false
    });
  });

  cdp.on('Network.requestServedFromCache',e=>{
    const p=pending.get(e.requestId);
    if(p)p.cached=true;
  });

  cdp.on('Network.responseReceived',e=>{
    const p=pending.get(e.requestId);
    if(!p)return;

    const b=netBucket(p.k);
    b.responses++;

    if(e.response.status>=400)
      b.http_errors++;

    if(e.response.fromDiskCache||
       e.response.fromServiceWorker||
       e.response.fromPrefetchCache)
      p.cached=true;
  });

  cdp.on('Network.loadingFinished',e=>{
    const p=pending.get(e.requestId);

    if(p) {
      netBucket(p.k).bytes+=
        e.encodedDataLength||0;

      if(p.cached)
        netBucket(p.k).cache_hits++;
    }

    pending.delete(e.requestId);
  });

  cdp.on('Network.loadingFailed',e=>{
    const p=pending.get(e.requestId);

    if(p) {
      if(e.canceled)
        netBucket(p.k).canceled++;
      else
        netBucket(p.k).failed++;
    }

    pending.delete(e.requestId);
  });

  async function metrics() {
    const p=await cdp.send(
      'Performance.getMetrics'
    );

    return Object.fromEntries(
      p.metrics.map(x=>[x.name,x.value])
    );
  }

  function quickSelector(id) {
    return '#quick-layer-options '+
      `[data-view-target="${id}"]`;
  }

  async function waitInterface(timeout) {
    assertLocal();

    // Internal controls intentionally hidden.
    // Wait for the real user-facing controls.
    await page.locator(
      quickSelector('view-schematic')
    ).waitFor({
      state:'visible',
      timeout
    });

    await page.waitForFunction(
      ()=>typeof window.liveTest?.state==='function',
      null,
      {timeout:30000}
    );

    assertLocal();

    for(const [name,id] of views) {
      const internal=page.locator('#'+id);
      const quick=page.locator(quickSelector(id));

      await internal.waitFor({
        state:'attached',
        timeout:10000
      });

      await quick.waitFor({
        state:'visible',
        timeout:10000
      });

      if(await quick.count()!==1)
        throw Error('Ambiguous control: '+name);
    }
  }

  const response=await page.goto(DEV_URL,{
    waitUntil:'domcontentloaded',
    timeout:60000
  });

  assertLocal();

  report.smoke={
    http:response?.status(),
    browser:browser.version()
  };

  console.log('HTTP:',report.smoke.http);

  console.log('\nLOGIN IF REQUIRED');
  console.log('Authorize in Chromium.');
  console.log('Keep the browser visible.');

  await waitInterface(180000);

  report.initial_ui=await diagnostics();

  console.log('Authenticated interface: PASS');
  console.log('All four visible controls: PASS');

  await cdp.send('Network.setCacheDisabled',{
    cacheDisabled:false
  });

  save();

  async function navigation(label,cold) {
    console.log('\nNAVIGATION:',label);

    if(cold) {
      await cdp.send(
        'Network.clearBrowserCache'
      );
    }

    const netBefore=snapshot();
    const start=Date.now();

    await page.goto(DEV_URL,{
      waitUntil:'domcontentloaded',
      timeout:60000
    });

    assertLocal();

    await waitInterface(30000);

    const interfaceMs=Date.now()-start;
    let firstLiveMs=null;

    try {
      await page.waitForFunction(()=>{
        const s=window.liveTest?.state?.();
        return Number.isFinite(s?.header)&&
          Number.isFinite(s?.now)&&
          s.now-s.header>=0&&
          s.now-s.header<=120;
      },null,{timeout:30000});

      firstLiveMs=Date.now()-start;
    } catch {}

    await sleep(SETTLE);

    const nav=await page.evaluate(()=>{
      const n=performance
        .getEntriesByType('navigation')[0];

      return n?{
        ttfb_ms:n.responseStart,
        dom_ms:n.domContentLoadedEventEnd,
        load_ms:n.loadEventEnd||null,
        html_transfer_bytes:n.transferSize,
        html_encoded_bytes:n.encodedBodySize,
        html_decoded_bytes:n.decodedBodySize
      }:null;
    });

    const result={
      interface_ms:interfaceMs,
      first_fresh_live_ms:firstLiveMs,
      navigation:nav,
      network:delta(netBefore,snapshot()),
      process:processMetrics(rootPid),
      ui:await diagnostics()
    };

    console.log(
      label,
      'interface='+interfaceMs+'ms',
      'live='+firstLiveMs+'ms'
    );

    return result;
  }

  report.navigation.cold=
    await navigation('COLD HTTP CACHE',true);

  save();

  report.navigation.warm=
    await navigation('WARM HTTP CACHE',false);

  save();

  async function selectMap(id) {
    const quick=page.locator(
      quickSelector(id)
    );

    await quick.waitFor({
      state:'visible',
      timeout:10000
    });

    // Real visible UI click; never force hidden
    // controls and never bypass authorization.
    await quick.click({
      timeout:10000
    });

    await page.waitForFunction(target=>{
      const source=document.getElementById(target);

      const visible=document.querySelector(
        '#quick-layer-options '+
        `[data-view-target="${target}"]`
      );

      return source?.getAttribute(
        'aria-pressed'
      )==='true'&&
      visible?.getAttribute(
        'aria-pressed'
      )==='true';

    },id,{timeout:10000});

    assertLocal();
  }

  async function sample(
    view,cycle,transition=null
  ) {
    assertLocal();

    const netBefore=snapshot();
    const before=await metrics();
    const procBefore=processMetrics(rootPid);

    const a=await page.evaluate(()=>{
      const p=window.__turbo;

      return {
        time:performance.now(),
        raf:p.raf,
        longtasks:p.longtasks,
        longtask_ms:p.longtask_ms
      };
    });

    const frames=await page.evaluate(ms=>
      new Promise(resolve=>{
        const times=[];
        let first=null;
        let previous=null;
        let rafId=0;
        let done=false;
        let timer=0;

        function finish(timedOut) {
          if(done)return;
          done=true;

          clearTimeout(timer);
          cancelAnimationFrame(rafId);

          const duration=
            previous!==null&&first!==null
              ? previous-first
              : 0;

          resolve({
            fps:duration>0
              ? times.length*1000/duration
              : null,
            intervals:times,
            timeout:timedOut
          });
        }

        function tick(ts) {
          if(done)return;

          first??=ts;

          if(previous!==null)
            times.push(ts-previous);

          previous=ts;

          if(ts-first>=ms)finish(false);
          else rafId=window.__turboProbeRAF(tick);
        }

        timer=setTimeout(
          ()=>finish(true),
          ms+5000
        );

        rafId=window.__turboProbeRAF(tick);

      }),SAMPLE
    );

    const after=await metrics();

    const dom=await cdp.send(
      'Memory.getDOMCounters'
    );

    const state=await page.evaluate(()=>{
      const s=window.studioTest?.state?.();
      const l=window.ledBoardTest?.state?.();
      const live=window.liveTest?.state?.();
      const p=window.__turbo;

      const selected=[...document.querySelectorAll(
        '#quick-layer-options [data-view-target]'
      )].filter(b=>
        b.getAttribute('aria-pressed')==='true'
      ).map(b=>b.dataset.viewTarget);

      return {
        time:performance.now(),
        raf:p.raf,
        longtasks:p.longtasks,
        longtask_ms:p.longtask_ms,
        visibility:document.visibilityState,
        selected,
        main_mode:document.querySelector('main')
          ?.className||null,
        canvases:document.querySelectorAll(
          'canvas'
        ).length,
        webgl:{
          created:p.webgl_created,
          lost:p.webgl_lost,
          restored:p.webgl_restored
        },
        studio:s?{
          active:s.active,
          loaded:s.loaded,
          pending:s.pending,
          rendering:s.rendering,
          units:s.units,
          failed:s.failed?.length||0,
          texture_error:!!s.textureError
        }:null,
        led:l?{
          active:l.active,
          leds:l.leds
        }:null,
        live:live?{
          header:live.header,
          now:live.now,
          visible:live.visible,
          connection:live.connection
        }:null
      };
    });

    const elapsed=(state.time-a.time)/1000;

    const procAfter=processMetrics(rootPid);

    const row={
      cycle,
      view,
      transition,
      sample_seconds:round(elapsed),

      fps:round(frames.fps),
      frame_time_ms:stats(frames.intervals),
      frame_sample_timeout:frames.timeout,
      visibility:state.visibility,

      raf_per_second:elapsed>0
        ? round((state.raf-a.raf)/elapsed)
        : null,

      heap_used_mib:mib(
        after.JSHeapUsedSize
      ),

      heap_total_mib:mib(
        after.JSHeapTotalSize
      ),

      main_thread_task_ms:round(
        (after.TaskDuration-before.TaskDuration)
        *1000
      ),

      script_task_ms:round(
        (after.ScriptDuration-before.ScriptDuration)
        *1000
      ),

      layout_count:diff(
        after.LayoutCount,
        before.LayoutCount
      ),

      layout_ms:round(
        (after.LayoutDuration-before.LayoutDuration)
        *1000
      ),

      longtasks:state.longtasks-a.longtasks,

      longtask_ms:diff(
        state.longtask_ms,
        a.longtask_ms
      ),

      dom_nodes:dom.nodes,
      documents:dom.documents,
      listeners:dom.jsEventListeners,
      canvases:state.canvases,

      selected:state.selected,
      main_mode:state.main_mode,

      webgl:state.webgl,
      process_before:procBefore,
      process:procAfter,
      studio:state.studio,
      led:state.led,
      live:state.live,

      live_age_seconds:diff(
        state.live?.now,
        state.live?.header
      ),

      network:delta(netBefore,snapshot()),
      cumulative_network:snapshot(),
      page_errors:pageErrors
    };

    report.samples.push(row);
    report.network=snapshot();

    console.log(
      String(cycle).padStart(2),
      view.padEnd(10),
      'FPS='+row.fps,
      'Heap='+row.heap_used_mib+'MiB',
      'RSS='+procAfter?.rss_mib+'MiB',
      'GPU='+procAfter?.gpu_rss_mib+'MiB',
      'RAF/s='+row.raf_per_second,
      'CPU='+procAfter?.cpu_percent+'%',
      'DOM='+row.dom_nodes,
      'Tiles='+row.studio?.loaded
    );

    save();
  }

  async function switchMap(view,id,cycle) {
    const start=Date.now();
    const netBefore=snapshot();

    await selectMap(id);

    const selectionMs=Date.now()-start;

    let readinessMs=null;
    let readinessKind=null;

    try {
      await page.waitForFunction(v=>{
        const main=document.querySelector('main');

        if(v==='Studio') {
          const s=window.studioTest?.state?.();

          return s?.active===true&&
            s.rendering===true&&
            s.loaded>0&&
            s.pending===0&&
            !s.textureError&&
            (!s.failed||s.failed.length===0);
        }

        if(v==='LED') {
          return main?.classList.contains('led-mode')&&
            window.ledBoardTest?.state?.()
              ?.active===true;
        }

        if(v==='City') {
          const canvas=document.querySelector(
            '#city-map canvas'
          );

          return main?.classList.contains('city-mode')&&
            !!canvas&&
            canvas.width>0&&
            canvas.height>0;
        }

        const svg=main?.querySelector(':scope > svg');

        return !!svg&&
          !main.classList.contains('city-mode')&&
          !main.classList.contains('studio-mode')&&
          !main.classList.contains('led-mode')&&
          svg.getBoundingClientRect().width>0;

      },view,{timeout:20000});

      readinessMs=Date.now()-start;

      readinessKind={
        Studio:'studio_tiles_ready_proxy',
        City:'map_canvas_present',
        LED:'led_active',
        SVG:'svg_visible'
      }[view];

    } catch {
      readinessKind='readiness_timeout';

      console.warn(
        'READINESS WARNING:',
        cycle,
        view
      );
    }

    const transition={
      selection_ms:selectionMs,
      readiness_ms:readinessMs,
      readiness_kind:readinessKind,
      network:delta(netBefore,snapshot())
    };

    await sleep(SETTLE);

    await sample(view,cycle,transition);
  }

  console.log('\n=== BASELINE START ===');

  await selectMap('view-schematic');
  await sleep(SETTLE);
  await sample('SVG-start',0);

  for(let cycle=1;cycle<=CYCLES;cycle++) {
    for(const [view,id] of views) {
      if(stopping)throw Error('Interrupted');

      await switchMap(view,id,cycle);
    }
  }

  console.log('\nCOOLDOWN: 35 seconds');

  await sleep(COOLDOWN);

  await sample('SVG-final',CYCLES);

  report.network=snapshot();
  report.page_errors=pageErrors;
  report.summary={};

  for(const [view] of views) {
    const rows=report.samples.filter(
      x=>x.view===view
    );

    report.summary[view]={
      samples:rows.length,

      fps:stats(rows.map(x=>x.fps)),

      heap_mib:stats(
        rows.map(x=>x.heap_used_mib)
      ),

      rss_mib:stats(
        rows.map(x=>x.process?.rss_mib)
      ),

      gpu_rss_mib:stats(
        rows.map(x=>x.process?.gpu_rss_mib)
      ),

      renderer_rss_mib:stats(
        rows.map(x=>x.process?.renderer_rss_mib)
      ),

      cpu_percent:stats(
        rows.map(x=>x.process?.cpu_percent)
      ),

      raf_per_second:stats(
        rows.map(x=>x.raf_per_second)
      ),

      dom_nodes:stats(
        rows.map(x=>x.dom_nodes)
      ),

      listeners:stats(
        rows.map(x=>x.listeners)
      ),

      readiness_ms:stats(
        rows.map(x=>x.transition?.readiness_ms)
      ),

      selection_ms:stats(
        rows.map(x=>x.transition?.selection_ms)
      ),

      main_thread_task_ms:stats(
        rows.map(x=>x.main_thread_task_ms)
      ),

      live_age_seconds:stats(
        rows.map(x=>x.live_age_seconds)
      ),

      readiness_timeouts:rows.filter(
        x=>x.transition?.readiness_kind===
          'readiness_timeout'
      ).length,

      frame_timeouts:rows.filter(
        x=>x.frame_sample_timeout
      ).length,

      hidden_samples:rows.filter(
        x=>x.visibility!=='visible'
      ).length
    };
  }

  const first=report.samples[0];
  const last=report.samples.at(-1);

  report.retention={
    start_heap_mib:first.heap_used_mib,
    end_heap_mib:last.heap_used_mib,

    heap_delta_mib:diff(
      last.heap_used_mib,
      first.heap_used_mib
    ),

    start_rss_mib:first.process?.rss_mib,
    end_rss_mib:last.process?.rss_mib,

    rss_delta_mib:diff(
      last.process?.rss_mib,
      first.process?.rss_mib
    ),

    gpu_rss_delta_mib:diff(
      last.process?.gpu_rss_mib,
      first.process?.gpu_rss_mib
    ),

    dom_delta:diff(
      last.dom_nodes,
      first.dom_nodes
    ),

    listeners_delta:diff(
      last.listeners,
      first.listeners
    ),

    canvas_delta:diff(
      last.canvases,
      first.canvases
    ),

    webgl_created_delta:diff(
      last.webgl?.created,
      first.webgl?.created
    ),

    webgl_lost_delta:diff(
      last.webgl?.lost,
      first.webgl?.lost
    ),

    retained_studio_tiles:last.studio?.loaded,
    retained_studio_rendering:last.studio?.rendering,
    retained_leds:last.led?.leds
  };

  const expected=CYCLES*views.length+2;

  report.quality={
    expected_samples:expected,
    actual_samples:report.samples.length,

    all_visible:report.samples.every(
      x=>x.visibility==='visible'
    ),

    no_frame_timeouts:report.samples.every(
      x=>!x.frame_sample_timeout
    ),

    no_readiness_timeouts:report.samples.every(
      x=>x.transition?.readiness_kind!==
        'readiness_timeout'
    ),

    all_process_metrics:report.samples.every(
      x=>x.process!==null
    ),

    fresh_live_observed:report.samples.some(
      x=>Number.isFinite(x.live_age_seconds)&&
        x.live_age_seconds>=0&&
        x.live_age_seconds<=120
    ),

    source_hashes_available:Object.values(
      report.source_hashes
    ).every(Boolean)
  };

  const qualityOK=
    report.samples.length===expected&&
    report.quality.all_visible&&
    report.quality.no_frame_timeouts&&
    report.quality.no_readiness_timeouts&&
    report.quality.all_process_metrics&&
    report.quality.fresh_live_observed&&
    report.quality.source_hashes_available&&
    pageErrors===0;

  report.status=qualityOK
    ? 'COMPLETE'
    : 'COMPLETE_WITH_WARNINGS';

  console.log('\n=== SUMMARY ===');

  console.log(JSON.stringify(
    report.summary,null,2
  ));

  console.log('\n=== RETENTION ===');

  console.log(JSON.stringify(
    report.retention,null,2
  ));

  console.log('\n=== QUALITY ===');

  console.log(JSON.stringify(
    report.quality,null,2
  ));

} catch(e) {
  report.status='PARTIAL';

  report.errors.push(
    String(e.message||e).slice(0,1000)
  );

  report.failure_ui=await diagnostics();

  console.error('ERROR:',e.message);

  if(report.failure_ui) {
    console.error(
      'UI DIAGNOSTICS:',
      JSON.stringify(report.failure_ui,null,2)
    );
  }

  process.exitCode=1;

} finally {
  report.finished_at=new Date().toISOString();
  report.network=snapshot();
  report.page_errors=pageErrors;

  try {
    save();
  } catch(e) {
    console.error(
      'REPORT SAVE FAILED:',
      e.message
    );

    process.exitCode=1;
  }

  console.log('\n============================');
  console.log('STATUS:',report.status);
  console.log('SAMPLES:',report.samples.length);
  console.log('REPORT:',output);
  console.log('============================');

  await cleanup();
}

})().catch(error=>{
  console.error('FATAL:',error.message);
  process.exitCode=1;
});
JS
