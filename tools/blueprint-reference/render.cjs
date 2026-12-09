// Renders a Blueprint reference page in headless Chrome: screenshots and a
// computed-style probe of every <P> sample, in the light and the dark theme.
//
//   BP_DIR=/dir/with/node_modules node render.cjs <page.jsx> <outDir> [--width=1200]
//
// Writes to <outDir>: page.html, states.html (pseudo-classes forced, see
// src/harness.jsx), light.png, dark.png, states-light.png, states-dark.png,
// probe-light.json, probe-dark.json. Print the probe with
//   node ../ant-reference/fmt.cjs <outDir> '<probe id regex>' ['<element regex>']
const fs = require('fs');
const path = require('path');

const [entry, outDir, ...rest] = process.argv.slice(2);
if (!entry || !outDir || !process.env.BP_DIR) {
  console.error('usage: BP_DIR=/dir/with/node_modules node render.cjs <page.jsx> <outDir> [--width=1200]');
  process.exit(2);
}
const width = +((rest.find((a) => a.startsWith('--width=')) || '--width=1200').slice(8));
const NM = path.join(process.env.BP_DIR, 'node_modules');
const CHROME = process.env.CHROME || '/opt/google/chrome/chrome';
const esbuild = require(path.join(NM, 'esbuild'));
const puppeteer = require(path.join(NM, 'puppeteer-core'));

fs.mkdirSync(outDir, { recursive: true });
const out = (f) => path.resolve(outDir, f);

