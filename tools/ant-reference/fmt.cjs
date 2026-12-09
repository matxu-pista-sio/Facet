// Pretty-prints probe-{light,dark}.json as compact computed-style signatures, with per-state diffs.
// usage: node fmt.cjs <dir> <probeIdRegex> [elementRegex|--all] [--themes=light,dark] [--all]
//   colors: #rrggbb or #rrggbb/NN% ; shadows "x y blur spread color" ; px units dropped.
const fs = require('fs');
const path = require('path');

const [dir, idRe, ...rest] = process.argv.slice(2);
const flags = rest.filter((a) => a.startsWith('--'));
const elRe0 = rest.find((a) => !a.startsWith('--'));
const elRe = elRe0 && !elRe0.startsWith('--') ? new RegExp(elRe0) : null;
const showAll = flags.includes('--all');
const themes = (flags.find((f) => f.startsWith('--themes=')) || '--themes=light,dark').slice(9).split(',');

const hex = (n) => Math.round(+n).toString(16).padStart(2, '0');
// Chrome reports colors from color-mix() / relative color syntax (used by Blueprint 6) as
// oklch(L C H / A) or color(srgb R G B / A); turn them into rgba() first.
function oklchToRgb(L, C, H) {
  const h = (H * Math.PI) / 180;
  const a = C * Math.cos(h), b = C * Math.sin(h);
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  const lin = [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ];
  return lin.map((x) => {
    x = Math.min(1, Math.max(0, x));
    return 255 * (x <= 0.0031308 ? 12.92 * x : 1.055 * x ** (1 / 2.4) - 0.055);
  });
}
const rgba = (rgb, a) => `rgba(${rgb.map((x) => Math.round(x)).join(', ')}, ${a === undefined ? 1 : +a})`;
function modernColors(v) {
  return v
    .replace(/color\(srgb\s+([\d.e-]+)\s+([\d.e-]+)\s+([\d.e-]+)(?:\s*\/\s*([\d.e-]+))?\)/g,
      (m, r, g, b, a) => rgba([r * 255, g * 255, b * 255], a))
    .replace(/oklch\(([\d.e-]+)(%?)\s+([\d.e-]+)\s+([\d.e-]+)(?:\s*\/\s*([\d.e-]+))?\)/g,
      (m, L, pct, C, H, a) => rgba(oklchToRgb(pct ? L / 100 : +L, +C, +H), a));
}
function color(v) {
  if (!v) return v;
  return modernColors(v).replace(/rgba?\(([\d.]+),\s*([\d.]+),\s*([\d.]+)(?:,\s*([\d.]+))?\)/g, (m, r, g, b, a) => {
    if (a !== undefined && +a === 0) return '—';
    const h = '#' + hex(r) + hex(g) + hex(b);
    return a === undefined || +a === 1 ? h : `${h}/${+(a * 100).toFixed(1)}%`;
  });
}
const px = (v) => (v || '').replace(/(-?[\d.]+)px/g, (m, n) => String(+(+n).toFixed(2)));
function shadow(v) {
  if (!v || v === 'none') return 'none';
  const layers = [];
  let depth = 0, cur = '';
  for (const ch of v) { if (ch === '(') depth++; if (ch === ')') depth--; if (ch === ',' && depth === 0) { layers.push(cur.trim()); cur = ''; } else cur += ch; }
  layers.push(cur.trim());
  return layers.map((l) => {
    const m = l.match(/^(rgba?\([^)]*\)|#\w+|\w+)\s+(.*)$/);
    if (!m) return px(color(l));
    const rest = px(m[2]);
    const inset = /inset/.test(rest);
    return (inset ? 'inset ' : '') + rest.replace('inset', '').trim() + ' ' + color(m[1]);
  }).join(', ');
}
const sides = (a, b, c, d) => (a === b && b === c && c === d ? a : a === c && b === d ? `${a} ${b}` : `${a} ${b} ${c} ${d}`);
const uniq = (v) => { const p = v.split(', '); return p.every((x) => x === p[0]) ? p[0] : v; };
const uniqFn = (v) => { const p = v.match(/cubic-bezier\([^)]*\)|[\w-]+/g) || [v]; return p.every((x) => x === p[0]) ? p[0] : p.join(', '); };
function sig(cs, isRoot, hasText) {
  const o = {};
  const g = (p) => cs[p];
  if (isRoot || /flex|grid/.test(g('display')) || g('display') === 'none') o.disp = g('display');
  if (/absolute|fixed|sticky/.test(g('position'))) o.pos = `${g('position')} t${px(g('top'))} r${px(g('right'))} b${px(g('bottom'))} l${px(g('left'))}`;
  const pad = sides(...['top', 'right', 'bottom', 'left'].map((s) => px(g('padding-' + s))));
  if (pad !== '0') o.pad = pad;
  const mar = sides(...['top', 'right', 'bottom', 'left'].map((s) => px(g('margin-' + s))));
  if (mar !== '0') o.mar = mar;
  const bw = ['top', 'right', 'bottom', 'left'].map((s) => (g(`border-${s}-style`) === 'none' ? '0' : px(g(`border-${s}-width`))));
  if (bw.some((x) => x !== '0')) {
    const bs = ['top', 'right', 'bottom', 'left'].map((s) => g(`border-${s}-style`));
    const bc = ['top', 'right', 'bottom', 'left'].map((s) => color(g(`border-${s}-color`)));
    o.bd = sides(...bw) + ' ' + sides(...bs) + ' ' + sides(...bc);
  }
  const rad = sides(...['top-left', 'top-right', 'bottom-right', 'bottom-left'].map((s) => px(g(`border-${s}-radius`))));
  if (rad !== '0') o.r = rad;
  if (color(g('background-color')) !== '—') o.bg = color(g('background-color'));
  if (g('background-image') !== 'none') o.bgi = color(px(g('background-image'))).slice(0, 260) + (g('background-size') !== 'auto' ? ' / ' + px(g('background-size')) : '');
  o.c = color(g('color'));
  if (g('opacity') !== '1') o.op = g('opacity');
  if (g('box-shadow') !== 'none') o.sh = shadow(g('box-shadow'));
  if (g('outline-style') !== 'none') o.ol = `${px(g('outline-width'))} ${g('outline-style')} ${color(g('outline-color'))} off ${px(g('outline-offset'))}`;
  if (isRoot || hasText) o.f = `${px(g('font-size'))}/${g('font-weight')}/${px(g('line-height'))}${g('font-style') !== 'normal' ? ' ' + g('font-style') : ''}`;
  if (g('text-decoration-line') !== 'none') o.deco = `${g('text-decoration-line')} ${color(g('text-decoration-color'))}`;
  if (g('text-transform') !== 'none') o.tt = g('text-transform');
  if (g('letter-spacing') !== 'normal') o.ls = g('letter-spacing');
  if (!/^0s(, 0s)*$/.test(g('transition-duration'))) o.tr = `${g('transition-property')} | ${uniq(g('transition-duration'))} | ${uniqFn(g('transition-timing-function'))}${/^0s(, 0s)*$/.test(g('transition-delay')) ? '' : ' | delay ' + g('transition-delay')}`;
  if (g('animation-name') !== 'none') o.anim = `${g('animation-name')} ${g('animation-duration')} ${g('animation-timing-function')} x${g('animation-iteration-count')}${g('animation-delay') !== '0s' ? ' delay ' + g('animation-delay') : ''}${g('animation-direction') !== 'normal' ? ' ' + g('animation-direction') : ''}`;
  if (g('transform') !== 'none') o.tf = g('transform') + (g('transform-origin') ? ' @' + px(g('transform-origin')) : '');
  if (g('gap') !== 'normal' && g('gap') !== 'normal normal') o.gap = px(g('gap'));
  if (!/^(auto|default)$/.test(g('cursor'))) o.cur = g('cursor');
  if (g('visibility') !== 'visible') o.vis = g('visibility');
  if (g('fill') && g('fill') !== 'rgb(0, 0, 0)' && g('fill') !== 'none') o.fill = color(g('fill'));
  if (g('stroke') && g('stroke') !== 'none') o.stroke = `${color(g('stroke'))} w${px(g('stroke-width'))} da ${px(g('stroke-dasharray'))} do ${px(g('stroke-dashoffset'))} ${g('stroke-linecap')}`;
  if (g('filter') !== 'none') o.filter = g('filter');
  if (g('backdrop-filter') !== 'none') o.bdf = g('backdrop-filter');
  if (g('z-index') !== 'auto') o.z = g('z-index');
  if (g('overflow-x') !== 'visible') o.ovf = g('overflow-x') + '/' + g('overflow-y');
  if (g('scrollbar-color') && g('scrollbar-color') !== 'auto') o.sbc = color(g('scrollbar-color')) + ' ' + g('scrollbar-width');
  if (g('pointer-events') === 'none') o.pe = 'none';
  if (g('mask-image') && g('mask-image') !== 'none') o.mask = g('mask-image').slice(0, 200);
  if (g('clip-path') && g('clip-path') !== 'none') o.clip = g('clip-path').slice(0, 120);
  return o;
}
function pseudoSig(cs) {
  const o = sig(cs, false, true);
  o.content = cs.content;
  o.wh = `${px(cs.width)}x${px(cs.height)}`;
  return o;
}
const fmtSig = (o) => Object.entries(o).map(([k, v]) => `${k}=${v}`).join('  ');

