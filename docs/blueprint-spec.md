# Blueprint v6 (@blueprintjs/core 6.23.3) → Qt Quick style spec

Source of truth: values below were **computed by Chrome 148** from `@blueprintjs/core` `lib/css/blueprint.css`
(v6 uses `color-mix()` and relative `oklch(from …)` colors heavily, so the SCSS alone does not give the final
values). Hover/pressed/focus states were forced by rewriting the pseudo-classes to classes. This file is
the reference every Facet.Blueprint control is checked against.

Notation: `#rrggbb` opaque; `#rrggbb/NN%` = alpha NN% (QML: `Qt.rgba(r,g,b,NN/100)` or `"#AARRGGBB"`);
`—` = transparent. Shadow layers `x y blur spread color`, `inset` marks inner shadows, listed **top-most
first** (CSS order). `L:` light, `D:` dark (`.bp6-dark` ancestor). px everywhere; DPR 1.

---------------------------------------------------------------------------------------------------
## 0. Palette (`--bp-palette-*`, identical in both themes)

| name | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| dark-gray | #1c2127 | #252a31 | #2f343c | #383e47 | #404854 | |
| gray | #5f6b7c | #738091 | #8f99a8 | #abb3bf | #c5cbd3 | |
| light-gray | #d3d8de | #dce0e5 | #e5e8eb | #edeff2 | #f6f7f9 | |
| blue | #184a90 | #215db0 | #2d72d2 | #4c90f0 | #8abbff | #99c4ff |
| green | #165a36 | #1c6e42 | #238551 | #32a467 | #72ca9b | #7cd7a2 |
| orange | #77450d | #935610 | #c87619 | #ec9a3c | #fbb360 | #f5c186 |
| red | #8e292c | #ac2f33 | #cd4246 | #e76a6e | #fa999c | #ffa1a4 |

black `#111418`, white `#ffffff`. (Extended hues vermilion/rose/violet/indigo/cerulean/turquoise/forest/
lime/gold/sepia also exist; see `:root` in blueprint.css or `blueprintjs-colors/package/lib/cjs/colors.js`.)

Intent tokens (same both themes): default rest/hover/active/disabled = gray1/dark-gray5/dark-gray4/gray3;
primary = blue3 / blue2 / blue1; success = green3/green2/green1; warning = orange3/orange2/orange1;
danger = red3/red2/red1; foreground = white (warning foreground = `#111418`).
**Warning solid fill is NOT orange3**: buttons use `#fbb360` (orange5), tags `#ffb261`, toast `#fbb360`.

## 1. Base tokens

| token | value |
|---|---|
| font family | `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Oxygen, Ubuntu, Cantarell, "Open Sans", "Helvetica Neue", blueprint-icons-16, sans-serif` |
| mono | `monospace` (TextArea uses monospace!) |
| font size | small 12, **regular 14**, large 16; x-small 10; code 12/13/14 |
| headings h1–h6 | 36/40, 28/32, 22/25, 18/21, 16/19, 14/16 (size/line-height), weight 600, margin-bottom 12 |
| weights | regular 400, bold 600 (no 700 anywhere) |
| line-height | 1.28581 (14px → 18.0px; 12px → 15.43; 16px → 20.57); large 1.5 |
| radius | 4 (everything); skeleton 2; tags.round / inputs.round = pill |
| spacing unit | 4 (`--bp-surface-spacing`); grid 10 |
| heights | small 24, regular 30, large 40 (buttons & inputs); "smaller" 20 (tags) ; navbar 50 |
| icon sizes | 16 (standard), 20 (large) |
| transition | 100 ms `cubic-bezier(0.4, 1, 0.75, 0.9)` (ease); bounce `cubic-bezier(0.54,1.12,0.38,1.11)`; layout things 200 ms |
| text | L `#1c2127`  D `#f6f7f9`; muted L `#5f6b7c` D `#abb3bf`; disabled L `#5f6b7c/60%` D `#abb3bf/60%`; link L `#215db0` D `#8abbff` |
| intent text (callouts, menu items, minimal tags…) | L primary #215db0, success #1c6e42, warning #935610, danger #ac2f33 · D #8abbff, #72ca9b, #fbb360, #fa999c (pressed: L blue1/green1/orange1/red1, D blue6/green6/orange6/red6) |
| icon default color | L `#5f6b7c` D `#abb3bf` (inside controls); plain body icons inherit text color |
| app background | L `#f6f7f9` (light-gray5) or white; D `#1c2127` (dark-gray1) — gallery uses these |
| surface border | default L `#5f6b7c/12%` D `#ffffff/20%`; strong L `#5f6b7c/25%` D `#ffffff/30%` |
| divider lines | L `#111418/15%` D `#ffffff/20%` |
| selection | `rgba(125,188,255,0.6)` |
| z | content 10, overlay 20, dialog header 30 |

### Elevation shadows (Card, Popover, Dialog, Navbar …)

| | light | dark (always plus bg `#252a31` on Card) |
|---|---|---|
| 0 | `0 0 0 1 #000/15%`, `0 0 5 0 #000/2%` | `inset 0 0 0 1 #fff/20%`, `0 0 10 0 #000/20%` |
| 1 | `0 0 0 1 #000/10%`, `0 1 3 0 #000/10%`, `0 1 2 -1 #000/10%` | `inset 0 0 0 1 #fff/20%`, `0 1 10 0 #000/20%`, `0 1 10 -1 #000/20%`, `inset 0 0 .5 0 #fff/30%`, `inset 0 .5 0 0 #fff/8%` |
| 2 | `0 0 0 1 #000/10%`, `0 4 6 -4 #000/10%`, `0 10 15 -3 #000/10%` | `inset 0 0 0 1 #fff/20%`, `0 4 6 -4 #000/50%`, `0 10 30 -5 #000/50%`, + the two .5px insets |
| 3 | `0 0 0 1 #000/10%`, `0 20 25 -5 #000/10%`, `0 10 15 -3 #000/10%` | `inset 0 0 0 1 #fff/20%`, `0 20 25 -5 #000/30%`, `0 10 30 -5 #000/30%`, + .5px insets |
| 4 | `0 0 0 1 #000/10%`, `0 25 50 -12 #000/30%` | `inset 0 0 0 1 #fff/20%`, `0 25 60 -12 #000/85%`, + .5px insets |

Light uses an **outer** 1px ring (spread 1); dark uses an **inset** 1px white ring. The ".5px insets" are a
hair highlight (`inset 0 0 0.5 0 #fff/30%` + `inset 0 0.5 0 0 #fff/8%`) — approximable by a 1px top line.

## 2. Focus indicator

* Global `:focus` → `outline: 2px solid` L `#215db0/75.2%` (= rgba(33,93,176,.752)), D `#8abbff/75.2%`,
  **outline-offset 2px** (outside the control, follows border-radius → corner radius 4+2 = 6).
  Applies to Button (all variants), Tab, Slider handle, Checkbox/Radio/Switch indicator (ring around the
  16×16 box / 28×16 track), Tree node, Menu item, etc.
* Text inputs/TextArea **do not** use the outline: focus = box-shadow ring (see §5).
* `FocusStyleManager.onlyShowFocusOnTabs()` adds `.bp6-focus-disabled` → no ring for mouse focus.
  ⇒ In QML use `visualFocus`, not `activeFocus`.