// ---------------------------------------------------------------- bundle
// @blueprintjs/datetime loads date-fns locales with a dynamic import that
// cannot work from file://; bundle en-US statically instead.
const staticLocale = {
  name: 'static-date-fns-locale',
  setup(build) {
    build.onLoad({ filter: /dateFnsLocaleUtils\.js$/ }, (args) => {
      const src = fs.readFileSync(args.path, 'utf8').replace(
        /await import\([^`]*`date-fns\/locale\/\$\{localeCode\}\/index\.js`\)/,
        'await Promise.resolve({ default: __enUS })');
      return { contents: 'import __enUS from "date-fns/locale/en-US/index.js";\n' + src, loader: 'js', resolveDir: path.dirname(args.path) };
    });
  },
};
const bundled = esbuild.build({
  plugins: [staticLocale],
  entryPoints: [path.resolve(entry)],
  bundle: true,
  format: 'iife',
  platform: 'browser',
  jsx: 'automatic',
  loader: { '.js': 'jsx' },
  define: { 'process.env.NODE_ENV': '"production"', global: 'window' },
  nodePaths: [NM],
  alias: { 'bp-harness': path.join(__dirname, 'src/harness.jsx') },
  outfile: out('page.js'),
  logLevel: 'warning',
});

// ---------------------------------------------------------------- pages
const css = (rel) => fs.readFileSync(path.join(NM, rel), 'utf8');
const blueprintCss = [
  css('@blueprintjs/core/lib/css/blueprint.css'),
  css('@blueprintjs/icons/lib/css/blueprint-icons.css').replace(
    /url\(["']?(?:\.\/)?(blueprint-icons-[^"')?#]+)[^)]*\)/g,
    (m, f) => `url("file://${path.join(NM, '@blueprintjs/icons/lib/css', f)}")`),
  css('@blueprintjs/select/lib/css/blueprint-select.css'),
  css('@blueprintjs/datetime/lib/css/blueprint-datetime.css'),
].join('\n');

const chromeCss = `
body { margin: 0; }
body.light { background: #f6f7f9; }
body.dark { background: #1c2127; color-scheme: dark; }
body.light .theme[data-theme=dark], body.dark .theme[data-theme=light] { display: none; }
.theme[data-theme=light] { --cell-bg: #ffffff; --lbl: #5f6b7c; --grid: #dce0e5; }
.theme[data-theme=dark] { --cell-bg: #252a31; --lbl: #abb3bf; --grid: #383e47; }
.page { width: ${width}px; box-sizing: border-box; padding: 16px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; align-items: start; }
.cell { background: var(--cell-bg); border-radius: 4px; padding: 12px 14px 14px; min-width: 0; }
.span2 { grid-column: span 2; } .span3 { grid-column: span 3; }
.lbl { font-size: 11px; line-height: 14px; letter-spacing: .06em; text-transform: uppercase; color: var(--lbl); margin-bottom: 10px; font-weight: 600; }
.row { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin-bottom: 10px; }
.rl { font-size: 11px; line-height: 14px; color: var(--lbl); width: 60px; flex: none; }
.smp { display: inline-block; vertical-align: middle; } .smp.blk { display: block; }
`;

function rewriteStates(text) {
  return text
    .replace(/:focus-visible/g, '.is-focus-visible')
    .replace(/:focus-within/g, '.is-focus-within')
    .replace(/:focus(?![-\w])/g, '.is-focus')
    .replace(/:hover/g, '.is-hover')
    .replace(/:active(?![-\w])/g, '.is-active');
}

function html(title, styles, states) {
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>${title}</title>
<style>${styles}</style>
<style>${chromeCss}</style>
</head><body class="light">
<div id="root"></div>
<script>
document.body.className = location.hash === '#dark' ? 'dark' : 'light';
window.__STATES__ = ${states};
</script>
<script src="page.js"></script>
</body></html>
`;
}

const name = path.basename(entry, path.extname(entry));
fs.writeFileSync(out('page.html'), html(name, blueprintCss, false));
fs.writeFileSync(out('states.html'), html(name + ' (forced states)', rewriteStates(blueprintCss), true));

// ---------------------------------------------------------------- probe
function collect() {
  const PROPS = [
    'display', 'position', 'box-sizing', 'top', 'right', 'bottom', 'left', 'width', 'height', 'min-width', 'min-height',
    'padding-top', 'padding-right', 'padding-bottom', 'padding-left',
    'margin-top', 'margin-right', 'margin-bottom', 'margin-left',
    'border-top-width', 'border-right-width', 'border-bottom-width', 'border-left-width',
    'border-top-style', 'border-right-style', 'border-bottom-style', 'border-left-style',
    'border-top-color', 'border-right-color', 'border-bottom-color', 'border-left-color',
    'border-top-left-radius', 'border-top-right-radius', 'border-bottom-right-radius', 'border-bottom-left-radius',
    'background-color', 'background-image', 'background-size', 'color', 'opacity', 'box-shadow',
    'outline-style', 'outline-width', 'outline-color', 'outline-offset',
    'font-family', 'font-size', 'font-weight', 'font-style', 'line-height', 'text-decoration-line', 'text-decoration-color', 'text-transform', 'letter-spacing', 'text-align',
    'transition-property', 'transition-duration', 'transition-timing-function', 'transition-delay',
    'animation-name', 'animation-duration', 'animation-timing-function', 'animation-iteration-count', 'animation-delay', 'animation-direction',
    'transform', 'transform-origin', 'gap', 'row-gap', 'column-gap', 'cursor', 'visibility', 'z-index', 'overflow-x', 'overflow-y',
    'align-items', 'justify-content', 'flex-direction', 'vertical-align', 'white-space',
    'fill', 'stroke', 'stroke-width', 'stroke-dasharray', 'stroke-dashoffset', 'stroke-linecap', 'filter', 'backdrop-filter', 'pointer-events', 'content',
    'list-style-type', 'mask-image', 'clip-path',
  ];
  const theme = document.body.className;
  const result = [];
  const nameOf = (el) => {
    const cls = [...el.classList].filter((c) => !/^is-/.test(c));
    const main = cls.find((c) => c.startsWith('bp6-') || c.startsWith('rdp')) || cls[0];
    return el.tagName.toLowerCase() + (main ? '.' + main : '');
  };
  const read = (el, pseudo) => {
    const cs = getComputedStyle(el, pseudo || null);
    const o = {};
    for (const p of PROPS) o[p] = cs.getPropertyValue(p);
    return o;
  };
  for (const w of document.querySelectorAll('.theme[data-theme="' + theme + '"] .smp[data-p]')) {
    const wr = w.getBoundingClientRect();
    if (!wr.width && !wr.height) continue;
    const els = [];
    const seen = {};
    const walk = (el, depth, pth) => {
      const nm = nameOf(el);
      const key = pth ? pth + ' > ' + nm : nm;
      seen[key] = (seen[key] || 0) + 1;
      const k = seen[key] > 1 ? key + '#' + seen[key] : key;
      const r = el.getBoundingClientRect();
      const rec = {
        k, depth, cls: el.getAttribute('class') || '', forced: [...el.classList].filter((c) => c.startsWith('is-')).join(' '),
        box: [r.x - wr.x, r.y - wr.y, r.width, r.height].map((v) => Math.round(v * 100) / 100),
        text: [...el.childNodes].filter((n) => n.nodeType === 3).map((n) => n.textContent).join('').trim().slice(0, 40),
        cs: read(el),
      };
      for (const ps of ['::before', '::after', '::placeholder']) {
        const c = getComputedStyle(el, ps);
        const content = c.getPropertyValue('content');
        if (ps === '::placeholder' ? (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA') : content && content !== 'none' && content !== 'normal') rec[ps] = read(el, ps);
      }
      if (['path', 'circle', 'svg', 'ellipse', 'g', 'rect'].includes(el.tagName)) rec.attrs = Object.fromEntries([...el.attributes].map((a) => [a.name, a.value.slice(0, 2000)]));
      els.push(rec);
      [...el.children].forEach((c) => walk(c, depth + 1, k));
    };
    [...w.children].forEach((c) => walk(c, 0, ''));
    result.push({ p: w.dataset.p, s: w.dataset.s || 'rest', page: location.pathname.split('/').pop(), w: [wr.width, wr.height].map((v) => Math.round(v * 100) / 100), els });
  }
  return result;
}

(async () => {
  await bundled;
  const browser = await puppeteer.launch({
    executablePath: CHROME, headless: 'new',
    args: ['--force-device-scale-factor=1', '--hide-scrollbars', '--font-render-hinting=none', '--allow-file-access-from-files',
      // headless reports (hover:none); emulate a desktop mouse
      '--blink-settings=primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4'],
  });
  const probes = { light: [], dark: [] };
  for (const pageFile of ['page.html', 'states.html']) {
    for (const theme of ['light', 'dark']) {
      const page = await browser.newPage();
      page.on('console', (m) => console.log('console:', m.type(), m.text()));
      page.on('pageerror', (e) => console.log('pageerror:', e.message));
      // one tall viewport up front: a second setViewport() resets the emulated hover/pointer media features
      await page.setViewport({ width, height: 10000, deviceScaleFactor: 1 });
      await page.goto('file://' + out(pageFile) + (theme === 'dark' ? '#dark' : ''), { waitUntil: 'load' });
      await page.waitForFunction('window.__ready === true', { timeout: 30000 });
      await page.evaluate(() => document.fonts.ready);
      await new Promise((r) => setTimeout(r, 800)); // let transitions (max ~0.3 s) settle
      const h = await page.evaluate((t) => {
        const pg = document.querySelector('.theme[data-theme="' + t + '"] .page');
        return Math.ceil(pg.getBoundingClientRect().bottom);
      }, theme);
      const png = (pageFile === 'states.html' ? 'states-' : '') + theme + '.png';
      await page.screenshot({ path: out(png), clip: { x: 0, y: 0, width, height: h } });
      console.log(path.join(outDir, png), `${width}x${h}`);
      probes[theme].push(...(await page.evaluate(collect)));
      await page.close();
    }
  }
  for (const theme of ['light', 'dark']) fs.writeFileSync(out(`probe-${theme}.json`), JSON.stringify(probes[theme]));
  console.log('probes:', probes.light.length, 'light,', probes.dark.length, 'dark samples');
  await browser.close();
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