for (const theme of themes) {
  const data = JSON.parse(fs.readFileSync(path.join(dir, `probe-${theme}.json`), 'utf8'));
  const re = new RegExp(idRe);
  const byId = {};
  for (const s of data) if (re.test(s.p)) (byId[s.p] ||= []).push(s);
  for (const [id, samples] of Object.entries(byId)) {
    console.log(`\n### ${id} [${theme}]  (${samples.map((s) => s.s).join(', ')})`);
    const rest = samples.find((s) => s.s === 'rest') || samples[0];
    for (const e of rest.els) {
      if (elRe && !elRe.test(e.k)) continue;
      if (!flags.includes('--svg') && /(svg|path|circle|ellipse|g)(#\d+)?$/.test(e.k.split(' > ').pop().split('.')[0])) continue;
      const base = sig(e.cs, e.depth === 0, !!e.text);
      if (e.depth > 0) delete base.cur;
      if (/(^|> )(svg|path|circle)\b/.test(e.k.split(' > ').pop())) { delete base.c; if (base.ovf === 'hidden/hidden') delete base.ovf; }
      const boring = !showAll && e.depth > 0 && !e.text && !base.bg && !base.bd && !base.sh && !base.bgi && !base.tr && !base.anim && !base.ol && !base.r && !e['::before'] && !e['::after'] && !base.pad && !/svg|path|circle/.test(e.k);
      const otherDiffs = samples.filter((s) => s !== rest).map((s) => {
        const ee = s.els.find((x) => x.k === e.k);
        if (!ee) return [s.s, null];
        const o = sig(ee.cs, e.depth === 0, !!e.text);
        if (e.depth > 0) delete o.cur;
        if (/(^|> )(svg|path|circle)\b/.test(e.k.split(' > ').pop())) { delete o.c; if (o.ovf === 'hidden/hidden') delete o.ovf; }
        const d = {};
        for (const k of new Set([...Object.keys(o), ...Object.keys(base)])) if (o[k] !== base[k]) d[k] = o[k] ?? '∅';
        const bx = ee.box.slice(2).join('x');
        if (bx !== e.box.slice(2).join('x')) d.box = bx;
        for (const ps of ['::before', '::after']) {
          if (ee[ps] || e[ps]) {
            const a = e[ps] ? pseudoSig(e[ps]) : {}, b = ee[ps] ? pseudoSig(ee[ps]) : {};
            for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) if (a[k] !== b[k]) d[ps + '.' + k] = b[k] ?? '∅';
          }
        }
        return [s.s, d];
      }).filter(([, d]) => d === null || Object.keys(d).length);
      if (boring && !otherDiffs.length) continue;
      const ind = '  '.repeat(Math.min(e.depth, 6));
      const name = e.k.split(' > ').slice(-2).join(' > ');
      console.log(`${ind}${name}${e.text ? ` "${e.text}"` : ''}  [${e.box.join(',')}]`);
      console.log(`${ind}  · ${fmtSig(base)}`);
      for (const ps of ['::before', '::after', '::placeholder']) {
        if (!e[ps]) continue;
        const q = pseudoSig(e[ps]);
        if (ps !== '::placeholder' && q.wh === '0x0' && !q.bg && !q.bd && !q.sh) continue; // anticon ::before etc.
        if (ps === '::placeholder') { console.log(`${ind}  ::placeholder c=${q.c}`); continue; }
        delete q.cur; console.log(`${ind}  ${ps} ${fmtSig(q)}`);
      }
      if (e.attrs && showAll) console.log(`${ind}  attrs ${JSON.stringify(e.attrs)}`);
      for (const [st, d] of otherDiffs) console.log(`${ind}  ${st.padEnd(8)} ${d === null ? '(missing)' : fmtSig(d)}`);
    }
  }
}
