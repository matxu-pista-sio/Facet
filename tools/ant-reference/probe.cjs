// Reads getComputedStyle (incl. ::before/::after/::placeholder) of every element inside each probe
// wrapper (.smp[data-p]) of the SSR pages, for the light and the dark theme.
// usage: node probe.cjs <outDir> <page.html>...   -> <outDir>/probe-light.json, probe-dark.json
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer-core');

const CHROME = process.env.CHROME || '/opt/google/chrome/chrome';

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
    'fill', 'stroke', 'stroke-width', 'stroke-dasharray', 'stroke-dashoffset', 'stroke-linecap', 'filter', 'backdrop-filter', 'pointer-events', 'content', 'inset-inline-start',
    'scrollbar-color', 'scrollbar-width', 'list-style-type', 'mask-image', 'clip-path',
  ];
  const theme = document.body.className;
  const out = [];
  const nameOf = (el) => {
    const cls = [...el.classList].filter((c) => !/^css-|-css-var$|^ant-css-var$|^is-/.test(c));
    const main = cls.find((c) => c.startsWith('ant-')) || cls[0];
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
      if (el.tagName === 'path' || el.tagName === 'circle' || el.tagName === 'svg' || el.tagName === 'ellipse' || el.tagName === 'g') rec.attrs = Object.fromEntries([...el.attributes].map((a) => [a.name, a.value.slice(0, 2000)]));
      els.push(rec);
      [...el.children].forEach((c) => walk(c, depth + 1, k));
    };
    [...w.children].forEach((c) => walk(c, 0, ''));
    out.push({ p: w.dataset.p, s: w.dataset.s || 'rest', page: location.pathname.split('/').pop(), w: [wr.width, wr.height].map((v) => Math.round(v * 100) / 100), els });
  }
  return out;
}

(async () => {
  const [outDir, ...pages] = process.argv.slice(2);
  const browser = await puppeteer.launch({
    executablePath: CHROME, headless: 'new',
    args: ['--force-device-scale-factor=1', '--hide-scrollbars', '--font-render-hinting=none',
      // headless reports (hover:none) and (pointer:none); antd gates some hover styles (and hides the
      // Select clear icon / Splitter collapse bar) on these, so emulate a desktop mouse
      '--blink-settings=primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: 1200, height: 1000, deviceScaleFactor: 1 });
  page.on('pageerror', (e) => console.log('pageerror:', e.message));
  for (const theme of ['light', 'dark']) {
    let all = [];
    for (const f of pages) {
      await page.goto('file://' + path.resolve(f) + '#' + theme, { waitUntil: 'load' });
      await page.evaluate(() => document.fonts.ready);
      await new Promise((r) => setTimeout(r, 1200)); // transitions (max .3s) settle
      all = all.concat(await page.evaluate(collect));
    }
    fs.writeFileSync(path.join(outDir, `probe-${theme}.json`), JSON.stringify(all));
    console.log(theme, all.length, 'samples');
  }
  await browser.close();
})();
