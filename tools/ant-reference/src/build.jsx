// SSR-renders gallery.html and states.html (antd 6 light + dark in one page each, toggled by #dark),
// with the CSS extracted by @ant-design/cssinjs. states.html gets a copy of the CSS where
// :hover/:active/:focus(-visible/-within) are rewritten to .is-* classes, which forceScript applies.
// usage: node build.cjs <outDir> <antd package dir>
import './patch.cjs';
import fs from 'fs';
import path from 'path';
import React from 'react';
import { renderToString } from 'react-dom/server';
import { createCache, extractStyle, StyleProvider } from '@ant-design/cssinjs';
import { ConfigProvider, theme } from 'antd';
import { Gallery, States } from './gallery.jsx';

const outDir = process.argv[2];
const antdDir = process.argv[3];
const resetCss = fs.readFileSync(path.join(antdDir, 'dist/reset.css'), 'utf8');
const tl = theme.getDesignToken();
const td = theme.getDesignToken({ algorithm: theme.darkAlgorithm });

const chromeCss = `
body { font-family: ${tl.fontFamily.replace(/\n/g, ' ')}; font-size: 14px; line-height: ${tl.lineHeight}; }
body.light { background: ${tl.colorBgLayout}; }
body.dark { background: ${td.colorBgLayout}; color-scheme: dark; }
body.light .theme[data-theme=dark], body.dark .theme[data-theme=light] { display: none; }
.theme[data-theme=light] { --cell-bg: ${tl.colorBgContainer}; --lbl: ${tl.colorTextTertiary}; --grid: ${tl.colorBorderSecondary}; color: ${tl.colorText}; }
.theme[data-theme=dark] { --cell-bg: ${td.colorBgContainer}; --lbl: ${td.colorTextTertiary}; --grid: ${td.colorBorderSecondary}; color: ${td.colorText}; }
.page { width: 1200px; box-sizing: border-box; padding: 16px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; align-items: start; }
.cell { background: var(--cell-bg); border-radius: 8px; padding: 12px 14px 14px; min-width: 0; }
.span2 { grid-column: span 2; } .span3 { grid-column: span 3; }
.lbl { font-size: 11px; line-height: 14px; letter-spacing: .06em; text-transform: uppercase; color: var(--lbl); margin-bottom: 10px; font-weight: 600; }
.row { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin-bottom: 10px; }
.rl { font-size: 11px; line-height: 14px; color: var(--lbl); width: 60px; flex: none; }
.smp { display: inline-block; vertical-align: middle; } .smp.blk { display: block; }
.pp-row { display: flex; gap: 16px; flex-wrap: wrap; }
.ssr-portal { position: relative; }
.ssr-portal > .ant-select-dropdown, .ssr-portal > .ant-dropdown { position: relative !important; inset: auto !important; left: 0 !important; top: 4px !important; }
.spl { display: flex; align-items: center; justify-content: center; height: 100%; }
/* gallery-only: the Sider trigger is position:fixed (viewport bottom) by design; pin it to its sider here */
.cell .ant-layout-sider-trigger { position: absolute !important; }
.states .srow { display: grid; grid-template-columns: 130px repeat(5, minmax(0, 1fr)); align-items: center; gap: 8px; min-height: 44px; padding: 4px 0; border-bottom: 1px dashed var(--grid); }
.states .srow.head { min-height: 20px; font-size: 11px; color: var(--lbl); text-transform: uppercase; letter-spacing: .06em; }
.states .srow > .rl { width: auto; }
`;

