# Blueprint reference harness

Renders real `@blueprintjs/*` React components in headless Chrome and dumps their computed styles,
so Facet.Blueprint controls can be checked against Blueprint's own CSS. Output feeds
`docs/blueprint-spec.md`; renders go to `screenshots/`.

## Setup (once, outside the repo)

```sh
mkdir -p "$BP_DIR" && cd "$BP_DIR" && npm init -y
npm i @blueprintjs/core@6 @blueprintjs/icons@6 @blueprintjs/select@6 @blueprintjs/datetime@6 \
      react@19 react-dom@19 puppeteer-core@24 esbuild
```

Chrome is expected at `/opt/google/chrome/chrome` (override with `CHROME=`).

## Run

```sh
BP_DIR=/path/with/node_modules node tools/blueprint-reference/render.cjs page.jsx /tmp/out [--width=1200]
node tools/ant-reference/fmt.cjs /tmp/out '^datepicker$' 'rdp-day'        # computed styles per state
```

`render.cjs` bundles the page with esbuild, writes `page.html` and `states.html` to the output
directory, and renders both in the light and the dark theme: `light.png`, `dark.png`,
`states-light.png`, `states-dark.png`, `probe-light.json`, `probe-dark.json`.

## Writing a page

A page is a JSX module that imports Blueprint and the helpers from `bp-harness`
([`src/harness.jsx`](src/harness.jsx)) and calls `mount(Page)`; see [`src/sample.jsx`](src/sample.jsx).

- `Page` is rendered twice, in a light container and in a `.bp6-dark` one, inside a 3-column grid
  (`<Cell title span>` for grid cells, `<Row label>` for rows).
- `<P id="…">` marks a probe sample: every element inside it is measured. Give it `s="hover"`,
  `"active"`, `"focus"` or `"disabled"` (and `t="<selector>"` for the element that receives the
  state) to force that state on `states.html`, where `:hover`, `:active` and `:focus(-visible/-within)`
  are rewritten to `.is-*` classes. `add="cls@selector"` adds classes first.
- Render popovers inline so they are measured with the page: `popoverProps={{ isOpen: true,
  usePortal: false }}` (Select family), `usePortal={false}` (Popover, Tooltip, Overlay2).
- Icons are loaded from the bundled SVG path tables before mounting; date-fns' `en-US` locale is
  bundled statically (Blueprint normally imports locales lazily).
- Chrome reports some Blueprint 6 colors as `oklch()` / `color(srgb …)`; `fmt.cjs` converts them to
  `#rrggbb/NN%`.

No Blueprint UI font is installed on a typical Linux box, so text falls back to the system sans-serif;
compare metrics (heights, paddings, radii), not glyph widths.