* Inside ButtonGroup / ControlGroup the focused child gets z-index 5 (above siblings' borders).

## 3. Button (`.bp6-button`)

Geometry (computed, any intent):

| size | height = min-h | min-w | padding (v h) | font | icon | gap |
|---|---|---|---|---|---|---|
| small `.bp6-small` | 24 | 24 | 0 8 | 14 | 16 | 8 |
| regular | 30 | 30 | 4 8 | 14 | 16 | 8 |
| large `.bp6-large` | 40 | 40 | 4 16 | 16 | 16 (still 16!) | 8 |

* Layout: inline-flex row, centered; each child has `margin-right 8` except the last → gap 8 between
  icon / text / right icon. Text span height 16 (line-height normal). Icon-only button = square (30×30,
  padding ignored because min-width = height; `:empty` → padding 0).
* Radius 4; font weight 400 (**not** bold); text-align left; `.bp6-fill` → width 100%, text grows
  (`.bp6-align-left/right` positions text when filled).
* **Outlined uses a real 1px CSS border** (adds 2 px to the width: 82.5 vs 80.5); solid uses an inset
  box-shadow ring instead (no layout change). Minimal has neither.
* **No transitions** on buttons in v6 (state changes are instant).
* Loading (`.bp6-loading`): content hidden (visibility), 20px Spinner (stroke 16/116 → ≈2.8px) centered.
* Font: Blueprint does not set `font-family` on `<button>` (relies on normalize.css `inherit`) — use the
  base family.
* `.bp6-active` == pressed look (used for toggled/selected buttons).

Colors — cell = `background · text · icon` (icon omitted when equal to text). Focus = rest colors + §2 ring.

**Light**

| intent/variant | rest | hover | pressed | disabled |
|---|---|---|---|---|
| none solid | #f7f8f8 · #1c2127 · #5f6b7c | #eeeff0 · #1c2127 · #5f6b7c | #dfe0e2 · #1c2127 · #5f6b7c | #8f99a8/20% · #5f6b7c/60% |
| none minimal/outlined | — · #1c2127 · #5f6b7c | #404854/8% · #1c2127 · #5f6b7c | #383e47/16% · #1c2127 · #5f6b7c | — · #5f6b7c/60% |
| primary solid | #2d72d2 · #fff | #215db0 · #fff | #184a90 · #fff | #2d72d2/50% · #fff/60% |
| primary min/outl | — · #215db0 | #2d72d2/15% · #215db0 | #2d72d2/30% · #184a90 | — · #215db0/50% |
| success solid | #238551 · #fff | #1c6e42 · #fff | #165a36 · #fff | #238551/50% · #fff/60% |
| success min/outl | — · #1c6e42 | #238551/15% · #1c6e42 | #238551/30% · #165a36 | — · #1c6e42/50% |
| warning solid | #fbb360 · #111418 | #e39d4e · #111418 | #b27534 · #111418 | #c87619/40% · #111418/60% |
| warning min/outl | — · #935610 | #fbb360/15% · #935610 | #fbb360/30% · #77450d | — · #935610/40% |
| danger solid | #cd4246 · #fff | #ac2f33 · #fff | #8e292c · #fff | #cd4246/50% · #fff/60% |
| danger min/outl | — · #ac2f33 | #cd4246/15% · #ac2f33 | #cd4246/30% · #8e292c | — · #ac2f33/50% |

**Dark**

| intent/variant | rest | hover | pressed | disabled |
|---|---|---|---|---|
| none solid | #303740 · #ffffff · #abb3bf | #252a31 · #f7f8f8 · #abb3bf | #1d2126 · #f7f8f8 · #abb3bf | #8f99a8/4% · #abb3bf/60% |
| none minimal/outlined | — · #ffffff · #abb3bf | #5f6b7c/24% · #fff · #abb3bf | #5f6b7c/49% · #fff · #abb3bf | — · #abb3bf/60% |
| primary solid | #2d72d2 · #fff | #215db0 · #fff | #184a90 · #fff | #2d72d2/50% · #fff/30% |
| primary min/outl | — · #95b8eb | #2d72d2/20% · #8dacd9 | #2d72d2/30% · #86a1c8 | — · #95b8eb/50% |
| success solid | #238551 · #fff | #1c6e42 · #fff | #165a36 · #fff | #238551/50% · #fff/30% |
| success min/outl | — · #8fbd9e | #238551/20% · #88af95 | #238551/30% · #82a38d | — · #8fbd9e/50% |
| warning solid | #fbb360 · #111418 | #e39d4e · #111418 | #b27534 · #111418 | #c87619/40% · #111418/50% |
| warning min/outl | — · #e5b790 | #fbb360/20% · #c7a485 | #fbb360/30% · #b79980 | — · #e5b790/50% |
| danger solid | #cd4246 · #fff | #ac2f33 · #fff | #8e292c · #fff | #cd4246/50% · #fff/30% |
| danger min/outl | — · #ec9f9b | #cd4246/20% · #da948f | #cd4246/30% · #c88e8a | — · #ec9f9b/50% |

(Dark minimal text = `color-mix(in oklch, intent-{rest|hover|active} 51%, white)`; it gets *darker* on
hover/press, not lighter.) Solid intent fills are identical in both themes.

Box-shadow / border layers:

| variant | light | dark |
|---|---|---|
| solid rest/focus | `inset 0 0 0 1 #454e5b/32.5%`, `0 1 2 0 #111418/10%` | `inset 0 0 0 1 #fff/10%`, `0 1 2 0 #111418/20%` |
| solid hover | same ring, drop `#111418/20%` | ring, drop: none-intent `/40%`, intents `/20%` |
| solid pressed | same ring, drop `#111418/20%` | ring, drop `#111418/40%` |
| solid disabled | none | none |
| outlined border (rest/hover/pressed) | none: `#5f6b7c/25%`; intents: intent-text color `/60%` (#215db0, #1c6e42, #935610, #ac2f33) | none: `#fff/30%`; intents: dark text color `/60%` (#95b8eb, #8fbd9e, #e5b790, #ec9f9b) |
| outlined disabled border | none `#5f6b7c/12%`, intents text`/20%` | none `#fff/20%`, intents text `/20%` |

### ButtonGroup (`.bp6-button-group`)
* Children overlap: `margin-right: -1px` (vertical: `margin-bottom: -1px`); 3×30 buttons → 88 wide.
* Radius only on outer corners (first `4 0 0 4`, last `0 4 4 0`, vertical `4 4 0 0` / `0 0 4 4`, middle 0).
* z-index (so the hovered/pressed border wins the shared 1px): disabled 3, rest 4, focus 5, hover 6, pressed 7; intent buttons +5 (9/10/11/12).
* `.bp6-minimal` group: no negative margins, every child keeps radius 4, minimal buttons.
* `.bp6-fill` stretches children equally; `.bp6-vertical` column.

### ControlGroup (`.bp6-control-group`)
* Row, **gap 2px** between children (input has margin-right 2 — not merged like ButtonGroup).
* Children keep their full radius 4 (computed; v6 does not square inner corners). z-index: inputs 2, buttons 4/9 (intent), focused input 14.
* `.bp6-fill` → children flex 1 1 auto; `.bp6-vertical` column, gap 2.

## 4. Typography helpers
`.bp6-text-muted`, `.bp6-text-disabled`, `.bp6-code`: 12px mono (11.67 computed), padding 2 4, radius 4,
L bg `#fff/70%` fg `#5f6b7c` shadow `inset 0 0 0 1 #111418/20%`; D bg `#111418/30%` fg `#abb3bf`
shadow `inset 0 0 0 1 #fff/20%`. Running-text `p` margin-bottom 8.

## 5. Text input (`.bp6-input`), InputGroup, TextArea

| | light | dark |
|---|---|---|
| bg | #ffffff | #111418/30% (translucent!) |
| text | #1c2127 | #f6f7f9 |
| placeholder | #5f6b7c/60% (≈ disabled text) | #abb3bf/60% |
| rest shadow | `inset 0 0 0 1 #111418/20%`, `inset 0 1 1 0 #111418/30%` | `inset 0 0 0 1 #fff/20%`, `inset 0 -1 1 0 #fff/30%` (highlight at **bottom**) |
| hover | identical to rest | identical |
| focus | `inset 0 0 0 1 #215db0/75.2%`, `0 0 0 1 #215db0/75.2%`, `inset 0 1 1 0 #111418/20%` | `inset 0 0 0 1 #8cbbff/75.2%`, `0 0 0 1 #8cbbff/75.2%` |
| intent rest (ring replaces neutral ring) | `inset 0 0 0 1 <intent3>` + `inset 0 1 1 0 #111418/30%` | `inset 0 0 0 1 <intent4>` (#4d90f0 #33a467 #ef9841 #e76b69) + both neutral rest layers |
| intent focus | `inset 0 0 0 1 <i3>/75.2%`, `0 0 0 2 <i3>/75.2%` (**2px outer**), `inset 0 1 1 0 #111418/20%` | same with intent4, + neutral rest layers |
| disabled | bg #d3d8de/50%, text #5f6b7c/60%, no shadow | bg #404854/50%, text #abb3bf/60% |
| read-only | shadow `inset 0 0 0 1 #5f6b7c/12%` only | `inset 0 0 0 1 #111418/40%` |

Focus ring = 1px inside + 1px outside (2px total straddling the edge), no outline. transition
box-shadow 100ms ease. Geometry: height 30/24/40 (small/large), padding 0 8, font 14/12/16,
line-height = height, radius 4 (`.bp6-round` → radius = height). Default width ~ 180+padding (inline).

**InputGroup** (`.bp6-input-group`, position relative):
* left icon: absolute at (7,7) regular, (4,4) small, (12,12) large; color L #5f6b7c D #abb3bf.
* input padding-left/right becomes 30 / 24 / 40 when there is a left element / right action.
* `.bp6-input-action` (right element): absolute right 0, size 30×30 (24, 40); contained button is minimal
  **24×24 with margin 3** (small: 20×20 m2; large: 30×30 m5), icon color muted (#5f6b7c / #abb3bf).

**TextArea** (`.bp6-input.bp6-text-area`): padding 8, font **monospace** 14 (v6 default), line-height
18, min height ~52 (2 rows+padding), resize grip native; same shadows/focus as input; `max-width 100%`.

**NumericInput**: ControlGroup [InputGroup (input z2, margin-right 2), ButtonGroup.vertical.fixed]. Stepper
buttons are 30 wide, **15.5 high each**, overlapping 1px (margin-bottom −1), radius `4 4 0 0`/`0 0 4 4`,
icons chevron-up / chevron-down 16px (centered, margin 0 −7 to fit). Large: 40 wide / 20.5 high.

## 6. HTMLSelect (`.bp6-html-select > select + .bp6-icon`)
* Select styled exactly like a **solid default Button** (bg #f7f8f8/#303740, same ring/shadows, hover
  #eeeff0/#252a31, pressed #dfe0e2/#1d2126), height 30, padding `0 24 0 8`, radius 4, font 14.
* Caret icon `double-caret-vertical` 16px absolute right 8, top 7 (large: right 12, top 12, padding-right 28,
  height 40, font 16); color muted; pointer-events none.
* Disabled: bg L #d3d8de/50% (D #8f99a8/4%), text disabled; L also `opacity .7` on select.
* `.bp6-minimal`: no bg, no shadow, hover/pressed like minimal button.

## 7. Checkbox / Radio / Switch (`label.bp6-control > input.bp6-control-input + span.bp6-control-indicator + text`)

Common: label is block, `margin-bottom 8`, `padding-left 24` (indicator 16 + gap 8), font 14, line 18.
Indicator: inline-block 16×16, **margin-top −3 (vertical-align middle)**, margin-right 8, margin-left −24.
`.bp6-inline` → inline-block, margin-right 20. `.bp6-align-right` → indicator floats right, label
padding-right 24, indicator margin-top 1. Large: label font 16, indicator 20×20, padding-left 28.
Native input is `opacity 0; position absolute; z −1`.

| state (indicator) | light | dark |
|---|---|---|
| unchecked rest | bg —; shadow `inset 0 0 0 1 #738091` (gray2) | shadow `inset 0 0 0 1 #8f99a8` (gray3) |
| unchecked hover (label hovered) | bg #8f99a8/15% | same |
| unchecked pressed (input :active) | bg #8f99a8/30% | same |
| unchecked disabled | bg #8f99a8/15%, **no ring**, glyph opacity .5 | same |
| checked/indeterminate rest | bg #2d72d2; ring `inset 0 0 0 1 #111418/20%` | ring `inset 0 0 0 1 #fff/10%` |
| checked hover | bg #215db0 | same |
| checked pressed | bg #184a90 (ring becomes gray2) | same |
| checked disabled | bg #2d72d2/50%, no ring, glyph #fff/60% × opacity .5 | same |
| focus | outline §2 around indicator (offset 2) | |

* Checkbox radius 4. Tick = white mask of SVG path (16-unit viewBox) `M11.72 4.72a.75.75 0 1 1 1.06 1.06l-5.5 5.5a.75.75 0 0 1-1.06 0l-3-3a.75.75 0 1 1 1.06-1.06l2.47 2.47z`;
  indeterminate dash `M11.5 7.25a.75.75 0 0 1 0 1.5h-7a.75.75 0 0 1 0-1.5z`. Glyph fills the 16 box
  (scales to 20 in large). Uses **`mask` + background white**, i.e. tick color = white.
* Radio radius 50%; checked dot = `radial-gradient(#fff, #fff 28%, transparent 32%)` → white dot
  Ø ≈ 4.5–5 px (28–32% of the 8px radius) with 0.6px soft edge.
* Label text color: L #1c2127 / D #f6f7f9; disabled label (`.bp6-disabled`) #5f6b7c/60% / #abb3bf/60%.

**Switch**: label padding-left 36; track 28×16 (min-width 28 = 1.75em), radius 28 (pill),
margin-left −36. Large: track 35×20, padding-left 43.
* Knob (`::before`): 12×12 circle, white `#ffffff`, shadow `0 0 0 1 #111418/50%` (outer 1px dark ring),
  inset 2 from the track edge: left 2 (off) → left 14 (on) (= track − 14); large 16×16, left 2 → 17.
  transition `left 100ms ease`; track `background-color 100ms ease`.
* Track colors (both themes identical): off #8f99a8/30%, off hover /40%, off pressed /50%, off disabled /15%;
  on #2d72d2, hover #215db0, pressed #184a90, on disabled #2d72d2/50%.
* Disabled knob: bg #fff/80% (off) or #fff/50% (on), **no ring**.
* Inner text (`.bp6-switch-inner-text`): font 0.7em (11.2px), white on checked / text color on off,
  track auto-widens: margin 0.5em/1.2em around label (e.g. "on" → 39.6 wide).

## 8. Slider (`.bp6-slider`)
* Root height 40, min-width 150; track at **top 5**, height 6, radius 4 (track bg itself transparent).
* Segments (`.bp6-slider-progress`): unfilled L #5f6b7c/20% D #111418/50%; filled = intent rest
  (#2d72d2 default for primary). Segments are absolute inside the track.
* Handle: 16×16 **square, radius 4** (not round!), top 0 (centered on track: 5+3−8=0), L bg #f7f8f8
  shadow `0 0 0 1 #111418/50%`, `0 1 1 0 #111418/50%`; hover bg #eeeff0 + `0 1 2 0 #111418/60%`;
  pressed bg #dfe0e2 shadow = button pressed ring. D: bg #abb3bf, shadow `inset 0 0 0 1 #fff/10%`,
  `0 1 2 0 #111418/20%`; hover bg #8f99a8 (/40% drop); pressed #abb3bf. Focus outline §2. Disabled root
  opacity .5, handle L #c5cbd3 D #5f6b7c no shadow.
* Axis labels: font 12, line 12, padding 2 4, text color default, centered under the value
  (translate −50%), top 20 (i.e. y 20–36).
* Handle value label (`.bp6-slider-handle .bp6-slider-label`, shown while dragging / always for
  RangeSlider): tooltip-like box, L bg #404854 fg #f6f7f9, D bg #e5e8eb fg #404854, radius 4,
  padding 2 4, font 12, below handle (y 20), shadow L elevation-3 / D `0 2 4 0 #111418/40%`, `0 8 24 0 #111418/40%`.
* Vertical: root 40 wide × 150, track at left 5 width 6; labels to the right (x 20).

## 9. ProgressBar (`.bp6-progress-bar > .bp6-progress-meter`)
* Height 8, radius 40 (pill), overflow hidden; track L #5f6b7c/20% D #111418/50%.
* Meter: same radius, `transition width 200ms ease`; color default L #5f6b7c/80% D #8f99a8; intents
  #2d72d2 / #238551 / #c87619 / #cd4246 (same both themes).
* Stripes: `linear-gradient(-45deg, #fff/20% 25%, — 25%, — 50%, #fff/20% 50%, #fff/20% 75%, — 75%)`,
  tile 30×30 → diagonal white bands (/20%) 45° slanting up-right, band width ≈10.6 px perpendicular.
  Animation: `background-position 0 → 30px 0`, **300 ms linear infinite, direction reverse** (so stripes
  move right→left). `.bp6-no-stripes` removes gradient, `.bp6-no-animation` stops it.

## 10. Spinner (SVG)
* Sizes: small 20, standard 50, large 100 (`size` prop any ≥10).
* Path: circle R=45 centered (50,50), `pathLength=280`; stroke-width (viewBox units) =
  `min(16, 4*100/size)` → 20: 16, 50: 8, 100: 4; viewBox `50−(45+sw/2)` square of `2*(45+sw/2)`.
  Pixel stroke = sw·size/(90+sw): **20 → 2.76 px, 50 → 4.07 px, 100 → 4.21 px**; ring diameter (center
  line) = 90·size/(90+sw).
* Track stroke L #5f6b7c/20% D #111418/50%; head L #5f6b7c/80% D #8f99a8; intents = intent rest color
  (#2d72d2 … same both themes). `stroke-linecap: round` on head only; fill none.
* Indeterminate: head = 25% of circumference (dashoffset 210 of 280), whole SVG rotates 360° in
  **500 ms linear infinite**. Determinate (`value`): no spin, offset = 280·(1−value), head starts at 12
  o'clock clockwise; `transition stroke-dashoffset 200ms ease`.

## 11. Tabs (`.bp6-tabs > .bp6-tab-list[role=tablist] > .bp6-tab`)
* Horizontal: tab height 30 (large 40, font 16), line-height = height, **no padding**, **gap 20** between
  tabs, font 14 400. Text L #1c2127 D #f6f7f9; selected & hover L #215db0 D #8abbff; disabled #5f6b7c/60%.
* Indicator: separate absolutely-positioned element; **3px tall bar at the bottom** (y 27), width =
  tab text width, color L #215db0 D #8abbff, animates `transform, width, height 200ms ease`.
* Tab icon 16, margin-right 8; tab tag (round minimal tag) margin-left 8.
* Focus: outline ring §2 on the tab.
* Vertical (`.bp6-vertical`): tabs padding 0 8, radius 4, height 30; indicator is a **filled pill
  behind the tab**: bg #2d72d2/20% (both themes), radius 4; tab panel padding-left 20.

## 12. Tag (`.bp6-tag`)
* Height 20 (min 20), padding 2 6 (`.bp6-round`: 2 8, radius 30), radius 4, font 12, line 16, gap 4
  (icon margin-right 4). Large: height 30, padding 6 8, font 14/18, gap 8.
* Remove button (`.bp6-tag-remove`): small-cross icon 16, padding `2 2 2 0`, margin `−2 −6 −2 0`;
  color = text at 70% (solid) or muted (minimal). Large: margin `−2 −8 −2 0`, padding-right 4.

| | rest bg · text | interactive hover | interactive pressed |
|---|---|---|---|
| none solid | #5f6b7c · #fff | #404854 | #383e47 |
| primary/success/danger solid | intent3 · #fff | intent2 | intent1 |
| warning solid | #ffb261 · #1c1f24 | #e19e61 | (darker) |
| none minimal L | #8e9bad/15% · #1c2127 | #8e9bad/30% · #111418 | #8e9bad/35% |
| none minimal D | #8e9bad/15% · #f6f7f9 | /30% · #fff | /35% |
| intent minimal L | intent3/10% · intent text (#215db0, #1c6e42, #935610, #ac2f33) | /20% · intent1 | |
| intent minimal D | intent3/20% · #7bb9ff, #8dcfa4, #fdb370, #ff8b88 | /30% · #9dd3ff, #b2e5c3, #ffd099, #ffaca7 | |

Solid tags are identical in dark. Minimal tag icons stay at the rest color on hover.

## 13. Callout (`.bp6-callout`)
* Padding 16 (`.bp6-callout-icon` → left 40), radius 4, line-height 1.5 (21 px), font 14.
* Icon 16 absolute at (16, 18); compact: padding 8 (left 32), icon at (8,10).
* Title = `h5.bp6-heading` 16/16 weight 600, margin `2 0 4` (no body → margin-bottom 0).
* Colors: bg L none #8f99a8/15%, intents intent3/10%; D none #8f99a8/20%, intents intent3/20%. Text,
  title & icon = intent text color (L #215db0 … / D #8abbff, #72ca9b, #fbb360, #fa999c); default: text
  #1c2127/#f6f7f9, icon muted. `.bp6-minimal` = no background.

## 14. Card (`.bp6-card`)
* Padding 20 (compact 16), radius 4, bg L #ffffff D #252a31; elevation shadows §1 (default 0).
* `.bp6-interactive`: cursor pointer; hover → elevation 3; pressed (:active) → elevation 1 **instantly**
  (transition-duration 0); otherwise `transition transform 200ms, box-shadow 200ms ease`.
* `.bp6-selected`: `0 0 0 3 #4d90f0/20%`, `0 0 0 1 #4d90f0` (D `#8cbbff/40%`, `#8cbbff`).

## 15. Menu (`ul.bp6-menu > li > a.bp6-menu-item`)
* Menu: padding 4, min-width 180, bg L #fff D #2f343c, radius 4, no shadow by itself (popover gives it).
* Item: height 30, padding 4 8, radius 4, line-height 22 (text box 22 high), font 14, gap 8 (icon & text
  margin-right 8). Small menu: 24 high, padding 2 8, line 20. Large: 40, padding 9 8, font 16.
* Icon 16 muted (L #5f6b7c D #abb3bf), text default; label (`.bp6-menu-item-label`) muted, right
  aligned; submenu `caret-right` icon 16 muted, margin-top 3, right-most.
* Hover: bg #8f99a8/15% (both themes) and **icon turns text color**; pressed bg #8f99a8/30%.
* `.bp6-active` (selected item): bg #2d72d2/10% (D /20%), text+icon #215db0 (D #8abbff).
* Intent items (text, icon, label = intent color): rest L #215db0/#ac2f33 (D #8abbff/#fa999c);
  hover bg intent3/10% (D /20%); pressed/active bg intent3/20% (D /30%), text intent1 (D blue6/red6).
* Disabled: text/icon/label #5f6b7c/60% (D #abb3bf/60%), no hover.
* Divider `li.bp6-menu-divider`: 1px line L #111418/15% D #fff/20%, margin 4 −4 (full bleed).
* Header `li.bp6-menu-header > h6`: 14/17 weight 600, padding 0 8 (+4 li), margin 4 −4; has a top
  border 1px #111418/15% (D #fff/20%) except `:first-of-type`.
* Selectable (`.bp6-menu-item-is-selectable`): left padding 0, tick icon 16 with margin 0 2.

## 16. Popover (`.bp6-popover > .bp6-popover-content`)
* Radius 4; content bg L #ffffff D #2f343c; text inherits.
* Shadow L: `0 0 0 1 #111418/10%`, `0 20 25 -5 #000/10%`, `0 10 15 -3 #000/10%` (elevation 3).
  D: `0 0 0 1 #5e6064` (hsl(215,3%,38%) border), `inset 0 0 0 1 #fff/20%`, `0 20 25 -5 #000/30%`,
  `inset 0 0 .5 0 #fff/30%`, `inset 0 .5 0 0 #fff/8%`, `0 10 30 -5 #000/30%`.
* Arrow: 30×30 box, SVG viewBox 30 (paths below), tip protrudes **11 px** beyond the edge; border path
  fill #111418 fill-opacity .1 (D .2), fill path = content bg; `::before` 20×20 square rotated 45°,
  shadow `1 1 6 0 #111418/20%` (D `0 0 0 1 #777a7e`, `1 1 6 0 #111418/40%`).
  border `M8.11 6.302c1.015-.936 1.887-2.922 1.887-4.297v26c0-1.378-.868-3.357-1.888-4.297L.925 17.09c-1.237-1.14-1.233-3.034 0-4.17L8.11 6.302z`
  fill `M8.787 7.036c1.22-1.125 2.21-3.376 2.21-5.03V0v30-2.005c0-1.654-.983-3.9-2.21-5.03l-7.183-6.616c-.81-.746-.802-1.96 0-2.7l7.182-6.614z`
  (points left; rotate 90 for bottom placement, −90 top, 180 right).
* `.bp6-minimal`: no arrow, no offset, no scale animation. `.bp6-popover-content-sizing`: padding 20,
  max-width 350.
* Animation: scale 0.3 → 1, **300 ms bounce** easing, origin at the target side; minimal: opacity only.
* Menu inside popover: menu bg same as content.

## 17. Tooltip (`.bp6-popover.bp6-tooltip`)
* Content padding 8 12, radius 4, font 14; L bg #404854 text #f6f7f9; **D inverted: bg #e5e8eb text
  #404854**. Intents: bg intent3, text #fff.
* Shadow L = elevation 3 (as popover); D `0 2 4 0 #111418/40%`, `0 8 24 0 #111418/40%`.
* Arrow box 22×22, `::before` 14×14, extra translate 3px toward target; fill = tooltip bg.
* `.bp6-compact`: padding 4 8, line-height 16. Animation: scale 0.8 → 1, 100 ms ease. Hover delay
  (React) 100 ms open / 0 close.

## 18. Dialog (`.bp6-dialog`)
* Width 500, radius 4, bg L #f6f7f9 D #1c2127, margin 32 0 (vertical), shadow L elevation 3; D
  `inset 0 0 0 1 #fff/20%`, `0 20 25 -5 #000/30%`, .5px insets, `0 10 30 -5 #000/30%`.
* Header: min-height 38 (≈40), padding `4 4 4 16`, bg L #fff D #2f343c, radius `4 4 0 0`,
  shadow L `0 1 0 0 #111418/15%` (bottom line) D `inset 0 0 0 1 #fff/20%`. Icon 16 muted, margin
  `0 8 0 −4`; title `h6` 14 weight 600 (fills), close button = minimal icon-only 30×30.
* Body: margin 16 (text 14/18). Footer: margin 16 (top 0 effectively after body), actions right-aligned,
  buttons separated by margin-left 8.
* Fixed footer (`.bp6-dialog-footer-fixed`): padding `8 8 8 16`, bg L #fff D #383e47, border-top 1px
  L #111418/15% D #fff/20%, radius `0 0 4 4`, gap 16.
* Backdrop: #111418/70% (both themes). Enter: opacity 0→1 + scale 0.5→1, 300 ms **bounce** easing
  (dialog); backdrop opacity fade.

## 19. Drawer (`.bp6-drawer`)
* Default size 50% (React `size`), positions left/right/top/bottom, no radius. Bg L #fff D #2f343c,
  shadow L elevation 4, D like dark dialog.
* Header: min-height 40, padding `5 5 5 20`, shadow L `0 1 0 0 #111418/15%` D `0 1 0 0 #111418/40%`;
  title `h4` 18/23 weight 600 with 16-icon (margin-right 10); close button minimal.
* Body: flex 1, overflow auto, line-height 18. Footer: padding 10 20, shadow (top line) L
  `inset 0 1 0 0 #111418/15%` D `inset 0 1 0 0 #111418/40%`.
* Slide in from the edge, 200 ms ease.

## 20. Alert (`.bp6-dialog.bp6-alert`)
* max-width 400, padding 20 (all sides), dialog bg/shadow. Body: flex row, large icon 20 (intent color
  L #ac2f33 for danger … D #fa999c), margin-right 20, contents text 14. Footer: margin-top 12, flex
  **row-reverse** (confirm button at the far right), buttons margin-left 8.

## 21. Toast (`.bp6-toast`)
* Height 40 (content-driven), min-width 300, max-width 500, radius 4, margin-top 20 (stack spacing).
* L bg #fff text #1c2127 shadow `inset 0 0 0 1 #111418/20%`, `0 2 4 0 #111418/20%`, `0 8 24 0 #111418/20%`.
  D bg #383e47 text #f6f7f9 shadow = dark elevation 3.
* Intents: bg intent3 (warning **#fbb360** with dark text #1c2127), text #fff, icon & close icon
  #fff/70% (warning: #1c2127/70%); minimal button hover bg = intent2 (e.g. #215db0).
* Layout: icon 16 margin `12 0 12 12`; message padding 11 (flex 1); ButtonGroup.minimal padding `5 5 5 0`
  containing optional action (AnchorButton text) + close (icon-only 30×30, icon `cross`).
* Toaster: fixed, top/bottom center, toasts slide/fade in (300 ms bounce translate-Y).

## 22. Navbar (`.bp6-navbar`)
* Height 50, padding 0 16, bg L #fff D #252a31, shadow L elevation 1, D dark elevation 1; z 10.
* `.bp6-navbar-group` height 50 flex row centered; align-left/right float.
* `.bp6-navbar-heading` font 16 weight 400, margin-right 16.
* `.bp6-navbar-divider`: 1×20 line border-left 1 L #111418/15% D #fff/20%, margin 0 8.
* Buttons are minimal (30 high, vertically centered at y 10).

## 23. Breadcrumbs (`ul.bp6-breadcrumbs > li`)
* Height 30, items font **16**, line 20.57; separator after each li except last: 16×16 SVG chevron-right
  (fill L #5f6b7c D #abb3bf), margin 0 4.
* Crumb (link): L #5f6b7c D #abb3bf; hover L #215db0 D #8abbff (no underline); icon 16 margin-right 4.
* Current (`.bp6-breadcrumb-current`): text color default, **weight 600**. Disabled #5f6b7c/60%.
* Collapsed (`.bp6-breadcrumbs-collapsed`): 24×18 box, bg #8f99a8/15% (D /20%), radius 4, padding 1 4,
  "more" (three dots) 16 SVG muted, margin-right 2; hover bg #8f99a8/30%, text #1c2127.

## 24. Divider (`.bp6-divider`)
* 1px line L #111418/15% D #fff/20%, margin 4. Implemented as border-right + border-bottom so it works
  in both flex directions (horizontal in block flow, vertical in row flex).

## 25. Tree (`.bp6-tree`)
* Node content height 30, padding-right 4, flex row centered. **Indent per depth = 22 px**
  (`.bp6-tree-node-content-N { padding-left: 22·N }`).
* Caret: chevron-right 16 inside a 30-wide hit box (min-width 30, padding 8 → glyph at x 7), color L
  #5f6b7c (hover #1c2127) D #abb3bf (hover #f6f7f9); open = rotate 90°, `transform 200ms ease`. Leaf
  (`caret-none`) keeps the 30 px spacer.
* Icon 16 muted, margin-right 8; label flex 1 (ellipsis); secondary label padding 0 4 (muted icons).
* Hover bg L #8f99a8/15% D #5f6b7c/30%. Selected: bg #2d72d2 (both), text & icons #fff.
  Disabled: text/icons #5f6b7c/60%, no hover.

## 26. Section (`.bp6-card.bp6-section`)
* It is a Card (elevation 0, padding 0, overflow hidden). Header: min-height 50 (compact 40), padding 0 20
  (compact 0 16), gap 20, border-bottom 1px L #111418/15% D #fff/20% (removed when collapsed).
* Header-left: padding 8 0, gap 8; icon 16 (default text color); title `h6` 14/16 600; sub-title 14
  muted, margin-top 2. Header-right: gap 8, collapse caret `chevron-up/down` muted.
* Interactive header hover bg L #f6f7f9 D #383e47. SectionCard padded: padding 20 (compact 16); cards
  separated by 1px line.

## 27. EntityTitle
* Flex row, gap 8, align center. Icon 16 (or 20 for larger headings) in container; title `h6`/text 14
  weight 600 ellipsized; tags container margin-left 4, gap 2; subtitle 12/15.4 muted, margin-top 2.

## 28. NonIdealState
* Column, centered, text muted (L #5f6b7c D #abb3bf); visual (icon) 48 (`size` 48 default, color
  #8f99a8 with `.bp6-icon-muted`: fill-opacity .15 + stroke gray3/50% .5px outline), margin-bottom 20.
* Title `h4` 18/20 600 (muted color too), margin-bottom 8; description 14; action below, gap 20;
  max-width 400.

## 29. SegmentedControl (`.bp6-segmented-control`)
* Container: inline-flex, padding 2, gap 2, radius 4, bg L #f6f7f9 D #252a31 (total height 34).
* Options are Buttons: selected = **solid** button (bg L #ffffff D #404854 with normal solid ring and
  drop shadow; intent → intent fill); unselected = minimal button with **muted text** (L #5f6b7c
  D #abb3bf; intent primary unselected D #95b8eb); hover like minimal hover.

## 30. Skeleton (`.bp6-skeleton`)
* Radius 2, text/children transparent, no shadow; animation `skeleton-glow` 1000 ms linear infinite
  alternate between `#d3d8de/20%` and `#5f6b7c/20%` (same in dark).

## 31. HTMLTable (`table.bp6-html-table`)
* Cell padding 11 (compact 6 11), font 14/18, height 40 (compact 30); th weight 600, text default.
* Row separators: `inset 0 1 0 0` L #111418/15% D #fff/20% on every td (not on first body row of
  header? → yes on all body rows incl. first; th has none at bottom).
* `.bp6-html-table-bordered`: also vertical lines `inset 1 0 0 0` on non-first cells (th too).
* `.bp6-html-table-striped`: **odd** body rows bg L #8f99a8/15% D #5f6b7c/15%.
* `.bp6-interactive` row hover bg L #8f99a8/30% D #5f6b7c/30%, cursor pointer.

## 32. FormGroup / Label
* FormGroup: column, margin-bottom 16. Label: 14/18, margin-bottom 4 (block label containing input:
  input margin-top 4); `.bp6-text-muted` sub-label inline.
* Helper text: 12/15.4 muted, margin-top 4; intent → helper colored (L #ac2f33, D #ff8b88 for danger).
* `.bp6-inline`: row, label line-height 30 + margin-right 12.
* Disabled: label & helper #5f6b7c/60% (D #abb3bf/60%).

## 33. KeyCombo / Kbd (`.bp6-key`)
* Height 24, min-width 24, padding 2 4, radius 4, font 12, line 24, text muted (L #5f6b7c D #abb3bf),
  centered. Bg L #fff D #2f343c, shadow L elevation 1, D dark elevation 1. Keys spaced margin-right 4;
  modifier key with 16 icon (margin-right 4).

## 34. Collapse
* Height animates `200 ms ease` (`transition height`); body translates Y during it; overflow hidden.

## 35. Scrollbars
* Blueprint does **not** style scrollbars. `.bp6-dark` sets `color-scheme: dark`, so browsers draw their
  native dark scrollbar. For QML pick a neutral style: thumb L #5f6b7c/40% (hover /60%), D #abb3bf/30%,
  width ~8, radius 4 (this is a suggestion, not Blueprint data).

## 36. Icon font
* Families: **`blueprint-icons-16`** (16 px grid, `units-per-em 320`) and **`blueprint-icons-20`** (20 px
  grid, `units-per-em 400`, ascent = em, descent 0 → glyph box == em box, no baseline offset needed
  with lineHeight 1).
* Files (`blueprintjs-icons/package/lib/css/`): `blueprint-icons-16.{ttf,woff,woff2,eot,svg}`,
  `blueprint-icons-20.{ttf,woff,woff2,eot,svg}`. Use the `.ttf` with `FontLoader`.
  `blueprint-icons.css` only contains the two `@font-face` rules.
* Usage in CSS: `span.bp6-icon-standard` → 16px family @16px; `span.bp6-icon-large` → 20px family @20px;
  `.bp6-icon-<name>::before { content: "\fXXX" }` rules live in **core** `blueprint.css` (1423 rules) —
  the same codepoint is used in both fonts.
* Name → codepoint: `blueprintjs-icons/package/icons.json` (706 entries: `iconName`, decimal
  `codepoint`, `group`, `tags`), e.g. add 61705 (U+F109), tick 62191 (U+F2EF), cross 61801 (U+F169),
  chevron-right 61773 (U+F14D), caret-down 61760 (U+F140), search 62114 (U+F2A2), small-tick 62142,
  minus 62020. Also `lib/scss/blueprint-icons-16.scss` (`$blueprint-icons-16-codepoints` map).
  In QML: `text: String.fromCodePoint(0xF109)`.
* SVG path alternative: `lib/esm/generated/{16px,20px}/paths/<name>.js` export arrays of path strings
  (viewBox 0 0 16 16 / 0 0 20 20) — use with `Shape`/`PathSvg` for crisp rendering.
* Icons are colored by `color` (font) / `fill: currentColor` (SVG). Muted icon variant: fill-opacity .15
  + .5px stroke gray3/50%.

## 37. Motion summary
| thing | duration | easing |
|---|---|---|
| input focus ring, switch track/knob | 100 ms | ease `(0.4,1,0.75,0.9)` |
| buttons (any state) | **0** (none) | — |
| tab indicator, tree caret, collapse, card hover, progress width, spinner value | 200 ms | ease |
| popover open/close | 300 ms scale 0.3→1 | bounce `(0.54,1.12,0.38,1.11)` |
| tooltip | 100 ms scale 0.8→1 | ease |
| dialog | 300 ms scale 0.5→1 + opacity | bounce |
| spinner rotation | 500 ms/turn | linear |
| progress stripes | 300 ms per 30 px, reverse | linear |
| skeleton | 1000 ms alternate | linear |

## 38. Date & time (@blueprintjs/datetime 6.3.6)

Measured from `tools/blueprint-reference/src/dates.jsx` (light/dark, forced states). Facet:
`DatePicker`, `DateRangePicker`, `TimePicker`, `DateInput`, `DateRangeInput`, and the Qt calendar
controls `MonthGrid`, `DayOfWeekRow`, `WeekNumberColumn`.

**DatePicker** (`.bp6-datepicker > .bp6-datepicker-content > .rdp`):
* Container: padding 4, radius 4, bg L #ffffff D #2f343c (the popover color), font 14/18, no border or
  shadow of its own (a DateInput popover supplies them). Basic size 229×223 (5 weeks).
* Month (`.rdp-month`): margin 0 4, width = max(210 (240 with week numbers), caption); table 7×30
  centered in it. Height = caption 35 + header 30 + weeks × 30 (**4–6 weeks**: react-day-picker
  shows only the weeks of the month, `showOutsideDays`).
* Caption: 30 high + padding-bottom 4 + border-bottom 1px **#111418/15% in both themes** (no dark
  override). Single picker: [month select][year select] at the start, [prev][next] at the end
  (space-between). Selects are minimal HTMLSelects: height 30, padding `0 16 0 4`, font **600**,
  width = widest option (+ the select's own few px); the month caret (`double-caret-vertical` 16,
  muted) sits **2px after the shown month name** (`useMonthSelectRightOffset`), the year caret at
  right 2. Nav buttons: minimal 30×30, `chevron-left/right`; hover bg L #404854/8% D #5f6b7c/24%;
  a button that cannot move is `visibility: hidden` (keeps its room). `reverseMonthAndYearMenus`
  swaps the selects. Month options are limited to [minDate, maxDate] in the boundary years.
* Weekday header (`th.rdp-head_cell`): 30×30, padding-top 4, 14/600, text color (L #1c2127 D
  #f6f7f9), date-fns `EEEEEE` two-letter names ("Su", "Mo").
* Day (`button.bp6-button.bp6-minimal.rdp-day`): 30×30, radius 4, 14/400, text L #1c2127 **D #fff**
  (minimal button). Hover / keyboard focus bg #8f99a8/15%, pressed #8f99a8/30% (both themes).
  Outside days: text #5f6b7c/60% (D #abb3bf/60%) **and opacity .5**. Disabled (outside min/max):
  text #5f6b7c/60% (D #abb3bf/60%), no hover, `not-allowed`. Today: weight 400; with
  `highlightCurrentDay` a 1px border L #111418/15% D #fff/20%. Selected: bg #2d72d2, text #fff;
  hover #215db0, pressed #184a90 (both themes). Focus ring: Blueprint's 2px outline offset 2 (L
  #215db0/75% D #8abbff/75%); on the selected day #2d72d2.
* Week numbers (`showWeekNumber`): 30×30 cells, 0.75em (10.5px), **#5f6b7c in both themes** (the
  dark rule targets a misspelled class); locale weeks (en-US: week 1 holds Jan 1).
* Content column (`.bp6-datepicker-content`): items centered, gap 4. TimePicker wrapper: the input
  box gets margin 4 0 when there are no arrow buttons. Actions bar: divider (width − 8, L
  #111418/15% D #fff/20%), then a 30px footer with minimal "Today" (start) and "Clear" (end).
* Shortcuts (`ul.bp6-menu.bp6-daterangepicker-shortcuts`): min-width 120, padding 0, menu items
  30 high, padding 4 8, radius 4, 14/22; active = bg #2d72d2/10% (D /20%) and text #215db0 (D
  #8abbff); then a vertical divider with margin 4 on every side. DatePicker shortcuts: Today,
  Yesterday, 1 week ago, 1 month ago, 3 months ago, 1 year ago (`makeDate` adds a day back, so
  "1 week ago" is 6 days ago); disabled when out of range.
* Behaviour: clicking the selected day clears it (`canClearSelection`); clicking an outside day
  selects it and shows its month; **changing the month moves the selected day along** (same day,
  clamped to the month and to min/max, `onChange(date, isUserChange=false)`). Defaults: minDate =
  Jan 1 twenty years ago, maxDate = 6 months ahead.

**DateRangePicker** (`.bp6-daterangepicker`): two months (each 221 incl. margins), the left caption
[prev][selects][30px spacer], the right one [spacer][selects][next]; outside days `visibility:
hidden`. Range ends: bg #2d72d2, start radius `4 0 0 4`, end `0 4 4 0`. Middle: bg #2d72d2/10%
(D /20%), radius 0, text #215db0 (D #f6f7f9); hover /20% (D /40%). Hover preview (next range):
text #215db0 (D #f6f7f9), radius 0, bg /10% (D /20%) on days not already in the range; the preview's
ends square their inner corners. Default shortcuts: Past week / month / 3 months / 6 months / year
/ 2 years (+ Today, Yesterday with `allowSingleDayRange`). Time pickers: one per month, centered
(stacked under a single month).

**TimePicker** (`.bp6-timepicker`): input box 30 high, radius 4, padding 0 1, styled like an input
(bg L #fff D #111418/30%; inset ring L #111418/20% D #fff/20%; shade L top / D bottom 30%). Fields
32×28, centered text, transparent; focus = inset 1px + outer 1px **#215db0/75.2% in both themes**,
100ms; invalid text = danger ring (inset #cd4246, D #e76a6e; focused 2px outer). Separators ":"
(and "." before ms) 8 wide, 16px, muted. Arrow rows (`showArrowButtons`): 32×26 cells 8 apart,
`chevron-up/down` 16 muted, hover text color. AM/PM: a solid HTMLSelect, margin-left 4. Hours are
unpadded (`14`, `2`), minutes/seconds 2 digits, ms 3. Disabled: L bg #d3d8de/50%, no ring, text
#5f6b7c/60% (Blueprint's dark rule keeps the enabled box; Facet uses the disabled input look).
Up/Down step and **wrap within the unit** (23:59 + 1 min → 23:00).

**DateInput**: an InputGroup (default width ~189) whose text is formatted with `yyyy-MM-dd` (`yyyy-MM-dd
HH:mm[:ss[.SSS]]` with time); the default placeholder is the format itself. Bad text shows
"Invalid date" / "Out of range" with the danger intent once the input is blurred. Popover: Blueprint
popover (radius 4, elevation-3 shadow, D outer #5e6064), **15px** below the input, centered on it,
with the 30px arrow (tip 11px outside; border path L #111418/10%, D ring #777a7e). Opens with the
300 ms bounce scale 0.3 → 1 from the arrow side.

**DateRangeInput**: a ControlGroup of two InputGroups 2px apart; placeholders "Start date" / "End
date" (focused: the formatted min / max date); "Overlapping dates" for an end before the start.

Facet notes: Qt's `MonthGrid` keeps its six rows and ISO week numbers (its cells are sized by the
control); DatePicker draws react-day-picker's 4–6 weeks itself. Times are local JS Dates; there is no
timezone select (`showTimezoneSelect`).

## 39. Select, Suggest, MultiSelect, Omnibar (@blueprintjs/select 6.4.6) and TagInput

Measured with `tools/blueprint-reference/src/select.jsx` (core 6.24.0). Blueprint 6.24 input
placeholders (`.bp6-input::placeholder`, the TagInput ghost too) are the **muted** color at full
opacity (L #5f6b7c D #abb3bf), not 60%.

**TagInput** (`div.bp6-input.bp6-tag-input`): flex row, align flex-start, `min-height 30` (large 40),
height grows, padding `0 0 0 6`, cursor text; box, rest/disabled colors and inner shade as the input
(§5). Disabled: bg L #d3d8de/50% D #404854/50%, no shadow, tags keep their solid look but lose the
remove button.
* Left icon 16 (large 20) muted, margin `7 7 0 3` (large `10 10 0 6`) → icon at (9, 7) / (12, 10);
  values start at x 32 / 42 (6 without icon).
* Values: flex-wrap, margin-top 4, margin-right 4 (large 10); children margin `0 4 4 0` → 4 px gaps
  both ways, row pitch 24 (large 34). Height = 4 + rows × pitch (min 30/40); a single row is centered
  (tags at y 5).
* Tags: regular Tag (§12) 20 high (large 30, remove icon 20). Keyboard-selected tag (`.bp6-active`):
  outline 2 solid L #215db0/75.3% D #8abbff/75.3%, offset 0 (outside the tag), radius 6.
* Ghost input: flex 1 1 auto, min width 80, line-height 20 (large 30), font 14 (16); padding-left 4
  only when it comes first (no icon, no tags), else 0; wraps to its own row when < 80 px are left.
* Right element: buttons 24×24 (large 30×30), padding 0 8, margin `3 3 3 0` (large `5 5 5 0`), top
  aligned.
* Focus (`.bp6-active`, input focused): `inset 0 0 0 1` + `0 0 0 1` (**1 px outside even with an
  intent**, unlike InputGroup's 2) in L #215db0/75.2% D #8abbff/75.2%, + `inset 0 1 1 #111418/20%` (L).
  Intent: rest ring L intent3 D intent4 (§5); focus L intent3/75.2%, D **intent2**/75.2% (#215db0 …).
* Behavior: Enter adds the text split by `/[,\n\r]/` (trimmed, empties dropped); paste with a separator
  adds the parts and clears the field; with the caret at 0, Backspace selects the last tag then removes
  the selected one (selecting the previous), ←/→ move the selection (→ past the end clears it), Delete
  removes it; typing clears the selection; placeholder only while there are no tags.

**Menu rows** (`a.bp6-menu-item` with `roleStructure="listoption"`): §15 rows (30 high, padding 4 8,
14/22, radius 4) with **padding-left 20** (16 + 2 × 2); a selected row has padding-left 0 and a
`small-tick` 16 at x 2 (margin 0 2, centered) → text always at x 20. Tick color muted (L #5f6b7c
D #abb3bf), blue when active. Label (`bp6-menu-item-label`) right, muted, 8 px after the text.
* Active (keyboard) row: bg #2d72d2/10% (D /20%), text and icon L #215db0 D #8abbff; the label takes
  the active color in light only (D stays #abb3bf). Hover #8f99a8/15%, pressed /30% (§15); the active
  fill wins over hover. Disabled: text and label #5f6b7c/60% (D #abb3bf/60%).
* "Create" row (app-rendered): listoption row with icon `add` at x 20, text `Create "query"` at 44.
  "No results." (app-rendered): a disabled listoption row.

**Select** (`.bp6-select-popover`): popover (§16) `placement bottom-start`, content padding 4.
* Filter: InputGroup (§5) full width, left icon `search`, placeholder "Filter...", a minimal `cross`
  button (24×24, margin 3) while the query is not empty. Menu below: margin `0 -4`, padding `4 4 0 4`
  (no top padding without the filter), max-height 300 (incl. padding), max-width 400, min-width 180,
  scrolls. Rows span the popover minus 4 px each side.
* Width = widest row (+ 8), at least 249 with the filter (Chrome's intrinsic input width) or 180,
  at most 400; `matchTargetWidth` → target width.
* Default (`minimal` off) popovers have the arrow, a 15 px offset and the 300 ms bounce; **minimal**:
  flush (offset 0), no arrow, no scale (100 ms). Facet draws the minimal look (no Facet popup has
  an arrow).
* Behavior: target Enter / Space / ↑ / ↓ opens; the filter gets focus; ↑/↓ move the active item over
  enabled items, wrapping (stepping off either end reaches the Create row when shown); Enter picks the
  active item, or creates one when none is active; picking closes and refocuses the target. The Create
  row is hidden when the created item equals a listed one. `resetOnQuery` (default true) makes the first
  enabled item active after each query change; `resetOnClose` / `resetOnSelect` clear the query.

**Suggest**: target is an InputGroup (placeholder "Search..."); popover content padding 0, menu padding
4 (rows at 4, 4), max-height 300. Opens on focus (selecting all text) or, with `openOnKeyDown`, on the
first key other than Backspace/←/→; closes on Escape (blurs) / Tab / outside click; closed, the field
shows the selected item's text (`inputValueRenderer`).

**MultiSelect**: target is a TagInput (placeholder "Search...", min-width 150) whose tags are the
selected items; a minimal `cross` button clears them (only when `onClear` is given and items are
selected). Popover content padding 4 + menu padding 4 → rows inset 4 at the sides and **8** at top and
bottom; max-height 300. Picks toggle in the docs example; pasting separated text picks exact matches.

**Omnibar** (`.bp6-omnibar` in an Overlay2): backdrop **#111418/20%** (both themes); panel width 500,
centered, top 20vh, radius 4, bg L #ffffff D #2f343c, shadow L `0 0 0 1 #111418/10%`,
`0 25 50 -12 #000/30%` (elevation 4), D `inset 0 0 0 1 #fff/20%`, `0 25 60 -12 #000/85%` + the dark
inset highlights. Field: large InputGroup (40 high, icon `search` at 12, text padding-left 40, font
16) with transparent bg and **no box-shadow / focus ring**. Menu: transparent, padding 4, top line
`inset 0 1 0 #111418/15%` (same in dark), max-height 60vh − 40, hidden when empty. Enter/exit: filter
blur 20 px → 0 with opacity 0 → 1, 200 ms `cubic-bezier(0.4, 1, 0.75, 0.9)` (Facet: opacity only).

## 40. More core components and the remaining Qt Quick Controls

Measured with `tools/blueprint-reference/render.cjs` from `tools/blueprint-reference/src/core.jsx`
(@blueprintjs/core **6.24.0**, Chrome headless, light and dark, hover/active/focus forced). Qt controls
that Blueprint has no counterpart for are mapped onto the closest Blueprint component and say so.

### 40.1 EditableText (`.bp6-editable-text`)
* Inline-block, `cursor: text`, **min-width 80** (`minWidth`), text 14/18 in the inherited font; the
  content span has **padding-right 2**. Multiline: block (fills the width), `minLines` / `maxLines`
  lines of the line height, scrolls past `maxLines`.
* The box is a `::before` at **inset −2** (2px outside the text), radius 4, `transition background-color,
  box-shadow 100ms (0.4,1,0.75,0.9)`.
* Hover (enabled, not editing): `inset 0 0 0 1px` L #111418/15% D #fff/20%; with an intent
  L intent3/40% D intent5/40%.
* Editing: bg L #fff D #111418/30%; `inset 0 0 0 1px` + `0 0 0 1px` in the focus color (L #215db0/75.2%
  D #8abbff/75.2%; intent: L intent3/75.2% D intent5/75.2%) + inner shade L `inset 0 1px 1px #111418/20%`
  (top) D `inset 0 -1px 1px #fff/30%` (bottom).
* Text: default text color; intents L intent3 (#2d72d2 #238551 #c87619 #cd4246) D intent5 (#8abbff
  #72ca9b #fbb360 #fa999c). Placeholder L #5f6b7c D #abb3bf (intent color with an intent).
* **Disabled keeps the text color** (only the hover shadow goes away, `box-shadow: none`).
* Keys (Blueprint `confirmOnEnterKey`): single line Enter confirms; multiline Enter = newline and
  Ctrl/Cmd+Enter confirms, or the reverse with confirmOnEnterKey (then Ctrl/Shift+Enter = newline).
  Escape cancels to the last confirmed value; blur confirms.

### 40.2 CompoundTag (`.bp6-compound-tag`)
* A Tag with padding 0 split in two parts, each `padding 2 4` (large `6 8`), font 12/16 (large 14/18),
  height 20 (large 30). Left part has the left radii (4), right part the right radii and `flex-grow 1`.
  Icon in the left part margin-right 4 (large 8); end icon in the right part margin-left 4 (large 8).
* Round: outer paddings 8 (large 10), radii 20 (large 30).
* Remove button: 18×20 (pad 2 2 2 0) with margin-left 2 and margin-right −4 so it reaches the tag edge;
  large: margin-left 8, 24 wide, margin-right −10. Icon `small-cross` white/70% on solid tags.
* Solid (both themes), left / right, rest → hover → active:

| intent | left | right |
|---|---|---|
| none | #394454 → #333b46 → #30363f¹ | #5f6b7c → #404854 → #383e47 |
| primary | #1860be → #074899 → #00367a | #2d72d2 → #215db0 → #184a90 |
| success | #00703e → #005a2f → #00411f | #238551 → #1c6e42 → #165a36 |
| warning | #ed9846 → #bd7d3f → #905c29 | #ffb261 → #e19e61 → #c9750b |
| danger | #b42932 → #9b1c25 → #811b21 | #cd4246 → #ac2f33 → #8e292c |

  Text white; warning text #1c1f24¹. ¹ Chrome reports `oklch(… none)` for these (the hue is lost through
  relative color syntax on a gray), which it paints as a reddish #3e3235 / #231d1f; Facet uses the
  intended hue (258°): #30363f and #1c1f24.
* Minimal: left gray1 or intent3 at L 20% / 30% / 40% D 40% / 50% / 55%; right at L 10% / 20% / 30%
  D 20% / 30% / 35% (rest / hover / active). Text L #1c2127 (→ #111418) or intent2 (→ intent1);
  D #f6f7f9 (→ #fff) or the Tag minimal colors (#7bb9ff → #9dd3ff …). An interactive minimal tag also
  tints the whole tag under its parts on hover / active (Tag's rule): #8e9bad 30% / 35%, intents
  L intent3 20% / 30%, D 30% / 35%.

### 40.3 CardList (`.bp6-card-list`)
* A Card (elevation 0: L `0 0 0 1 #000/15%, 0 0 5 0 #000/2%`, D `inset 0 0 0 1 #fff/20%, 0 0 10 0 #000/20%`)
  with padding 0 (**D padding 1**, so rows sit inside the inset ring), radius 4. `bordered={false}`: no
  radius, no shadow (D margin 1).
* Rows (`> .bp6-card`): flat (radius 0, no shadow), `align-items center`, **min-height 47**
  (30 + 2·8 + 1), **padding 8 20** (compact 8 16); first / last row keep the top / bottom radii in a
  bordered list. Interactive hover / active bg L #f6f7f9 D #2f343c; selected L #edeff2 D #383e47.
* Divider: `border-bottom: 1px solid var(--bp-divider-color-muted)` on every row but the last — but
  Blueprint 6.24 never defines `--bp-divider-color-muted` (its tokens have
  `--bp-surface-divider-color-muted`), so the declaration is dropped and **Chrome draws no line**. Facet
  draws the intended muted divider: L #111418/10% D #fff/10%.

### 40.4 Control cards (`.bp6-control-card`: CheckboxCard, RadioCard, SwitchCard)
* A Card with padding 0, `interactive` unless disabled (hover elevation 3, active elevation 1), and
  `.bp6-selected` (the Card selected rings) when checked and `showAsSelectedWhenChecked` (default true).
* The label is the whole card: `display flex; align-items flex-start; gap 8; padding 20` (compact or in a
  compact CardList: 16). Height 58 for one 18px line. The indicator is top-aligned with the text and keeps
  its own look (§7), including the hover color while the card is hovered and the focus outline.
* `alignIndicator`: CheckboxCard defaults to start (indicator first), RadioCard and SwitchCard to end
  (`row-reverse; justify-content: space-between`: label at the start, indicator at the far end).
* Disabled: label #5f6b7c/60% (D #abb3bf/60%), indicator disabled, no hover.
* In a CardList the card loses its shadow and selected rings and takes the row fills (§40.3); the
  20 / 16 padding stays (no 47px minimum).

### 40.5 PanelStack2 (`.bp6-panel-stack2`)
* Root: `overflow hidden`, no background of its own. Each view: absolute fill, bg L #fff D #252a31,
  `border-right 1px #111418/15%` with `margin-right −1` (only visible while views slide).
* Header: **height 30**, `box-shadow 0 1px` L #111418/15% D #fff/20% (a line just below it), three
  flex parts so the title is centered: back button / title / empty.
* Back button: small minimal button (24 high), `padding-left 0`, margin-left 4, icon `chevron-left`
  with margin 0 2, text = the previous panel's title (14px).
* Title: 14/600/18, margin 0 4, ellipsis.
* Motion: push — entering view from `translateX(100%)` opacity 0, leaving view to `translateX(−50%)`
  opacity 0; pop reverses it; **400 ms `ease`** (0.25,0.1,0.25,1) on transform and opacity.

### 40.6 FileInput (`.bp6-file-input`)
* Height 30 (small 24, large 40); the native input sets the width (253 in Chrome; Facet 250).
* Field = the text input look (§5): bg, `inset 0 0 0 1px #111418/20%`, inner shade; focus ring when the
  hidden input is focused. Text padding-left 8, padding-right = button + 8; text L #5f6b7c D #abb3bf
  until `hasSelection`, then the default text color; ellipsis.
* Button (`::after`, content = `buttonText`, default "Browse"): a solid default button inside the end
  edge, **70×24, margin 3** (small 55×20 margin 2, font 12; large 85×30 margin 5, font 16), radius 4,
  centered text; bg L #f7f8f8 → hover #eeeff0 → active #dfe0e2 (D #303740 → #252a31 → #1d2126) with the
  button ring and shadow. Hovering anywhere on the field hovers the button.
* Disabled: field L #d3d8de/50% D #404854/50%, text #5f6b7c/60% (D #abb3bf/60%); button bg
  L #8f99a8/20% D #8f99a8/4%, disabled text.

### 40.7 Hotkeys dialog (`.bp6-hotkey-dialog`)
* A Dialog (§18) with `padding-bottom 0`, body margin 0 / padding 0, `top: 40`.
* `.bp6-hotkey-column`: padding 30. Group heading H4 (18/600/21) margin-bottom 20; the following
  headings margin-top 40. Rows: flex, label (14/18, `flex-grow 1`) and the KeyCombo (§33, keys 24 high,
  4 apart) at the end; 8px between rows.
* Order (Blueprint's `Hotkeys`): global hotkeys first, then groups by name; a global hotkey without a
  group goes under "Global".

### 40.8 MultistepDialog (`.bp6-multistep-dialog`)
* Dialog 800 wide; panels in a row: left (step list) flex 1, right flex 3.
* Step container: 45 high (margin 4 + step 36 + border-bottom 1 divider), bg viewed L #fff D #383e47,
  not viewed L #f6f7f9 D #2f343c. Step: padding 6 14, radius 4, same bg; hover (viewed) L #f6f7f9
  D #2f343c; not-viewed steps have `cursor: not-allowed`.
* Step number: 24px circle, 14px white digits; active L/D #2d72d2, viewed #8f99a8, not viewed
  L #5f6b7c/60% D #abb3bf/60%. Title padding-left 8: active L #2d72d2 D #8abbff, viewed default text,
  not viewed L #5f6b7c/60% D #abb3bf/60%.
* Left panel D bg #252a31. Right panel bg L #f6f7f9 D #2f343c, border-left 1px divider; body margin 16.
* Footer (`.bp6-dialog-footer-fixed`): bg L #fff D #383e47, border-top 1px divider, padding 8 8 8 16,
  buttons at the end 8 apart: Back (default), Next / final (primary). In Blueprint the footer follows the
  body, leaving the right panel's bg below it when the step list is taller; **Facet pins it to the bottom**.

### 40.9 Qt Quick Controls without a Blueprint counterpart
* **DoubleSpinBox**: the NumericInput of §5, shared with SpinBox (steppers turn off at the limits unless
  `wrap`).
* **GroupBox**: the Section of §26 without the collapse: header 50 (compact 40) with the 14px/600 title at
  20 (16), 1px divider (L #111418/15% D #fff/20%), body padding 20 (16), Card surface at elevation 0.
* **RoundButton**: Button (§3) with radius = height / 2 (as Blueprint's round inputs and tags); text
  padding 12 (large 20), 4px more than a Button; an icon-only one is a circle.
* **DelayButton**: Button (§3); while held the hover look plus a fill in the button's *pressed* color
  growing from the start edge over `delay`, inside the 1px ring; checked keeps the pressed (active) look.
* **StackView**: PanelStack2's motion (§40.5).
* **SwipeDelegate**: the ItemDelegate menu row (§15) on an opaque surface (L #fff D #252a31), so swipe
  actions stay hidden underneath; swipe transition 200 ms (0.4,1,0.75,0.9).
* **Tumbler**: rows of the menu-item height (30; 24 / 40 by size); the current row is an active menu
  item (bg #2d72d2 10%, D 20%, radius 4; text L #215db0 D #8abbff); other rows fade with their distance
  (opacity 1 − d / (visible / 2), at least 0.25). Focus outline around the band.
* **SelectionRectangle**: handles in the primary blue: a 12px #2d72d2 dot (#215db0 while dragged) in a
  2px ring of the surface color with a 1px dark outline (as the slider handle's `0 0 0 1 #111418/50%`),
  24px touch area.
