// Helpers for Blueprint reference pages (see ../README.md).
//
// A page module calls mount(Page). Page is rendered twice, once in a light
// container and once in a `.bp6-dark` container; render.cjs shows one theme at
// a time (#dark) and probes the <P> samples of the visible one.
import React from 'react';
import { createRoot } from 'react-dom/client';
import { Icons, getIconPaths } from '@blueprintjs/icons';

// A grid cell with a caption.
export const Cell = ({ title, span = 1, children, style }) => (
  <section className={`cell span${span}`} style={style}>
    <div className="lbl">{title}</div>
    {children}
  </section>
);

// A labelled row of samples.
export const Row = ({ label, children, style }) => (
  <div className="row" style={style}>
    {label ? <span className="rl">{label}</span> : null}
    {children}
  </div>
);

// A probe sample: everything inside is measured by render.cjs.
//   id     probe id (unique per page; reuse it with different `s` for states)
//   s      forced state on the -states page: rest | hover | active | focus | disabled
//   t      CSS selector of the element that gets the state (default: first child)
//   add    extra classes to add first: "cls1 cls2@selector|cls3@selector"
//   block  display:block instead of inline-block
export const P = ({ id, s, t, add, block, children, style }) => (
  <span className={block ? 'smp blk' : 'smp'} data-p={id} data-s={s} data-t={t} data-add={add} style={style}>
    {children}
  </span>
);

// On the -states page, :hover/:active/:focus(-visible/-within) were rewritten to
// .is-* classes; apply them to each sample's target (hover/active also go on
// the target's ancestors inside the sample, like a real pointer).
function forceStates() {
  for (const w of document.querySelectorAll('.smp[data-s]')) {
    const s = w.dataset.s;
    if (w.dataset.add) {
      for (const spec of w.dataset.add.split('|')) {
        const [cls, sel] = spec.split('@');
        for (const el of sel ? w.querySelectorAll(sel) : [w.firstElementChild]) el.classList.add(...cls.split(' '));
      }
    }
    if (s === 'rest' || s === 'disabled') continue;
    const tgt = w.dataset.t ? w.querySelector(w.dataset.t) : w.firstElementChild;
    if (!tgt) {
      console.warn('no target', w.dataset.p, w.dataset.t);
      continue;
    }
    const chain = [];
    for (let e = tgt; e && e !== w; e = e.parentElement) chain.push(e);
    if (s === 'hover') chain.forEach((e) => e.classList.add('is-hover'));
    if (s === 'active') chain.forEach((e) => e.classList.add('is-hover', 'is-active'));
    if (s === 'focus') {
      tgt.classList.add('is-focus', 'is-focus-visible');
      chain.forEach((e) => e.classList.add('is-focus-within'));
    }
  }
}

export async function mount(Page) {
  // Icons render as SVG paths that Blueprint loads on demand; load them all
  // up front from the bundled path tables.
  Icons.setLoaderOptions({ loader: async (name, size) => getIconPaths(name, size) });
  await Icons.loadAll();
  const root = createRoot(document.getElementById('root'));
  root.render(
    <>
      <div className="theme" data-theme="light">
        <div className="page">
          <Page dark={false} />
        </div>
      </div>
      <div className="theme bp6-dark" data-theme="dark">
        <div className="page">
          <Page dark />
        </div>
      </div>
    </>,
  );
  // Let React commit and Blueprint's popovers position themselves.
  await new Promise((r) => setTimeout(r, 300));
  if (window.__STATES__) forceStates();
  window.__ready = true;
}