const themeScript = `
document.body.className = location.hash === '#dark' ? 'dark' : 'light';
window.addEventListener('hashchange', () => { document.body.className = location.hash === '#dark' ? 'dark' : 'light'; fixups(); });
// Emulate what antd computes in effects after mount (SSR cannot): tab ink bar position,
// avatar text scale, Form.Item help list. Mirrors rc-tabs useIndicator / Avatar / ErrorList.
function fixups() {
  for (const bar of document.querySelectorAll('.ant-tabs-ink-bar')) {
    const nav = bar.closest('.ant-tabs-nav-list');
    const tab = nav && nav.querySelector(':scope > .ant-tabs-tab-active');
    if (!tab || !tab.offsetWidth) continue;
    const vertical = bar.closest('.ant-tabs-left, .ant-tabs-right');
    if (vertical) { bar.style.top = (tab.offsetTop + tab.offsetHeight / 2) + 'px'; bar.style.height = tab.offsetHeight + 'px'; bar.style.transform = 'translateY(-50%)'; }
    else { bar.style.left = (tab.offsetLeft + tab.offsetWidth / 2) + 'px'; bar.style.width = tab.offsetWidth + 'px'; bar.style.transform = 'translateX(-50%)'; }
  }
  for (const s of document.querySelectorAll('.ant-avatar-string')) {
    const av = s.parentElement; if (!av.offsetWidth) continue;
    const gap = 4, nw = av.offsetWidth, cw = s.offsetWidth;
    const scale = gap * 2 < nw && nw - gap * 2 < cw ? (nw - gap * 2) / cw : 1;
    s.style.opacity = ''; s.style.transform = 'scale(' + scale + ')';
  }
  const HELP = { Username: 'error|Please input your username!', Warning: 'warning|Should be combination of numbers & alphabets' };
  for (const item of document.querySelectorAll('.ant-form-item-with-help')) {
    const lab = item.querySelector('.ant-form-item-label label');
    const help = lab && HELP[lab.textContent.trim()];
    if (item.querySelector('.ant-form-item-explain') || !help || !item.offsetWidth) continue;
    const [status, text] = help.split('|');
    const ctl = item.querySelector('.ant-form-item-control');
    const hash = [...item.classList].filter((c) => c.startsWith('css-')).join(' ');
    let add = ctl.querySelector('.ant-form-item-additional');
    if (!add) { add = document.createElement('div'); add.className = 'ant-form-item-additional'; ctl.appendChild(add); }
    const mb = parseInt(getComputedStyle(item).marginBottom, 10) || 24;
    add.style.minHeight = mb + 'px';
    add.insertAdjacentHTML('afterbegin', '<div class="ant-form-item-explain ant-form-item-explain-connected ' + hash + '" role="alert"><div class="ant-form-item-explain-' + status + '">' + text + '</div></div>');
    item.insertAdjacentHTML('beforeend', '<div class="ant-form-item-margin-offset" style="margin-bottom:-' + mb + 'px"></div>');
  }
}
fixups();
`;

// Forces :hover/:active/:focus-visible on states.html (pseudo-classes were rewritten to classes).
// hover/active go on the target and its ancestors (like a real pointer); focus on the target,
// focus-within on its ancestors.
const forceScript = `
for (const w of document.querySelectorAll('.smp[data-s]')) {
  const s = w.dataset.s;
  if (w.dataset.add) for (const spec of w.dataset.add.split('|')) {
    const [cls, sel] = spec.split('@');
    for (const el of w.querySelectorAll(sel)) el.classList.add(...cls.split(' '));
  }
  if (s === 'rest' || s === 'disabled') continue;
  const tgt = w.dataset.t ? w.querySelector(w.dataset.t) : w.firstElementChild;
  if (!tgt) { console.warn('no target', w.dataset.p, w.dataset.t); continue; }
  const chain = [];
  for (let e = tgt; e && e !== w; e = e.parentElement) chain.push(e);
  if (s === 'hover') chain.forEach((e) => e.classList.add('is-hover'));
  if (s === 'active') chain.forEach((e) => e.classList.add('is-hover', 'is-active'));
  if (s === 'focus') { tgt.classList.add('is-focus', 'is-focus-visible'); chain.forEach((e) => e.classList.add('is-focus-within')); }
}
`;

function rewriteStates(css) {
  return css
    .replace(/:focus-visible/g, '.is-focus-visible')
    .replace(/:focus-within/g, '.is-focus-within')
    .replace(/:focus(?![-\w])/g, '.is-focus')
    .replace(/:hover/g, '.is-hover')
    .replace(/:active(?![-\w])/g, '.is-active');
}

function render(Comp) {
  const cache = createCache();
  const body = renderToString(
    <StyleProvider cache={cache}>
      <div className="theme" data-theme="light">
        <ConfigProvider><Comp dark={false} /></ConfigProvider>
      </div>
      <div className="theme" data-theme="dark">
        <ConfigProvider theme={{ algorithm: theme.darkAlgorithm }}><Comp dark /></ConfigProvider>
      </div>
    </StyleProvider>,
  );
  return { body, css: extractStyle(cache) };
}

function html(title, antdCss, body, scripts) {
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>${title}</title>
<style id="antd-reset">${resetCss}</style>
<style id="gallery-chrome">${chromeCss}</style>
${antdCss}
</head><body class="light">
${body}
<script>${scripts}</script>
</body></html>
`;
}

const g = render(Gallery);
fs.writeFileSync(path.join(outDir, 'gallery.html'), html('antd 6.7.2 gallery', g.css, g.body, themeScript));
fs.writeFileSync(path.join(outDir, 'antd-extracted.css.html'), g.css);
const s = render(States);
fs.writeFileSync(path.join(outDir, 'states.html'), html('antd 6.7.2 forced states', rewriteStates(s.css), s.body, themeScript + forceScript));
console.log('gallery.html', g.body.length + g.css.length, 'bytes; states.html', s.body.length + s.css.length, 'bytes');
