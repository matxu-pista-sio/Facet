# antd reference harness

Builds static Ant Design 6 reference pages with React SSR, renders them with headless Chrome and
dumps computed styles. Output feeds `docs/ant-spec.md`; renders go to `screenshots/`.

## Setup (once, outside the repo)

```sh
mkdir -p "$ANTD_DIR" && cd "$ANTD_DIR"
npm i antd@6.7.2 react@19 react-dom@19 @ant-design/colors @ant-design/icons puppeteer-core@24 esbuild
npm i @ant-design/cssinjs@~2.1.2   # must dedupe to antd's own pinned copy (see below)
```

Chrome is expected at `/opt/google/chrome/chrome` (override with `CHROME=`).

## Run

```sh
ANTD_DIR=/path/with/node_modules OUT_DIR=/tmp/antd-ref sh tools/ant-reference/run.sh   # all steps
# steps: build | tokens | probe | shots
node tools/ant-reference/fmt.cjs "$OUT_DIR" '^btn\.primary$'              # computed styles per state
node tools/ant-reference/fmt.cjs "$OUT_DIR" '^g\.sel\.open$' 'select-item' --themes=dark
```

Outputs in `$OUT_DIR`: `gallery.html`, `states.html` (both themes, `#dark` toggles), `light.png`,
`dark.png`, `states-light.png`, `states-dark.png`, `tokens-*.json`, `component-tokens.json`,
`palettes.json`, `probe-{light,dark}.json` (≈17 MB each, every element's computed style).

## Files

- `src/gallery.jsx` – `Gallery` (all components) and `States` (forced-state grid). `<P id=…>` wraps
  probe samples; `data-s` = state, `data-t` = element that receives the pointer/focus, `data-add` =
  JS-state classes to add (e.g. `ant-select-focused`).
- `src/build.jsx` – SSR + `extractStyle`, writes the two pages; `states.html` gets the CSS with
  pseudo-classes rewritten to `.is-hover/.is-active/.is-focus(-visible|-within)`.
- `src/patch.cjs` – SSR shims: `@rc-component/portal` renders inline, rc-select's `useOpen` honours
  `open` on the server (both normally render nothing during SSR).
- `tokens.cjs`, `probe.cjs`, `shot.cjs`, `fmt.cjs`, `run.sh` – token dump, computed-style probe,
  screenshots, pretty-printer, driver.

## Gotchas

- If the top-level `@ant-design/cssinjs` differs from the copy nested in `antd/node_modules`, global
  token CSS variables silently go missing from `extractStyle` (two StyleContexts).
- Headless Chrome reports `(hover:none)`; antd gates some styles on `(hover:hover) and (pointer:fine)`
  and shows the Select clear icon permanently under `(hover:none)`. Probe/shot pass
  `--blink-settings=primaryHoverType=2,…` and set the viewport only once (a second
  `setViewport()` resets the emulation).
- Effects that SSR cannot run are emulated in the page (`fixups()`): tab ink bar, avatar text
  scale, Form.Item help; table row hover is a JS class in rc-table, so it is not forced.
