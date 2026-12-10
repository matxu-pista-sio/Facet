# Ant Design (antd 6.7.2) → Qt Quick style spec

Source of truth: values below were **computed by Chrome 148** from antd 6.7.2 rendered with React 19 SSR
(`react-dom/server`) and the CSS extracted by `@ant-design/cssinjs` 2.1.2 (CSS-variables mode, the v6
default). Popups were rendered inline via the `_InternalPanelDoNotUseOrYouWillBeFired` panels;
`:hover/:active/:focus(-visible|-within)` were forced by rewriting them to classes. Harness:
`tools/ant-reference/` (README there). Renders: `screenshots/2026-12-08_ant-reference-renders/`.

Notation: `#rrggbb` opaque; `#rrggbb/NN%` = alpha NN% (QML `Qt.rgba(r,g,b,NN/100)`); `—` = transparent.
Shadows `x y blur spread color`, top-most layer first (CSS order). `L` light, `D` dark (`darkAlgorithm`),
`C` compact (`compactAlgorithm`). px, DPR 1. Sizes are border-box (antd sets `box-sizing:border-box`
everywhere). "tr" = CSS transition. Where only one value is given it is the same in L and D.

---------------------------------------------------------------------------------------------------
## 1. Global tokens (`theme.getDesignToken()`)

Full dumps (all 536 tokens each): `tokens-light.json`, `tokens-dark.json`, `tokens-compact.json`,
`tokens-dark-compact.json`; every component token (L and D, as emitted CSS vars) in
`component-tokens.json`; palettes in `palettes.json` — all in
`screenshots/2026-12-08_ant-reference-renders/data/` (regenerate: `tools/ant-reference/run.sh tokens`).

**Seeds:** colorPrimary `#1677ff` (D `#1668dc`), colorSuccess `#52c41a` (D `#49aa19`), colorWarning
`#faad14` (D `#d89614`), colorError `#ff4d4f` (D `#dc4446`), colorInfo = colorLink = primary,
colorTextBase `#000`/`#fff`, colorBgBase `#fff`/`#000`. Dark/compact values are *generated* from the same
seeds; never invert light values by hand.

### 1.1 Status families (Bg · BgHover · Border · BorderHover · Hover · **base** · Active · TextHover · Text · TextActive)

| | L | D |
|---|---|---|
| Primary | #e6f4ff #bae0ff #91caff #69b1ff #4096ff **#1677ff** #0958d9 #4096ff #1677ff #0958d9 | #15325b #15417e #15325b #15417e #3c89e8 **#1668dc** #1554ad #3c89e8 #1668dc #1554ad |
| Success | #f6ffed #d9f7be #b7eb8f #95de64 #95de64 **#52c41a** #389e0d #73d13d #52c41a #389e0d | #162312 #1d3712 #274916 #306317 #306317 **#49aa19** #3c8618 #6abe39 #49aa19 #3c8618 |
| Warning | #fffbe6 #fff1b8 #ffe58f #ffd666 #ffd666 **#faad14** #d48806 #ffc53d #faad14 #d48806 | #2b2111 #443111 #594214 #7c5914 #7c5914 **#d89614** #aa7714 #e8b339 #d89614 #aa7714 |
| Error | #fff2f0 #fff1f0 #ffccc7 #ffa39e #ff7875 **#ff4d4f** #d9363e #ff7875 #ff4d4f #d9363e | #2c1618 #451d1f #5b2526 #7e2e2f #e86e6b **#dc4446** #ad393a #e86e6b #dc4446 #ad393a |
| Info | #e6f4ff #bae0ff #91caff #69b1ff #69b1ff **#1677ff** #0958d9 #4096ff #1677ff #0958d9 | #111a2c #112545 #15325b #15417e #15417e **#1668dc** #1554ad #3c89e8 #1668dc #1554ad |

Error extras: BgFilledHover L #ffdfdc D #441e1f, BgActive L #ffccc7 D #5b2526. Link: L #1677ff, hover
**#69b1ff**, active #0958d9; D #1668dc, hover **#15417e** (darker than rest!), active #1554ad.
D: colorPrimaryBorder == colorPrimaryBg (#15325b) — focus rings and "filled" actives look flat in dark.
Outlines (focus shadows): controlOutline L `#0591ff/10%` D `#1775f9/31%`; colorErrorOutline
`#ff2605/6%` / `#ee2638/11%`; colorWarningOutline `#ffd705/10%` / `#ad6b00/15%`.

### 1.2 Neutrals

| token | L | D |
|---|---|---|
| colorText (=Heading) | #000/88% | #fff/85% |
| colorTextSecondary (=Label) | #000/65% | #fff/65% |
| colorTextTertiary (=Description, colorIcon) | #000/45% | #fff/45% |
| colorTextQuaternary (=Disabled, Placeholder) | #000/25% | #fff/25% |
| colorIconHover | #000/88% | #fff/85% |
| colorFill / Secondary / Tertiary / Quaternary | #000/15% · 6% · 4% · 2% | #fff/18% · 12% · 8% · 4% |
| colorFillAlter · colorFillContent · FillContentHover | #000/2% · 6% · 15% | #fff/4% · 12% · 18% |
| colorBgContainer · Elevated · Layout | #fff · #fff · #f5f5f5 | #141414 · #1f1f1f · #000 |
| colorBgSpotlight (tooltip) · colorBgMask | #000/85% · #000/45% | #424242 · #000/45% |
| colorBgContainerDisabled · BgTextHover · BgTextActive | #000/4% · 6% · 15% | #fff/8% · 12% · 18% |
| colorBgSolid · Hover · Active | #000 · #000/75% · #000/95% | #fff/95% · #fff · #fff/90% |
| colorBorder (=BorderDisabled) · BorderSecondary | #d9d9d9 · #f0f0f0 | #424242 · #303030 |
| colorSplit | #050505/6% | #fdfdfd/12% |
| controlItemBgHover · Active · ActiveHover · ActiveDisabled | #000/4% · #e6f4ff · #bae0ff · #000/15% | #fff/8% · #15325b · #15417e · #fff/18% |
| controlTmpOutline | #000/2% | #fff/4% |

colorTextLightSolid / colorWhite `#fff` in both. colorBgBlur — / `#fff/4%`.

### 1.3 Sizes (default | compact)

| token | value |
|---|---|
| controlHeight · SM · LG · XS | 32 · 24 · 40 · 16 \| C 28 · 21 · 35 · 14 |
| fontSize · SM · LG · XL | 14 · 12 · 16 · 20 \| C 12 · 10 · 14 · 16 |
| fontSizeHeading1–5 | 38 · 30 · 24 · 20 · 16 \| C 32 · 26 · 20 · 16 · 14 |
| lineHeight · LG · SM (→ px) | 1.5714 (22) · 1.5 (24) · 1.6667 (20) \| C 1.6667 (20) · 1.5714 (22) · 1.8 (18) |
| lineHeightHeading1–5 | 1.2105 · 1.2667 · 1.3333 · 1.4 · 1.5 (→ 46 · 38 · 32 · 28 · 24 px) |
| fontSizeIcon · fontWeightStrong | 12 (C 10) · **600** (strong/titles; a few headers use 500) |
| borderRadius · XS · SM · LG · Outer | **6** · 2 · 4 · 8 · 4 (same in C) |
| lineWidth · lineWidthBold · lineWidthFocus · controlOutlineWidth | 1 · 2 · **3** · 2 |
| controlInteractiveSize (checkbox/radio box) | 16 (C 14) |
| padding XXS·XS·SM··MD·LG·XL | 4 · 8 · 12 · 16 · 20 · 24 · 32 \| C 4 · 4 · 8 · 8 · 16 · 16 · 32 |
| margin XXS·XS·SM··MD·LG·XL·XXL | 4 · 8 · 12 · 16 · 20 · 24 · 32 · 48 \| C 4 · 4 · 8 · 8 · 16 · 16 · 32 · 48 |
| controlPaddingHorizontal · SM | 12 · 8 |
| opacityLoading · zIndexPopupBase · sizePopupArrow | 0.65 · 1000 · 16 |

### 1.4 Motion

Durations: Fast **0.1s**, Mid **0.2s**, Slow **0.3s**. Easings: EaseInOut `(0.645,0.045,0.355,1)` (the
default for almost every state change), EaseOut `(0.215,0.61,0.355,1)`, EaseOutCirc `(0.08,0.82,0.17,1)`,
EaseInOutCirc `(0.78,0.14,0.15,0.86)`, EaseOutBack `(0.12,0.4,0.29,1.46)`, EaseInBack
`(0.71,-0.46,0.88,0.6)`, EaseInQuint `(0.755,0.05,0.855,0.06)`, EaseOutQuint `(0.23,1,0.32,1)`.
Popup motions (CSS keyframes): **slide-up** (Select/Dropdown/Cascader popups) `scaleY .8→1` + opacity
0→1, origin top-left, 0.2s EaseOutQuint (leave EaseInQuint); **zoom-big** (Popover/Popconfirm) `scale
.8→1` + opacity, 0.2s EaseOutCirc, origin = arrow side; **zoom-big-fast** (Tooltip) same, 0.1s;
**zoom** (Modal) `scale .2→1` + opacity, 0.3s EaseOutCirc from the click point; mask **fade** 0.2s
linear; **move-up** (message) 0.2s EaseOutCirc.

### 1.5 Shadows (layers)

| token | L | D |
|---|---|---|
| boxShadow = boxShadowSecondary (popups, modal, dropdowns) | `0 6 16 0 #000/8%`, `0 3 6 -4 #000/12%`, `0 9 28 8 #000/5%` | same geometry, `#fff/1.6%`, `#fff/2.4%`, `#fff/1%` (≈ invisible) |
| boxShadowTertiary (cards, segmented thumb) | `0 1 2 0 #000/5%`, `0 1 6 -1 #000/3%`, `0 2 4 0 #000/3%` | `#fff/1%`, `#fff/0.6%`, `#fff/0.6%` |
| boxShadowCard (hoverable card hover) | `0 1 2 -2 #000/16%`, `0 3 6 0 #000/12%`, `0 5 12 4 #000/9%` | `#fff/3.2%`, `#fff/2.4%`, `#fff/1.8%` |
| boxShadowPopoverArrow | `2 2 5 0 #000/5%` | `2 2 5 0 #fff/1%` |
| boxShadowDrawerRight (Left mirrors x) | `-6 0 16 0 #000/8%`, `-3 0 6 -4 #000/12%`, `-9 0 28 8 #000/5%` | white variants |

**Dark mode has effectively no drop shadows**: elevation = background step (#000 layout → #141414
container → #1f1f1f elevated), not shadow. Buttons keep a 2px "lip" shadow (§3).

### 1.6 Focus

* Clickables (Button, Tag.CheckableTag, tabs, pagination, menu items, links, switches,
  checkbox/radio boxes, collapse headers, close buttons…) on **`:focus-visible` only**:
  `outline: 3px solid colorPrimaryBorder` (L `#91caff`, D `#15325b`), `outline-offset: 1px`, follows the
  radius, **no transition** (`transition: outline-offset 0s, outline 0s`). Danger buttons use the same
  blue ring. ⇒ QML: draw a 3px ring 1px outside the control when `visualFocus`.
* Text fields never get an outline: border → colorPrimary + `0 0 0 2 controlOutline` spread shadow
  (status: error/warning outline colors), animated by `transition: all 0.2s` (§4).
* Slider handle and Rate star have their own focus (§5.4, §5.5); Pagination items use a 1 px ring.

### 1.7 Wave (click ripple) — Button (not text/link variants), Checkbox, Radio, Switch

A `div.ant-wave` is inserted over the clicked element: same rect (left/top = −border width), same
border-radius, `color` = target's computed border-top-color, else background-color (white/transparent
skipped; default button hovered → `#4096ff`, primary → `#1677ff`, switch → track color).
Start `box-shadow: 0 0 0 0 currentColor; opacity .2` → end `box-shadow: 0 0 0 6px currentColor; opacity 0`.
Timing: box-shadow **0.4s** + opacity **2s**, both EaseOutCirc `(0.08,0.82,0.17,1)`; Checkbox and
non-button Radio ("wave-quick", target = the 16px box) use **0.3s/0.3s EaseInOut**. No wave when
disabled or loading. QML: an outer rounded-rect stroke growing 0→6px while fading .2→0.

---------------------------------------------------------------------------------------------------
## 2. Palettes, fonts, icons

### 2.1 Preset palettes (index 1–10; 6 = the seed; `blue6` etc. are tokens; magenta ≡ pink)

| | L 1 … 10 |
|---|---|
| blue | #e6f4ff #bae0ff #91caff #69b1ff #4096ff **#1677ff** #0958d9 #003eb3 #002c8c #001d66 |
| purple | #f9f0ff #efdbff #d3adf7 #b37feb #9254de **#722ed1** #531dab #391085 #22075e #120338 |
| cyan | #e6fffb #b5f5ec #87e8de #5cdbd3 #36cfc9 **#13c2c2** #08979c #006d75 #00474f #002329 |
| green | #f6ffed #d9f7be #b7eb8f #95de64 #73d13d **#52c41a** #389e0d #237804 #135200 #092b00 |
| magenta = pink | #fff0f6 #ffd6e7 #ffadd2 #ff85c0 #f759ab **#eb2f96** #c41d7f #9e1068 #780650 #520339 |
| red | #fff1f0 #ffccc7 #ffa39e #ff7875 #ff4d4f **#f5222d** #cf1322 #a8071a #820014 #5c0011 |
| orange | #fff7e6 #ffe7ba #ffd591 #ffc069 #ffa940 **#fa8c16** #d46b08 #ad4e00 #873800 #612500 |
| yellow | #feffe6 #ffffb8 #fffb8f #fff566 #ffec3d **#fadb14** #d4b106 #ad8b00 #876800 #614700 |
| volcano | #fff2e8 #ffd8bf #ffbb96 #ff9c6e #ff7a45 **#fa541c** #d4380d #ad2102 #871400 #610b00 |
| geekblue | #f0f5ff #d6e4ff #adc6ff #85a5ff #597ef7 **#2f54eb** #1d39c4 #10239e #061178 #030852 |
| gold | #fffbe6 #fff1b8 #ffe58f #ffd666 #ffc53d **#faad14** #d48806 #ad6800 #874d00 #613400 |
| lime | #fcffe6 #f4ffb8 #eaff8f #d3f261 #bae637 **#a0d911** #7cb305 #5b8c00 #3f6600 #254000 |

| | D 1 … 10 (`presetDarkPalettes` == dark tokens `blue1…blue10`) |
|---|---|
| blue | #111a2c #112545 #15325b #15417e #1554ad **#1668dc** #3c89e8 #65a9f3 #8dc5f8 #b7dcfa |
| purple | #1a1325 #24163a #301c4d #3e2069 #51258f **#642ab5** #854eca #ab7ae0 #cda8f0 #ebd7fa |
| cyan | #112123 #113536 #144848 #146262 #138585 **#13a8a8** #33bcb7 #58d1c9 #84e2d8 #b2f1e8 |
| green | #162312 #1d3712 #274916 #306317 #3c8618 **#49aa19** #6abe39 #8fd460 #b2e58b #d5f2bb |
| magenta = pink | #291321 #40162f #551c3b #75204f #a02669 **#cb2b83** #e0529c #f37fb7 #f8a8cc #fad2e3 |
| red | #2a1215 #431418 #58181c #791a1f #a61d24 **#d32029** #e84749 #f37370 #f89f9a #fac8c3 |
| orange | #2b1d11 #442a11 #593815 #7c4a15 #aa6215 **#d87a16** #e89a3c #f3b765 #f8cf8d #fae3b7 |
| yellow | #2b2611 #443b11 #595014 #7c6e14 #aa9514 **#d8bd14** #e8d639 #f3ea62 #f8f48b #fafab5 |
| volcano | #2b1611 #441d12 #592716 #7c3118 #aa3e19 **#d84a1b** #e87040 #f3956a #f8b692 #fad4bc |
| geekblue | #131629 #161d40 #1c2755 #203175 #263ea0 **#2b4acb** #5273e0 #7f9ef3 #a8c1f8 #d2e0fa |
| gold | #2b2111 #443111 #594214 #7c5914 #aa7714 **#d89614** #e8b339 #f3cc62 #f8df8b #faedb5 |
| lime | #1f2611 #2e3c10 #3e4f13 #536d13 #6f9412 **#8bbb11** #a9d134 #c9e75d #e4f88b #f0fab5 |

**10-step rule** (`@ant-design/colors` `generate`, HSV of the seed `h,s,v`): steps 1–5 (i = 5…1 above the
base) hue `h∓2i` (− if 60≤h≤240 else +), sat `s−0.16i` (step 1 capped at 0.10, min 0.06), value `v+0.05i`;
step 6 = seed; steps 7–10 (i = 1…4) hue `h±2i`, sat `s+0.05i` (i=4: `s+0.16`), value `v−0.15i`; s/v
rounded to 0.01. **Dark**: dark[k] = mix(`#141414`, light[idx], amount) with (idx,amount%) per k=1…10:
(7,15) (6,25) (5,30) (5,45) (5,65) (5,85) (4,90) (3,95) (2,97) (1,98) — idx 0-based into the light list.

### 2.2 Fonts

* `fontFamily`: `-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial,
  'Noto Sans', sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji'`.
* `fontFamilyCode`: `'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, Courier, monospace`.
* Every component root sets font-family, font-size 14, line-height 1.5714 (22 px), color colorText,
  `list-style:none`. Text baseline: a 32 px control = 1 px border + 4 px pad + 22 px line + 4 + 1.
* Renders here used the fallback sans (Noto Sans / Adwaita); metrics differ slightly from Segoe/SF.

### 2.3 Icons (`@ant-design/icons`)

* `<span class="anticon">` inline-flex, `line-height:0`, `vertical-align:-0.125em`, color inherits;
  `<svg viewBox="64 64 896 896" width="1em" height="1em" fill="currentColor">` → an icon is the font
  size: **14 px** in 14 px controls, 16 in LG buttons, 12 in select arrows/clear, 10 in tag/close-x of
  multi-select, 7 in InputNumber handlers. Paths in `@ant-design/icons-svg/lib/asn/*.js`.
* Spinning icons (`LoadingOutlined`, `<Icon spin>`): `loadingCircle` = rotate 360° **1s linear infinite**.
* Icon ↔ text gaps (measured): Button 8 (`iconGap`, all sizes), Input prefix/suffix 4, Menu item 10
  (`iconMarginInlineEnd`), Dropdown item 8, Tabs 12, Tag 7 (icon 12 px), Alert 8 (12 with description,
  icon 24), Steps icon→title 8.

---------------------------------------------------------------------------------------------------
## 3. Button (`button.ant-btn`)

| size | height | padding-x (+1 border) | radius | font / line | icon | icon-only | round |
|---|---|---|---|---|---|---|---|
| small | 24 | 7 | 4 | 14 / 22 | 14 | 24×24 | r 24 |
| middle | 32 | 15 | 6 | 14 / 22 | 14 | 32×32 | r 32 |
| large | 40 | 15 | 8 | **16 / 25.14** | 16 | 40×40 | r 40 |

* inline-flex, centered, `gap 8` between icon and label (`iconPlacement="end"` puts the icon after);
  weight **400**; text `white-space: nowrap`. Label box is 22 px tall at y = 5 (middle), 1 (small).
* `shape="circle"` = radius 50 % and width = height; `shape="round"` = radius = height (pill);
  `block` = width 100 %. Icon glyph is 14 px but its path fills ≈12.5 px of the box.
* Every variant has a **1 px border** (transparent when invisible) → no layout shift between variants.
* Transition: `color, background-color, border-color, box-shadow, opacity` **0.2s EaseInOut**.
* Focus: §1.6 ring (3 px `colorPrimaryBorder`, offset 1) — also for danger. Wave: §1.7 (not text/link).
* Loading: whole button `opacity .65`, `cursor: default`, no hover change; `LoadingOutlined` takes the
  icon slot (14 px, rotating 1 s linear), the icon slot animates `width, opacity, margin` 0.3s EaseInOut;
  icon-only loading shows only the spinner.
* Disabled (all variants except text/link): bg colorBgContainerDisabled, text colorTextDisabled,
  **border colorBorder appears even on primary/solid/filled**, shadow none, `cursor: not-allowed`.
  text/link disabled: only text colorTextDisabled.

Colors — `bg · border · text` per state (rest / hover / active); `—` transparent. Shadow = a 2 px lip
`0 2 0 0 <c>` (no blur) on solid/outlined/dashed; none on text/link/ghost/filled.

**Light**

| type | rest | hover | active | shadow |
|---|---|---|---|---|
| primary | #1677ff · — · #fff | #4096ff | #0958d9 | #0591ff/10% |
| default | #fff · #d9d9d9 · #000/88% | #fff · #4096ff · #4096ff | #fff · #0958d9 · #0958d9 | #000/2% |
| dashed | as default, border dashed | as default | as default | #000/2% |
| text | — · — · #000/88% | #000/4% bg | #000/15% bg | none |
| link | — · — · #1677ff | text #69b1ff | text #0958d9 | none |
| primary danger | #ff4d4f · — · #fff | #ff7875 | #d9363e | #ff2605/6% |
| default/dashed danger | #fff · #ff4d4f · #ff4d4f | border+text #ff7875 | border+text #d9363e | #ff2605/6% |
| text danger | — · — · #ff4d4f | #fff2f0 · #ff7875 text | #ffccc7 · #d9363e | none |
| link danger | text #ff4d4f | #ff7875 | #d9363e | none |
| ghost primary / default / danger | — · border = text = #1677ff / **#fff** / #ff4d4f | #4096ff / #4096ff / #ff7875 | #0958d9 / #0958d9 / #d9363e | none |
| filled (color default) | #000/4% · — · #000/88% | #000/6% | #000/15% | none |
| filled primary | #e6f4ff · — · #1677ff | #bae0ff | #91caff | none |
| solid (color default) | #000 · — · #fff | #000/75% | #000/95% | #000/2% |
| disabled | #000/4% · #d9d9d9 · #000/25% | — | — | none |

**Dark**

| type | rest | hover | active | shadow |
|---|---|---|---|---|
| primary | #1668dc · — · #fff | #3c89e8 | #1554ad | #1775f9/31% |
| default/dashed | #141414 · #424242 · #fff/85% | #141414 · #3c89e8 · #3c89e8 | · #1554ad · #1554ad | #fff/4% |
| text | — · — · #fff/85% | #fff/8% bg | #fff/18% bg | none |
| link | text #1668dc | **#15417e** (darker) | #1554ad | none |
| primary danger | #dc4446 · — · #fff | #e86e6b | #ad393a | #ee2638/11% |
| default/dashed danger | #141414 · #dc4446 · #dc4446 | #e86e6b | #ad393a | #ee2638/11% |
| text danger | — · — · #dc4446 | #2c1618 · #e86e6b | #5b2526 · #ad393a | none |
| ghost primary / default / danger | #1668dc / **#141414** (invisible on dark) / #dc4446 | #3c89e8 / #3c89e8 / #e86e6b | #1554ad / #1554ad / #ad393a | none |
| filled / filled primary | #fff/8% · #fff/85% / #15325b · #1668dc | #fff/12% / #15417e | #fff/18% / **#15325b (= rest)** | none |
| solid (color default) | #fff/95% · — · **#000** | #fff | #fff/90% | #fff/4% |
| disabled | #fff/8% · #424242 · #fff/25% | — | — | none |

Preset `color` (purple, cyan, …): solid bg = color-6 (D dark-6), hover 5, active 7; outlined/dashed:
border+text color-6; filled bg color-1; lip shadow `0 2 0 <color>ShadowColor` (e.g. purple
`#9b05ff/6%`, D `#5f07e8/8%`).

Component tokens (values = the tables above): paddingInline 15 / LG 15 / SM 7, paddingBlock 4 / SM 0 /
LG 7, contentFontSize 14 / SM 14 / LG 16, contentLineHeight 1.5714 / LG 1.5, fontWeight 400, iconGap 8,
onlyIconSize inherit, default/primary/dangerShadow (lip colours above), primaryColor = dangerColor #fff,
solidTextColor #fff | #000, defaultColor/Bg/BorderColor, defaultHover*/defaultActive* (= primary hover/active
for colour+border, bg unchanged), textTextColor/Hover/Active = colorText, textHoverBg #000/4% | #fff/8%,
linkHoverBg —, ghostBg —, defaultGhostColor = defaultGhostBorderColor #fff | #141414, borderColorDisabled /
defaultBorderColorDisabled colorBorder, defaultBgDisabled = dashedBgDisabled #000/4% | #fff/8%.

---------------------------------------------------------------------------------------------------
## 4. Input family

### 4.1 Input (`input.ant-input`, or `span.ant-input-affix-wrapper > input` when it has affixes)

| size | height | padding | radius | font / line |
|---|---|---|---|---|
| small | 24 | 0 7 | 4 | 14 / 22 |
| middle | 32 | 4 11 | 6 | 14 / 22 |
| large | 40 | 7 11 | 8 | 16 / 24 |

`transition: all 0.2s ease` (inputs use plain `ease`, not EaseInOut); caret = text color; placeholder
colorTextPlaceholder (L #000/25%, D #fff/25%); `cursor:text`. Default width 100 % of the parent.

Variants — `bg · border` (border is 1 px solid unless noted):

| variant | rest | hover | focus | disabled |
|---|---|---|---|---|
| outlined L | #fff · #d9d9d9 | #fff · #4096ff | #fff · #1677ff + shadow `0 0 0 2 #0591ff/10%` | #000/4% · #d9d9d9, text #000/25% |
| outlined D | #141414 · #424242 | · #3c89e8 | · #1668dc + `0 0 0 2 #1775f9/31%` | #fff/8% · #424242, text #fff/25% |
| filled L | #000/4% · — | #000/6% · — | **#fff** · #1677ff, no shadow | #000/4% · **#d9d9d9** |
| filled D | #fff/8% · — | #fff/12% | #141414 · #1668dc | #fff/8% · #424242 |
| borderless | — · none (padding 5 11) | — | **outline 1 px solid colorPrimary, offset −1** | text disabled |
| underlined | container bg, **bottom border only** #d9d9d9 \| #424242, radius 0 | bottom #4096ff \| #3c89e8 | bottom #1677ff \| #1668dc, no shadow | text disabled |

Status (outlined) — border rest · hover · focus-shadow:
error L #ff4d4f · **#ffa39e** (lighter) · `0 0 0 2 #ff2605/6%` (border stays #ff4d4f); D #dc4446 ·
**#7e2e2f** (darker) · `#ee2638/11%`. warning L #faad14 · #ffd666 · `#ffd705/10%`; D #d89614 · #7c5914 ·
`#ad6b00/15%`. Filled+error: bg colorErrorBg (#fff2f0 | #2c1618) **text colorError**, hover bg
#fff1f0 | #451d1f, focus bg container + border colorError. Underlined+error: bottom border colorError,
hover #ffa39e | #7e2e2f. Disabled keeps the status border colour.

**Affix wrapper** (prefix/suffix/allowClear/showCount/Password): the wrapper carries the border/bg/
padding (4 11) and states (focus via `:focus-within`, z-index 1); inner input is borderless, 22 tall.
* prefix margin-right **4**, suffix margin-left **4**; prefix/suffix icons 14 px in **colorText**
  (not muted); disabled → colorTextDisabled.
* allowClear: `button.ant-input-clear-icon` 12 px (fontSizeIcon) close-circle-filled, colour
  colorTextQuaternary → hover colorIcon (#000/45% | #fff/45%) → active colorText, `transition color
  0.3s`; shown only when there is a value (`visibility:hidden` otherwise and when disabled).
* Password eye: 14 px, colorIcon → hover colorIconHover, `transition all 0.3s`.
* showCount: suffix text "5 / 20" colorTextDescription (#000/45% | #fff/45%), 14/22.

**Addons** (`addonBefore/After`, deprecated → `Space.Compact` + `Space.Addon`): table cells with
padding 0 11, bg colorFillAlter (**#000/2%** | #fff/4%), border 1 colorBorder, outer radius 6, text
colorText; the input loses the radius on the joined side; addon disabled: bg #000/4%, text disabled.

**Input.Search** (v6 = `Space.Compact`): input (radius `6 0 0 6`, margin-right −1) + default icon button
32×32 (radius `0 6 6 0`) with `SearchOutlined`; `enterButton` → primary button (pad 0 15). z-index
juggling: input 2 / hover 4 / focus 3; button 2 / hover 4 / focus 5.

### 4.2 TextArea (`textarea.ant-input`)
Same colours/states as Input; padding 4 11, radius 6, line 22, `transition all 0.3s`, `resize:
vertical`, min-height 32. `showCount`: counter is **absolutely positioned below** the box (top =
height, right 0), colorTextDescription, does not take layout space inside the border.

### 4.3 InputNumber (`div.ant-input-number`)
* Default width **90** (controlWidth); height 32/24/40; padding 0 11 (SM 0 7); inner input padding
  4 0 (LG 7 0); radius 6/4/8; same border/bg/focus/status/variant colours as Input.
* Handlers (`.ant-input-number-actions`): absolutely positioned on the right edge, **width 22**,
  **opacity 0, width 0 until the control is hovered** (then 22 × full height), bg colorBgContainer
  (filled variant: #f0f0f0 | #303030), border-left 1 colorBorder; two halves 15 + 15 separated by a
  1 px colorBorder line; up/down arrows 7 px (handleFontSize) colorTextDescription.
  Hovered half grows to **60 %** height (18 vs 12), arrow + border → colorPrimary; pressed half bg
  colorFillAlter (#000/2% | #fff/4%). `transition all 0.2s linear`.
* `mode="spinner"` (v6): `[–] value [+]` — 37 px buttons (padding 0 11, 14 px minus/plus icons,
  colorText) separated by 1 px colorBorder lines; value centered, padding 4 11.

Component tokens (Input & InputNumber): paddingBlock 4 / SM 0 / LG 7, paddingInline 11 / SM 7 / LG 11,
inputFontSize 14 / SM 14 / LG 16, addonBg, hoverBorderColor, activeBorderColor, activeShadow,
errorActiveShadow, warningActiveShadow (values above), hoverBg = activeBg = container, lineWidthFocus 1.
InputNumber: controlWidth 90, handleWidth 22, handleFontSize 7, handleVisible auto, handleBg container,
filledHandleBg #f0f0f0 | #303030, handleHoverColor colorPrimary, handleActiveBg colorFillAlter,
handleBorderColor colorBorder, handleOpacity 0, handleVisibleWidth 0.

### 4.4 Select (`div.ant-select`, v6 DOM: `.ant-select-content` + `.ant-select-suffix`)
* Closed: same box as Input (height 32/24/40, padding 4 11 / 0 7 / 7 11, radius 6/4/8, border, bg,
  hover/focus colours, focus shadow `0 0 0 2 controlOutline`), but `transition all 0.3s ease` and
  `cursor:pointer`. Focus = the `.ant-select-focused` state (also while open). Filled variant: focus
  → bg container + border colorPrimary (no visible shadow).
* Value text colorText 14/22; placeholder colorTextPlaceholder; content has margin-right 6, then the
  **12 px `DownOutlined` arrow in colorTextQuaternary** (#000/25% | #fff/25%) at padding-right 11.
  While the popup is open the selected value is drawn at **opacity 0.25**.
* allowClear: on hover/focus-within the arrow fades to opacity 0 and a 12 px close-circle
  (colorTextQuaternary → hover colorIcon) fades in at the same spot (`opacity/color 0.2s`).
* Multiple: padding `1 11 1 3`; tags **24 high** (SM 16, LG 32), margin `2 4 2 0`, padding `0 4 0 8`,
  radius 4 (SM 2), bg colorFillSecondary (#000/6% | #fff/12%), 1 px transparent border, text 14/22
  (SM line 14); remove × 10 px colorIcon → hover colorIconHover; disabled: tag text #000/25%.
* Dropdown (`.ant-select-dropdown`): **4 px below** the select, same width, padding 4, radius 8, bg
  colorBgElevated (#fff | #1f1f1f), shadow boxShadowSecondary; options **32 high**, padding 5 12,
  radius 4, 14/22, gap 0. Option states: hover/keyboard-active bg colorFillTertiary (#000/4% |
  #fff/8%); selected bg controlItemBgActive (#e6f4ff | #15325b) + **font-weight 600**; selected+active
  #bae0ff | #15417e; disabled text colorTextDisabled; group title 12 px colorTextDescription (same
  32 px row), grouped options padding-left 24. Multiple mode: selected options show a `CheckOutlined`
  at the right in colorPrimary. List height 256 max (8 rows), virtual scroll.

Component tokens: optionHeight 32, optionPadding `5 12`, optionFontSize 14, optionSelectedFontWeight 600,
optionSelectedColor colorText, optionSelectedBg, optionActiveBg, multipleItemBg, multipleItemHeight 24 / SM 16
/ LG 32 (values above), multipleItemBorderColor —, multipleSelectorBgDisabled #000/4% | #fff/8%,
showArrowPaddingInlineEnd 18, selectAffixPadding 4, singleItemHeightLG 40, zIndexPopup 1050.

---------------------------------------------------------------------------------------------------
## 5. Selection controls

### 5.1 Checkbox (`label.ant-checkbox-wrapper > span.ant-checkbox(input) + span.ant-checkbox-label`)
* Box **16×16**, border 1 colorBorder, radius **4**, bg container, vertically centred on the 22 px
  line (y = 3). Label `padding: 0 8` (→ 8 px gap), 14/22 colorText; wrapper inline-flex,
  siblings in a group gap 8. `transition all 0.3s ease` on the box.
* Unchecked: hover/pressed → border colorPrimary (#1677ff | #1668dc) (only with a fine pointer).
* Checked: bg + border colorPrimary; hover/pressed → bg **colorPrimaryHover** (#4096ff | #3c89e8), border
  transparent. Tick = `::after` 5.71×9.14 with **2 px white right+bottom borders** rotated 45°, at
  left 25 %/top 50 % (translate −50 %); appears with `all 0.2s EaseOutBack (0.12,0.4,0.29,1.46)`
  **delay 0.1s** from scale 0; disappears `0.1s EaseInBack`, opacity 0.
* Indeterminate: box stays container/colorBorder (hover border colorPrimary, bg container); centre
  **8×8 square** colorPrimary (radius 0).
* Disabled: box bg colorBgContainerDisabled (#000/4% | #fff/8%), border colorBorder, tick/square
  colorTextDisabled (#000/25% | #fff/25%), label colorTextDisabled, cursor not-allowed.
  Checkbox.Group: inline-flex wrap, column-gap 8.
* Focus-visible: §1.6 ring on the box. Wave: quick variant on the box (§1.7).

### 5.2 Radio (`label.ant-radio-wrapper > span.ant-radio`)
* Circle 16×16, border 1 colorBorder, bg container; label padding 0 8; wrapper margin-right 8
  (wrapperMarginInlineEnd). Hover/pressed: border colorPrimary.
* Checked: **filled** circle colorPrimary (hover colorPrimaryHover, border transparent) with a
  **white 6 px dot** (dotSize) centred; dot animates from scale 0 with `all 0.3s EaseInOutCirc
  (0.78,0.14,0.15,0.86)`; box `transition all 0.2s`.
* Disabled: bg #000/4% | #fff/8%, border colorBorder, dot colorTextDisabled (dotColorDisabled), label
  disabled. Focus: §1.6 ring.

**Radio.Button** (`optionType="button"`): segments 32 high (SM 24 / LG 40, LG font 16), padding 0 15
(SM 0 7), joined with **margin-right −1**, outer radius 6 (SM 4, LG 8), 1 px separator `::before`
on non-first items (colorBorder, colorPrimary next to the checked one); `transition color,
background-color, box-shadow 0.2s ease`.

| state | outline (default) | solid (`buttonStyle="solid"`) |
|---|---|---|
| unchecked rest | bg container · border colorBorder · text colorText | same |
| unchecked hover / pressed | text colorPrimary (border unchanged) | same |
| checked rest | bg container · border + text colorPrimary, z-index 1 | bg + border colorPrimary · text #fff |
| checked hover | border + text #4096ff \| #3c89e8 | bg #4096ff \| #3c89e8 |
| checked pressed | #0958d9 \| #1554ad | bg #0958d9 \| #1554ad |
| disabled | bg #000/4% \| #fff/8% · text #000/25% | checked: bg **#000/15% \| #fff/18%** · border colorBorder · text #000/25% |

Tokens: radioSize 16, dotSize 6, radioColor #fff, radioBgColor colorPrimary, buttonPaddingInline 15,
wrapperMarginInlineEnd 8; button*/dot*Disabled colours as in the table.

### 5.3 Switch (`button.ant-switch > .ant-switch-handle + .ant-switch-inner`)
* Track **44×22** (SM 28×16), radius = height (pill), no border. Off: **colorTextQuaternary**
  (#000/25% | #fff/25%) → hover colorTextTertiary (#000/45% | #fff/45%). On: colorPrimary → hover
  colorPrimaryHover. Pressed = hover colour. `transition all 0.2s ease` (track).
* Knob 18×18 (SM 12), inset 2, white (#fff in **both** themes), shadow `0 2 4 0 #00230b/20%`; off
  x = 2, on x = 44−2−18 = 24 (SM 2 → 14); moves with `all 0.2s ease-in-out`. **Pressed: knob widens by
  ≈30 % (18 → 23.4, SM 12 → 15.6) toward the centre** (keeps the outer edge).
* Inner text (checkedChildren/unChecked): 12/22 #fff; padding `0 9 0 24` off / `0 24 0 9` on (SM 6/18);
  track grows to fit (e.g. "ON" → 57 wide). Text slides with margin transitions 0.2s ease-in-out.
* Loading: `opacity .65`, cursor not-allowed, `LoadingOutlined` inside the knob (14 px; on: colorPrimary,
  off: #000/65%), spinning 1 s linear.
* Disabled: whole control `opacity 0.65`, not-allowed. Focus: §1.6 ring around the track. Wave: on track.
Tokens: trackHeight 22 / SM 16, trackMinWidth 44 / SM 28, trackPadding 2, handleSize 18 / SM 12,
handleBg #fff, handleShadow `0 2 4 0 #00230b/20%`, innerMinMargin 9, innerMaxMargin 24, innerMinMarginSM 6,
innerMaxMarginSM 18.

### 5.4 Slider (`.ant-slider`)
* Root height 12 (padding 4 0, margin 11 5 → 34 tall in flow, 5 px side margin so the handle fits).
* Rail: 4 px high at y 4, radius 2, colorFillTertiary (#000/4% | #fff/8%) → root hover colorFillSecondary
  (#000/6% | #fff/12%). Track: colorPrimaryBorder (**#91caff** | #15325b) → hover colorPrimaryBorderHover
  (#69b1ff | #15417e). `transition background-color 0.2s`.
* Handle: **10×10 circle**, fill #fff (**D #1f1f1f**), ring `0 0 0 2 #91caff` (D #15325b), centred on the
  value (translateX −50 %, top 1). Hover/drag/focus: grows to **12×12** (inset −1), ring `0 0 0 2.5
  colorPrimary`, plus halo `outline: 6px solid colorPrimary/20%` (#1677ff/20% | #1668dc/20%);
  `transition inset, width, height, box-shadow, outline 0.2s`. A 14→17 px transparent `::before` is the
  hit area. Disabled ring #bfbfbf | #4f4f4f, track #000/4% | #fff/8%, no hover.
* Dots (`dots`/marks): 8×8 circles, 2 px border colorBorderSecondary (#f0f0f0 | #303030), in-range
  colorPrimaryBorder; fill container (D #1f1f1f); `border-color 0.3s`. Mark labels 14/22 centred under
  the dot at y 12+, in-range colorText, others colorTextDescription.
* Value tooltip = a normal Tooltip (§7.1) above the handle (shown while hovering/dragging).
Tokens: railSize 4, handleSize 10 / Hover 12, handleLineWidth 2 / Hover 2.5, dotSize 8 (colours above).

### 5.5 Rate (`ul.ant-rate > li.ant-rate-star`)
* Stars 20 px (SM 15, LG 25; `StarFilled`), step 28 (margin-right 8), full star colour **#fadb14**
  (starColor; D #d8bd14), empty colorFillContent (#000/6% | #fff/12%). Half = left-half clip of the full
  star (`.ant-rate-star-first`, width 50 %).
* Hovered star **scale(1.1)** (`transition all 0.2s`); keyboard focus: same scale + `outline 1px dashed
  starColor`. Disabled: no hover/scale.

### 5.6 Segmented (`.ant-segmented`)
* Track: padding 2, bg **colorBgLayout** (#f5f5f5 | **#000**), radius 6 (SM 4, LG 8); height 32/24/40.
* Items: height 28/20/36, label padding 0 11 (SM 0 7), 14/28 (LG 16/36), radius 4 (SM 2, LG 6; `shape=
  "round"` pill); text colorTextSecondary → hover colorText; hover fill (item `::after`) colorFillSecondary
  (#000/6% | #fff/12%), pressed colorFill (#000/15% | #fff/18%); `transition color 0.2s`, fill
  `opacity, background-color 0.2s`.
* Selected: bg #fff (D **#1f1f1f**), text colorText, shadow boxShadowTertiary. On change a thumb slides:
  `transform, width 0.3s EaseInOut`. Disabled item colorTextDisabled. Icon + label gap 6 (`marginSM/2`).
Tokens: trackPadding 2, trackBg, item*Color/Bg (values above).

### 5.7 Tag.CheckableTag
12/20, padding 0 7, radius 4, transparent 1 px border, text colorText; hover bg colorFillSecondary
(#000/6%) + text colorPrimary; checked bg colorPrimary text #fff → hover #4096ff → pressed #0958d9;
disabled text #000/25% (checked: bg #000/4%). `transition all 0.2s`.

---------------------------------------------------------------------------------------------------
## 6. Progress & Spin

### 6.1 Progress (`.ant-progress`)
* **Line**: rail **8 px** (size small: 6), radius 100 (pill), rail colorFillSecondary (#000/6% |
  #fff/12% = remainingColor); bar colorPrimary (defaultColor) / exception colorError / success
  (100 % or `status="success"`) colorSuccess; bar `transition all 0.3s EaseInOutCirc`. `success.percent`
  draws a second green segment from the start under the main bar.
* Info (right of the rail, margin-left 8): text 14 px, **line-height 1** (12 px for small), colorText;
  width ≈ 2 em reserved. 100 %/success → `CheckCircleFilled` colorSuccess, exception → `CloseCircleFilled`
  colorError (icon = font size).
* **Active** (`status="active"`): a white overlay `::after` on the bar (radius 100) animates
  `antProgressLTRActive` **2.4s EaseOutQuint infinite**: 0 % `translateX(−100%) scaleX(0)` opacity .1 →
  20 % same, opacity .5 → 100 % `translateX(0) scaleX(1)` opacity 0 (a shine sweeping left→right).
* **Steps** (`steps={5}`): blocks **14×8** (size small: **2×8**), **gap 2**,
  radius 0, filled colorPrimary, rest colorFillSecondary, `transition all 0.3s`; info margin-left 8.
* **Circle**: SVG viewBox 100, circle r 47, stroke-width 6 (= 7.2 px at 120 px), **round caps**,
  rail colorFillSecondary, path colour as line; starts at 12 o'clock (rotate −90°), clockwise;
  `stroke-dashoffset .3s ease`. Default size **120** (small 60); centre text colorText, font =
  size × 0.15 + 6 (**24** at 120, 15 at 60), line 1; success/exception show `CheckOutlined` /
  `CloseOutlined` at 1.17 em in colorSuccess/colorError. Sizes ≤ 20: stroke grows (15 at 20 px), no text.
* **Dashboard**: same circle with a **75° gap at the bottom** (dasharray = 285/360 of the
  circumference, rotated 127.5°).
Tokens: defaultColor colorPrimary, remainingColor #000/6% | #fff/12%, circleTextColor colorText,
lineBorderRadius 100, circleTextFontSize 1em, circleIconFontSize 1.1667em.

### 6.2 Spin (`.ant-spin`, 4-dot indicator)
* Indicator box **20** (small 14, large 32), colour colorPrimary. The dot square is rotated 45° and spins
  `antRotate` (45° → 405°) **1.2s linear infinite**.
* 4 circular dots of `(size − 2)/2` = **9** (6, 15) px at the corners of the box, `scale(0.75)`, base
  opacity 0.3, each `antSpinMove` (→ opacity 1) **1s linear infinite alternate**, delays 0 / 0.4 / 0.8 /
  1.2 s (TL, TR, BR, BL).
* With `description`/tip: column, gap 12, text 14/14 colorPrimary. Nested (`<Spin>` around content):
  content `opacity .5`, pointer-events none, plus `::after` overlay colorBgContainer at opacity 0.4
  (`all 0.3s`); spinner centred (contentHeight 400 max).
Tokens: dotSize 20, dotSizeSM 14, dotSizeLG 32, contentHeight 400.

---------------------------------------------------------------------------------------------------
## 7. Overlays

Shared: popup surfaces use colorBgElevated (#fff | #1f1f1f) and boxShadowSecondary (§1.5; ≈none in
dark). Tooltip/Popover/Popconfirm/Dropdown draw their shadow as `filter: drop-shadow(0 6 16 #000/8%)
drop-shadow(0 3 6 #000/12%) drop-shadow(0 9 28 #000/5%)` so the **arrow is shadowed with the body**.
**Arrow** (all arrowed popups): 16×8 shape filled with the popup bg, clip path
`M0 8 A4 4 0 0 0 2.83 6.83 L6.59 3.07 A2 2 0 0 1 9.41 3.07 L13.17 6.83 A4 4 0 0 0 16 8Z` (triangle,
tip radius 2, flared base radius 4), tip 8 px beyond the body; a rotated 8.97 px square (radius
`0 0 2 0`) behind it carries boxShadowPopoverArrow. Arrow is 12 px from the edge for start/end
placements (arrowOffsetHorizontal 12, vertical 8). Select/Dropdown popups sit 4 px from the trigger.

### 7.1 Tooltip
Body padding **6 8**, min-height 32, radius 6, bg **colorBgSpotlight** (#000/85% | **#424242**), text #fff
14/22, max-width 250, z 1070. Preset `color="pink"` → bg pink-6 #eb2f96, custom colour as given, text
#fff. Motion zoom-big-fast 0.1 s; open delay 0.1 s, close 0.1 s.

### 7.2 Popover / Popconfirm
Popover: padding 12, radius **8**, bg elevated, min-width 177 (titleMinWidth), title 14/**600** margin-bottom 8,
content 14/22 colorText, z 1030. Popconfirm (z 1060): row = `ExclamationCircleFilled` 14 px colorWarning +
8 gap + [title 14/600, description margin-top 4]; buttons row right-aligned, margin-top 8, **small
buttons (24 high)** gap 8: Cancel default, OK primary.

### 7.3 Dropdown menu (`.ant-dropdown-menu`)
* Surface padding 4, radius 8, bg elevated, boxShadowSecondary; width = content (min = trigger width
  for `Select`-like use).
* Items **32 high**, padding **5 12**, radius **4**, 14/22 colorText; icon 14 + gap 8; `extra` (shortcut)
  right-aligned 12 px colorTextDescription, padding-left 16. Hover/keyboard-active bg controlItemBgHover
  (#000/4% | #fff/8%); selected (selectable menus) bg controlItemBgActive (#e6f4ff | #15325b) + text
  colorPrimary; disabled text colorTextDisabled (no hover). **Danger**: text colorError; hover **bg colorError,
  text #fff** (D #dc4446 / #fff). Focus-visible ring §1.6.
* Group title: padding 5 12, 14/22 **colorTextDescription**; grouped items inset 8 px each side.
  Divider: 1 px colorSplit (#050505/6% | #fdfdfd/12%), margin 4 0, full width of the surface.
* Submenu title padding `5 24 5 12`, `RightOutlined` **12 px colorIcon** absolutely at right 8;
  the submenu is the same surface opened to the right. Motion slide-up 0.2 s.
Tokens: paddingBlock 5, zIndexPopup 1050, arrowOffsetHorizontal 12, arrowOffsetVertical 8.

### 7.4 Modal (`.ant-modal`)
* Width 520 default; container padding **20 24**, radius **8**, bg elevated (#fff | #1f1f1f),
  boxShadow. Header (transparent) margin-bottom 8; title **16/600/24** colorText; body 14/22; footer
  margin-top 12, right-aligned buttons (32 high) gap 8 (Cancel default + OK primary).
* Close: 32×32 at top 12 / right 12, radius 4, `CloseOutlined` 16 px colorIcon (#000/45% | #fff/45%);
  hover bg colorBgTextHover (#000/6% | #fff/12%) + colorIconHover; pressed bg #000/15% | #fff/18%.
* Mask colorBgMask #000/45% (both themes), fade 0.2 s; panel zoom 0.3 s (§1.4).
* **Modal.confirm/info/success/error/warning**: no header/close; 22 px filled icon (confirm/warning
  `ExclamationCircleFilled` colorWarning, info colorInfo, success colorSuccess, error colorError) +
  gap 12; title 16/600/24; content 14/22 margin-top 8 aligned with title; buttons margin-top 12
  (info/success/error/warning: only OK).
Tokens: contentPadding `20 24`, headerMarginBottom 8, footerMarginTop 12, titleFontSize 16,
titleLineHeight 1.5, contentBg/headerBg = elevated/—, confirmIconMarginInlineEnd 12, confirmBtnsMarginTop 12.

### 7.5 Drawer (`.ant-drawer`)
Default width 378 (size `large` 736), bg elevated, shadow boxShadowDrawerRight (§1.5). Header padding
16 24, border-bottom 1 colorSplit; **close button on the left**: 24×24 (padding 1 6), radius 4,
margin-right 8, colorIcon → hover colorIconHover + bg colorBgTextHover (`all 0.2s`); title 16/600/24;
`extra` right. Body padding 24 (scrolls). Footer padding **8 16**, border-top 1 colorSplit. Mask
#000/45%; panel slides from its edge, mask fades, both `all 0.3s`.

### 7.6 message & notification
* **message** notice: inline-flex pill-less card, padding **9 12**, radius 8, bg elevated, boxShadow,
  height 40; 16 px filled icon (info colorInfo, success colorSuccess, error colorError, warning
  colorWarning, loading `LoadingOutlined` colorPrimary spinning) + gap 8 + text 14/22 colorText.
  Stacked top-centre; enter = slide down from −64 px + fade (`transform, opacity 0.2s`); z 2010.
* **notification**: width **384**, padding **20 24**, radius 8, bg elevated, boxShadow; title
  **16/400/24** (not bold) colorText, padding-right 24 (close), description 14/22 margin-top 8; with type
  icon: 24 px filled icon in the status colour + gap 12 (text column at x 60); close 22×22 (padding 1 6,
  radius 4) at top 20 / right 24, colorIcon → hover colorIconHover + bg colorBgTextHover; actions row
  right-aligned margin-top 12. Stack top-right 24 px from the edges, slide in from the right 0.2 s;
  z 2050. Tokens: width 384, progressBg `linear-gradient(90deg, #69b1ff, #1677ff)` (D `#15417e → #1668dc`).

---------------------------------------------------------------------------------------------------
## 8. Navigation

### 8.1 Tabs (`.ant-tabs`)
* **Line** (default): tab padding **12 0** (SM 8 0, LG 16 0 + font 16), **gap 32** between tabs, nav
  height 46 / 38 / 56, nav margin-bottom 16, full-width 1 px bottom divider colorBorderSecondary (#f0f0f0 |
  #303030). Text 14/22 colorText → hover colorPrimaryHover (#4096ff | #3c89e8) → pressed colorPrimaryActive;
  selected **colorPrimary, weight 400**; disabled colorTextDisabled; text `transition all 0.3s`.
  Icon 14 + gap 12.
* **Ink bar**: 2 px colorPrimary at the nav bottom (over the divider), width = tab width, centred
  (`left: centre; translateX(−50%)`), slides with `width, left, right 0.3s ease`.
* **Card** (`type="card"`): tabs 40 high (SM 32, LG 48), padding 8 16 (SM 4 8, LG 11 16), gap 2,
  border 1 colorBorderSecondary, radius **8 8 0 0** (SM 6 6 0 0), inactive bg colorFillAlter (#000/2% |
  #fff/4%), active bg colorBgContainer with bottom border = container colour (merges with the content),
  active text colorPrimary; no ink bar; `transition color, background-color, border-color 0.3s EaseInOut`.
  editable-card: close × (12 px, colorIcon → hover colorIconHover) margin-left 8; "+" add button
  40×40 same card style.
* Focus-visible (keyboard, `.ant-tabs-tab-focus`): §1.6 ring on the tab label (none on card tabs).
Tokens: horizontalItemPadding/Gutter/Margin, card* and item* colours as above; verticalItemPadding
`8 24`, verticalItemMargin `16 0 0 0` (tabPlacement left/right).

### 8.2 Menu (`ul.ant-menu`)
* Inline/vertical items **40 high**, line 40, **margin 4** (block and inline → item width = menu − 8),
  radius **8**, padding `0 16 0 24` (level 1), **+24 per nested level** (inlineIndent 24: level 2 = 48);
  icon 14 + gap 10; submenu title padding-right 34 for the arrow. Light menu bg colorBgContainer with a
  **1 px colorSplit right border** (inline/vertical); inline sub-list bg colorFillAlter (#000/2% | #fff/4%).
* Item states (light theme menu): hover bg colorBgTextHover (#000/6% | #fff/12%); pressed bg
  controlItemBgActive (#e6f4ff | #15325b); **selected bg controlItemBgActive + text colorPrimary**
  (no side bar: activeBarWidth 0); the parent submenu title stays colorText (inline); disabled
  colorTextDisabled; **danger** text colorError, selected/pressed bg colorErrorBg (#fff2f0 | #2c1618).
  `transition border-color, background-color 0.3s ease`; item width changes `0.3s (0.2,0,0,1)`.
* Submenu arrow: two **6×1.5 bars, radius 6**, rotated ±45° into a chevron, at right 16, colour = text;
  down when collapsed (inline), up when open, right-pointing in vertical mode; `transform 0.3s EaseInOut`.
* Group title 14/22 colorTextDescription, padding 8 16. Divider 1 px colorSplit, margin 1 0.
* **Horizontal**: height **46** (line 46), items padding 0 16, no radius, no hover bg; hover/selected text
  colorPrimary; selected (and hover) shows a **2 px colorPrimary bottom bar** inset 16 px each side
  (`::after`, `border-color 0.3s`); 1 px colorSplit bottom border on the bar.
* **Dark menu theme** (`theme="dark"`, same in both antd themes): bg **#001529**, inline sub-list
  **#000c17**, text #fff/65%, hover text **#fff** (no bg), selected bg **colorPrimary** text #fff,
  disabled #fff/25%, danger #ff4d4f (hover #ff7875, selected bg #ff4d4f text #fff), group title #fff/65%,
  popup bg #001529.
* **Collapsed** (`inlineCollapsed`): width **80**, items 71 wide (margin 4), padding `0 27.5` → icon
  **16 px** centred, labels hidden; menu width animates `0.3s`.
* Popup submenus (vertical/horizontal/collapsed): popupBg elevated, boxShadowSecondary, items radius 4
  (subMenuItemBorderRadius), min-width 160 (dropdownWidth).
Tokens: itemHeight 40, itemMarginBlock/Inline 4, itemPaddingInline 16, itemBorderRadius 8,
subMenuItemBorderRadius 4, iconSize 14, iconMarginInlineEnd 10, collapsedWidth 80, collapsedIconSize 16,
horizontalLineHeight 46, activeBarHeight 2, activeBarWidth 0, activeBarBorderWidth 1, item*/subMenuItemBg/
danger*/dark* colours as above (dark*: ItemBg #001529, SubMenuItemBg #000c17, ItemColor #fff/65%).

### 8.3 Breadcrumb
14/22; links and non-last items colorTextDescription (#000/45% | #fff/45%), last item colorText;
separator "/" colorTextDescription with **margin 0 8**; link has padding 0 4 / margin 0 −4 and radius 4:
hover **bg colorBgTextHover (#000/6%) + text colorText**, `color 0.2s`; focus ring §1.6. Icons 14.
Tokens: itemColor/linkColor/separatorColor #000/45% | #fff/45%, linkHoverColor/lastItemColor colorText,
separatorMargin 8, iconFontSize 14.

### 8.4 Pagination
* Items **32×32** (SM 24, LG 40), **gap 8** (SM 4), radius 6, 1 px transparent border, bg container,
  number 14/30 colorText; hover bg colorBgTextHover (#000/6% | #fff/12%), pressed colorBgTextActive
  (#000/15% | #fff/18%), `all 0.2s`; focus-visible outline **1 px** colorPrimaryBorder offset 1.
* Current page: **border + text colorPrimary, weight 600**, bg container; hover border+text
  colorPrimaryHover. Disabled: text colorTextDisabled, current page bg **#000/15% | #fff/18%** + border
  colorBorder.
* Prev/Next: 32×32, 12 px Left/RightOutlined colorText (disabled colorTextDisabled), same hover bg.
  Jumpers "•••" colorTextDisabled (letter-spacing 2) → hover swaps to a double-arrow in colorPrimary.
* `simple`: `[<] [input 50 wide, padding 0 6, radius 6] / 5 [>]`; size changer = Select (§4.4),
  quick jumper = Input 50 wide.
Tokens: itemSize 32 / SM 24 / LG 40, itemBg = itemActiveBg = itemLinkBg = itemInputBg = container,
itemActiveColor #1677ff | #1668dc, itemActiveColorHover #4096ff | #3c89e8, itemActiveBgDisabled #000/15% |
#fff/18%, itemActiveColorDisabled #000/25% | #fff/25%, lineWidthFocus 1 (+ Input tokens for jumper).

### 8.5 Steps (v6 look)
* Icon circle **32** (small 24), 1 px transparent border; **finish**: bg colorPrimaryBg (#e6f4ff | #15325b)
  + `CheckOutlined` colorPrimary; **process**: bg colorPrimary + white number 14/32; **wait**: bg
  colorFillTertiary (#000/4% | #fff/8%) + number colorTextSecondary (#000/65%); **error**: bg colorError +
  white ×. `transition background-color, border, color 0.3s`.
* Title **16/400/24** (small 14/22) at icon + 8; finish/process colorText, wait colorTextDescription,
  error colorError. subTitle 14 colorTextDescription margin-left 8. Content (description) 14/22 below the
  title: process colorText, others colorTextDescription, error colorError.
* Rail (connector): 1 px line at the icon's vertical centre, from title end + 16 (small + 8) to the next
  step; colour colorPrimary after finished steps, colorTextQuaternary (#000/25% | #fff/25%) otherwise,
  colorError into an error step.
* **Vertical**: icon column, title at x 48 (gap 16), 1 px rail centred under the icon from icon + 6 to
  next icon − 6; step pitch 66 (icon 32 + content).
* **Dot** (`type="dot"`): 8 px dots (current 10), colorPrimary / colorTextQuaternary; titles centred
  under the dot; rail **2 px** between dots.

---------------------------------------------------------------------------------------------------
## 9. Data display

**Typography**: Title h1–h5 = 38/30/24/20/16 px, **weight 600**, line 46/38/32/28/24, colorText,
margin-bottom 0.5 em (19/15/12/10/8), margin-top 1.2 em when following content. Text 14/22; `type`:
secondary **colorTextDescription (#000/45%)**, success/warning/danger = colorSuccess/Warning/Error,
disabled colorTextDisabled; strong 600; underline/delete decorations. `mark`: bg **#ffe58f**, text #000
(both themes). `code`: 85 % font (11.9), padding .2em .4em .1em, margin 0 .2em, bg **#969696/10%**,
border 1 **#646464/20%**, radius 3 (same in dark). `keyboard`: 90 % font, padding .15em .4em .1em, bg
#969696/6%, border 1 px + **2 px bottom** #646464/20%, radius 3. Link colorLink → hover colorLinkHover
(#69b1ff | #15417e) → active colorLinkActive, `all 0.3s`; focus ring §1.6. Copy icon 14 colorLink, margin-left 4.

**Divider**: 1 px colorSplit (#050505/6% | #fdfdfd/12%); horizontal margin 24 0; with text margin 16 0,
text **16/500** (plain: 14/400) padding 0 1em; `titlePlacement` start/end: short side = 5 % of the
free width; `variant="dashed"` dashed line; vertical: 1 × 0.9 em, margin 0 8, centred on text.

**Tag** (v6 default variant **filled, borderless**): height 22 (1 px transparent border + 20 line),
padding 0 7, radius 4, font **12/20**, no outer margin in v6. Default bg **#f5f5f5 | #272727**,
text colorText. Presets: filled bg color-1, **text color-7** (#0958d9 for blue; D dark-1 / dark-7);
outlined adds border color-3 (#91caff | #15325b); solid bg + border color-6, text #fff. Status colours
(success/processing/error/warning): bg colorXBg, text **colorX base** (#52c41a…). `variant="outlined"`
default: border colorBorder; `solid` default: bg #000 text #fff (D #fff/95%, text #000). Icon 12 + gap 7;
close × 10 px colorIcon → hover colorIconHover, margin-left 3. Disabled: bg #000/4%, text #000/25%.
Tokens: defaultBg #f5f5f5 | #272727, defaultColor colorText, solidTextColor #fff | #000.

**Badge**: count pill **20 high** (size small 14), min-width 20, padding 0 8 when >1 digit, radius 10,
12/20 #fff on **colorError**, ring `0 0 0 1 colorBorderBg` (#fff | #141414); centred on the child's
top-right corner (`translate(50%,−50%)`); overflow `99+`. Dot 6×6 colorError + same ring. Status:
6×6 dot (success/processing=colorPrimary/default=colorTextQuaternary/error/warning) + text margin-left 8;
processing dot has a ripple `::after` 1 px colorPrimaryHover ring, `antStatusProcessing` scale .8→2.4,
opacity .5→0, **1.2s ease-in-out infinite**. Enter: zoom 0.3 s EaseOutBack. **Ribbon**: height 22,
padding 0 8, radius `4 4 0 4`, bg colorPrimary (or preset colour), text #fff 14/22, top 8, overhangs
right by 8; folded corner 8×6 triangle in the ribbon colour with `filter: brightness(0.75)`.
Tokens: indicatorHeight 20 / SM 14, dotSize 6, statusSize 6, textFontSize 12, paddingInline 8.

**Avatar**: 32 (SM 24, LG 40), circle (square: radius 6, SM 4, LG 8), bg colorTextQuaternary
(#000/25% | #fff/25%), text/icon #fff; icon 18 (SM 14, LG 24); text 14, scaled down to fit with 4 px
side gap. Group: overlap **−8**, each with 1 px border colorBorderBg (#fff | #141414); `+N` avatar default
style. Tokens: containerSize 32/24/40, iconFontSize 18/14/24, groupOverlapping −8, groupSpace 4.

**Card**: border 1 colorBorderSecondary (#f0f0f0 | #303030), radius **8**, bg container. Head min-height
**56** (SM 38), padding 0 24 (SM 0 12), title **16/600** (SM 14/600), border-bottom 1 colorBorderSecondary,
`extra` right (links colorLink). Body padding **24** (SM 12). Actions bar: border-top, bg container,
items margin 12 0 split by 1 px colorBorderSecondary, icons 14 colorTextDescription → hover colorPrimary.
`variant="borderless"`: no border, shadow boxShadowTertiary. `hoverable` hover: border transparent +
**boxShadowCard**, `box-shadow, border-color 0.2s`. `type="inner"` head bg colorFillAlter. Card.Meta:
avatar + 16 gap; title 16/600 margin-bottom 8; description colorTextDescription.
Tokens: headerHeight 56 / SM 38, headerPadding 24 / SM 12, bodyPadding 24 / SM 12, headerFontSize 16 /
SM 14, actionsLiMargin `12 0`, actionsBg container, extraColor colorText.

**Statistic**: title 14/22 colorTextDescription, margin-bottom 4; value **24/400 (line 37.7)** colorText;
prefix/suffix margin 0 4; decimals same size. Tokens: titleFontSize 14, contentFontSize 24.

**Descriptions**: header margin-bottom 20, title 16/600/24; label colorTextDescription + ":" (margin 0 8
0 2), content colorText, item padding-bottom 16, column gap 16. **Bordered**: 1 px colorSplit grid,
radius 8, label cells bg colorFillAlter (#000/2% | #fff/4%) **text colorTextSecondary**, cell padding
**16 24** (middle 12 24, small 8 16), no colons.

**Empty**: default image `viewBox 0 0 184 152` drawn **100 px high** (≈121 wide), margin-bottom 8,
description 14/22 colorTextDescription; simple image `0 0 64 41` at 64×41, block margin 32 0.
Default SVG (L fill → D fill): ellipse (cx 67.8 cy 106.9 rx 67.8 ry 12.7, inside
`translate(24 31.7)`, opacity .8) **#f0f0f0 → #303030**; tray `M122 69.7 98.1 40.2a6 6 0 0 0-4.6-2.2H42.1a6
6 0 0 0-4.6 2.2l-24 29.5V85H122z` **#bfbfbf → #4f4f4f**; sheet `M33.8 0h68a4 4 0 0 1 4 4v93.3a4 4 0 0 1-4
4h-68a4 4 0 0 1-4-4V4a4 4 0 0 1 4-4` **#f5f5f5 → #272727**; lines+box `M42.7 10h50.2a2 2 0 0 1 2 2v25a2 2 0 0
1-2 2H42.7a2 2 0 0 1-2-2V12a2 2 0 0 1 2-2m.2 39.8h49.8a2.3 2.3 0 1 1 0 4.5H42.9a2.3 2.3 0 0 1 0-4.5m0 11.7h49.8a2.3
2.3 0 1 1 0 4.6H42.9a2.3 2.3 0 0 1 0-4.6m79 43.5a7 7 0 0 1-6.8 5.4H20.5a7 7 0 0 1-6.7-5.4l-.2-1.8V69.7h26.3c2.9
0 5.2 2.4 5.2 5.4s2.4 5.4 5.3 5.4h34.8c2.9 0 5.3-2.4 5.3-5.4s2.3-5.4 5.2-5.4H122v33.5q0 1-.2 1.8`
**#d9d9d9 → #3e3e3e**; bubble (untranslated) `m149.1 33.3-6.8 2.6a1 1 0 0 1-1.3-1.2l2-6.2q-4.1-4.5-4.2-10.4
c0-10 10.1-18.1 22.6-18.1S184 8.1 184 18.1s-10.1 18-22.6 18q-6.8 0-12.3-2.8` #d9d9d9 → #3e3e3e; dots in
`translate(149.7 15.4)`: circle (20.7, 3.2, r 2.8) + `M5.7 5.6H0L2.9.7zM9.3.7h5v5h-5z` **#fff → #141414**.
Simple (in `translate(0 1)`): ellipse (32, 33, 32×7) **#f5f5f5 → #272727**; stroke **#d9d9d9 → #3e3e3e**:
`M55 12.8 44.9 1.3Q44 0 42.9 0H21.1q-1.2 0-2 1.3L9 12.8V22h46z` (no fill) and `M41.6 16c0-1.7 1-3 2.2-3H55
v18.1c0 2.2-1.3 3.9-3 3.9H12c-1.7 0-3-1.7-3-3.9V13h11.2c1.2 0 2.2 1.3 2.2 3s1 2.9 2.2 2.9h14.8c1.2 0 2.2-1.4
2.2-3` fill **#fafafa → #1d1d1d**.

**Timeline** (v6, built on Steps): dot **10×10 hollow circle, 2 px border** in the item colour (blue =
colorPrimary, green colorSuccess, red colorError, gray colorTextDisabled) on container bg; content 14/22
at x 26 (dot + 16); rail **2 px colorSplit** from below the dot to the next; item padding-bottom 20
(pitch 48 for one-line items); custom icon replaces the dot (colour colorPrimary). Tokens: tailColor
colorSplit, tailWidth 2, dotBorderWidth 2, itemPaddingBottom 20.

**Collapse**: border 1 **colorBorder** (#d9d9d9 | #424242), radius 8, header bg colorFillAlter (#000/2% |
#fff/4%); header padding **12 16** (SM 8 12 8 8, LG 16 24 16 16), 14/22, expand arrow 12 px
`RightOutlined` margin-right 12, rotates 90° when open (`transform 0.3s`); items separated by 1 px
colorBorder; content bg container, border-top colorBorder, padding 16 (SM 12, LG 24); last item radius
`0 0 8 8`. `bordered={false}`: bg colorFillAlter, no outer border, content transparent (padding 4 16 16).
`ghost`: no bg/borders. Disabled header text colorTextDisabled. Focus ring §1.6 on the header.

**List** (deprecated in 6.x in favour of Listy, still rendered): item padding **12 0**, border-bottom 1
colorSplit; meta: avatar margin-right 16, title **14/500** colorText margin-bottom 4, description
colorTextDescription; actions right with 1 px × 14 colorSplit separators. `bordered`: border 1
**colorBorder**, radius 8, header/items/footer padding **12 24** (SM 8 16, LG 16 24).

**Skeleton**: blocks colorFillSecondary (#000/6% | #fff/12%), radius 4; active = `linear-gradient(90deg,
#000/6% 25%, #000/15% 37%, #000/6% 63%)` (D #fff/12%, #fff/18%) at `background-size 400% 100%` moving
`ant-skeleton-loading` **1.4s ease infinite** (position 100% → 0). Title 16 high, paragraph
lines 16 high, margin-top 28 / gap 16, last line 61 %; title width 50 % with avatar; avatar 40 circle; Button 64×32, Input 160×32
(SM 120×24), Image 96×96 radius 4.

**Result**: padding 48 32; icon **72 px** filled in the status colour (success colorSuccess, error
colorError, warning colorWarning, info colorInfo), margin-bottom 24; title **24/400/32** colorText margin 8 0;
subtitle 14/22 colorTextDescription; extra (buttons, gap 8) margin-top 24. 403/404/500 use large SVG
illustrations instead of the icon.

---------------------------------------------------------------------------------------------------
## 10. Feedback, data & layout

**Alert**: border 1 colorXBorder, bg colorXBg, radius **8**, padding **8 12**, text 14/22 colorText (not
tinted). success `#b7eb8f/#f6ffed` (D `#274916/#162312`), info `#91caff/#e6f4ff` (D `#15325b/#111a2c`),
warning `#ffe58f/#fffbe6` (D `#594214/#2b2111`), error `#ffccc7/#fff2f0` (D `#5b2526/#2c1618`). showIcon:
14 px filled icon in colorX + gap 8. With description: padding **20 24**, icon **24 px** + gap 12, title
**16/400** margin-bottom 8, description 14/22. Close × 12 px colorIcon → hover colorIconHover, margin-left 8.
`banner`: radius 0, no border, warning type + icon by default. Tokens: defaultPadding `8 12`,
withDescriptionPadding `20 24`, withDescriptionIconSize 24, containerBorderRadius 8.

**Tree**: node row **24** high + margin-bottom 4; indent **24 per level**; switcher 24×24 (caret-down
10 px colorText, rotated −90° when collapsed, `transform 0.3s`; leaves keep the 24 px slot) + margin-right
4; checkbox (§5.1 style, 16 px) margin `4 4 0 0`; title wrapper padding 0 8 (measured), radius **6**, 14/24.
Hover bg colorFillTertiary (#000/4% | #fff/8%); **selected bg controlItemBgActive (#e6f4ff | #15325b),
text stays colorText**; disabled text colorTextDisabled. `showLine`: 1 px colorBorder guides, switcher
becomes ⊞/⊟ boxes. DirectoryTree selected: bg colorPrimary, text #fff. Tokens: titleHeight 24,
switcherSize 24, indentSize 24, nodeHoverBg #000/4% | #fff/8%, nodeSelectedBg #e6f4ff | #15325b.

**Table**: header cells bg **#fafafa | #1d1d1d**, text 14/**600** colorText, 1 px × 1.6 em
headerSplitColor (#f0f0f0 | #303030) separators between header cells, top corners radius 8. Cell padding
**16 16** (middle **12 8**, small **8 8**), 14/22; row height 55 / 47 / 39. Row separators 1 px
**#f0f0f0 | #303030** (borderColor, not colorBorder). Row hover bg **#fafafa | #1d1d1d** (rowHoverBg, applied
via a JS class on all cells of the row); selected row **#e6f4ff | #15325b**, selected+hover #bae0ff |
#15417e. Sorted column: header bg #f0f0f0 | #303030, body cells #fafafa | #1d1d1d; sortable header hover
bg #f0f0f0. Sorter = stacked up/down carets (12 px) colorTextQuaternary-ish (#000/29.3%), active colorPrimary,
hover #000/57%; filter funnel same colours. Selection column 32 wide (checkbox §5.1). `bordered`:
outer + vertical 1 px #f0f0f0 lines; title/footer padding 16 (small 8), footer bg #fafafa | #1d1d1d.
**No striped rows** (use rowClassName + colorFillAlter). Tokens (values above): header*/bodySortBg/row*/borderColor/footerBg, rowExpandedBg #000/2% | #fff/4%,
cellPaddingBlock 16/12/8, cellPaddingInline 16/8/8, headerBorderRadius 8, selectionColumnWidth 32.

**Layout**: Header **64** high, padding **0 50**, bg **#001529** in both themes, text colorText (set white
yourself); Content/body bg colorBgLayout (#f5f5f5 | #000); Footer padding 24 50, bg colorBgLayout. Sider
200 wide (collapsed 80), bg **#001529**; `theme="light"` sider bg colorBgContainer. Collapse trigger: 48
high bar at the sider bottom, bg **#002140**, `LeftOutlined` #fff (light: container bg + colorText),
**position: fixed** in antd (stays at viewport bottom); zero-width trigger 40×40 tab.

**FloatButton** (v6 = a large circle Button): **40×40**, circle (square: radius 8), bg container, border
1 colorBorder, **shadow boxShadowSecondary** (not the button lip), icon **18 px** colorText; hover/pressed
= default Button (border + icon colorPrimaryHover / Active); `type="primary"` = primary Button colours.
Square with `content`: icon 14 over 12/18.9 text. Group (square): buttons joined (−1 px overlap), radius 8
on the outer ends only; badge = Badge count on the top-right. Position: fixed to the viewport bottom-right.

**Form.Item**: margin-bottom **24**; horizontal label right-aligned, height 32, 14/22 colorText, colon ":"
margin `0 8 0 2`; required mark "*" colorError (#ff4d4f | #dc4446) before the label, margin-right 4;
tooltip icon 14 colorTextDescription. help/explain below the control: error colorError, warning
colorWarning, 14/22, occupying the margin (item keeps 24 px total); `extra` colorTextDescription.
Status propagates to the control (§4 status colours); `hasFeedback` adds the status icon (success
`CheckCircleFilled` colorSuccess, 14 px) in the suffix. Vertical: label above, padding-bottom 8, 22 high.
Tokens: labelHeight 32, labelColonMarginInlineStart 2 / End 8, itemMarginBottom 24, verticalLabelPadding `0 0 8`.

**Space.Compact**: children joined with **margin-right −1** (borders overlap); only the outer corners keep
the radius (first `6 0 0 6`, last `0 6 6 0`, middle 0); hovered/focused child gets a higher z-index so its
border wins (rest 2, hover 3–4, focus 3–5). `Space.Addon`: Input-addon cell (§4.1). Space gap 8 (small) /
16 / 24.

**Splitter**: bar 2 px colorFillTertiary (#000/4%) between panels, centred drag handle **2×20** colorFill
(#000/15%), 6 px hover/drag hit area; collapsible panels show small arrow buttons on hover.
Tokens: splitBarSize 2, splitTriggerSize 6, splitBarDraggableSize 20.

**Scrollbars**: antd does **not** style page/element scrollbars (only `color-scheme` follows the browser).
Virtual lists (Select popup, Tree with height, virtual Table) draw an 8 px overlay scrollbar: thumb
`rgba(0,0,0,.5)` radius 99 (rc-virtual-list inline style), track hover colorFillQuaternary; sticky Table
scrollbar thumb #000/25% radius 100. QML: thin overlay thumb #000/45% (D #fff/45%), 6–8 px, radius 99.

## 11. Date & time pickers (DatePicker, RangePicker, TimePicker, Calendar)

Measured from `DatePicker`, `DatePicker.RangePicker`, `TimePicker` and `Calendar` (antd 6.7.2, en_US,
week starts Sunday) with the open panels rendered inline (`_InternalPanelDoNotUseOrYouWillBeFired`).
Values: light | dark.

### 11.1 Picker input (`div.ant-picker`)
* Same box as Input (§4.1): **32** high (SM 24, LG 40), padding **4 11** (SM 0 7, LG 7 11), radius 6 (SM 4,
  LG 8), 1 px colorBorder, variants/status as Input (`transition border, box-shadow, background 0.2s`).
* Input text 14/22 (LG 16/24) colorText, placeholder colorTextPlaceholder ("Select date / week / month /
  quarter / year / time"; range "Start date" → "End date"). Hovering a cell shows that date in the input
  in **colorTextPlaceholder** (`ant-picker-input-placeholder`).
* Width = `<input size>`: max(10, format length) + 2 (time: max(8, …) + 2) → input **116** (date, week,
  month, quarter, year, 12-hour time), **100** (HH:mm:ss, HH:mm), **189** (date + time); whole picker
  **158** / SM 150 / LG 175, TimePicker 142, showTime 231. QML: inputWidth = fontSize × (0.5795 × (size − 1)
  + 1.914) reproduces Chrome's widths.
* Suffix **14 px** (fontSize at every size) CalendarOutlined / ClockCircleOutlined, **colorTextQuaternary**,
  margin-start 4 (paddingXS / 2). Clear (`allowClear`, default on): CloseCircleFilled 14 px in the same spot,
  opacity 0 → **1 on hover or focus-within** while the suffix fades out (`opacity, color 0.2s`); hover
  colorIcon.
* **Range**: start input, separator, end input, suffix. Separator **SwapRightOutlined 16 px** (fontSizeLG)
  colorTextQuaternary (colorIcon when focused), padding 0 8 → **32** wide; picker **306** wide (SM 298).
  **Active bar**: lineWidthBold (2) colorPrimary (error colorError, warning colorWarning) under the active
  input, bottom −lineWidth, left = input x, width = input width, opacity 0 → 1 when focused,
  `all 0.3s ease-out`.

### 11.2 Popup (`.ant-picker-dropdown > .ant-picker-panel-container`)
* 4 px below the input (above when it does not fit), bg colorBgElevated (#fff | #1f1f1f), **radius 8**
  (borderRadiusLG), **boxShadowSecondary**, overflow hidden. Motion: antd slide-up (scaleY 0.8 → 1 +
  opacity, 0.2 s motionEaseOutQuint; out motionEaseInQuint).
* Range popups: padding-top sizePopupArrow × 2/3 (**10.67**) for the rounded arrow (genRoundedArrow,
  colorBgElevated, boxShadowPopoverArrow), placed paddingInline × 1.5 (**16.5**) into the active input;
  `left 0.3s ease-out` when the active input changes.
* Presets (`.ant-picker-presets`): column **120** (presetsWidth; ≤ presetsMaxWidth 200) with a 1 px colorSplit
  border at the end; list padding 8; items **24** high (padding 1 8), radius 4, gap 8 (marginXS), 14/22
  colorText, hover controlItemBgHover, `all 0.3s`.

### 11.3 Panels (`.ant-picker-panel`)
* Width **288** = 7 × cellWidth (controlHeightSM × 1.5 = **36**) + 2 × 18 (padding + paddingXXS / 2).
* **Header**: **40** (textHeight = controlHeightLG) + 1 px colorSplit (#050505/6% | #fdfdfd/12%), padding
  0 8. Buttons **22.4** (1.6em) × 40, colorIcon (#000/45% | #fff/45%) → hover colorIconHover (colorText),
  `color 0.2s`, disabled opacity 0.25. Arrows are CSS chevrons: **7×7** with 1.5 px top/start borders
  (1 px at DPR 1), rotated −45° / 135°; super buttons add a second one offset 4,4. View: 14/600
  colorTextHeading, line 40, buttons gap 8, **hover colorPrimary**. Labels: date/week "Dec" + "2026",
  month/quarter "2026", year "2020-2029" (clickable → decade), decade "2000-2099".
* **Date body**: padding **8 18**; weekday row 36 high (14/22 colorText, "Su Mo …"); **6 rows** of 36
  (cell padding 6 0). Week panel: body padding 8 12, 8 columns (33 px) with the week number first.
* **Cell** (`td` 36 × 36): inner **24 × 24**, radius **4** (borderRadiusSM), 14/24; in view colorText, other
  months **colorTextDisabled**; hover inner bg **cellHoverBg = controlItemBgHover** (#000/4% | #fff/8%),
  `background 0.2s`; **selected**: bg colorPrimary (#1677ff | #1668dc), text colorTextLightSolid;
  **today**: 1 px colorPrimary outline (radius 4) on the inner box; disabled: text colorTextDisabled and a
  24 px band (`::before`) colorBgContainerDisabled (#000/4% | #fff/8%), today outline colorTextDisabled,
  selected-disabled inner colorFillSecondary.
* **Range**: band **24 px** high across the cell, **cellActiveWithRangeBg = controlItemBgActive**
  (#e6f4ff | #15325b); start/end cells: band from / to the middle, inner colorPrimary with only the outer
  corners rounded. While the end is picked the band follows the hovered cell (hoverRangeValue).
* **Week rows**: hover band controlItemBgHover across the row (radius 4 at both ends); selected row band
  colorPrimary, text (week number included) colorTextLightSolid; in a week range the rows between are
  controlItemBgActive. Week numbers colorTextDisabled. (antd also sets the week cell to colorTextLightSolid
  at 50 %, which the CSS-variable build turns into #000/50%; the inner text overrides it either way.)
* **Month / quarter / year / decade**: body padding **0 8**; 3 × 4 cells in **264** (withoutTimeCellHeight =
  controlHeightLG × 1.65 = 66 per row; quarter: one row in **56** = controlHeightLG × 1.4); inner **60 × 24**
  (pickerYearMonthCellWidth) with padding 0 8 — decade: auto width, padding 0 4, no band. Year panel shows
  decade − 1 … decade + 10 (ends colorTextDisabled), decade panel century − 10 … century + 100. Picking a
  cell climbs down: decade → year → month → date (week, quarter), like rc-picker.
* **Footer**: 1 px colorSplit on top. Date picker: centred **"Today"** link, line-height **38**
  (textHeight − 2 × lineWidth), colorLink → hover colorLinkHover → active colorLinkActive. With OK
  (showTime, TimePicker): "Now" link at padding 12 + small primary **OK** (24 high, radius 4, padding 0 7)
  at the end with margin 9 above and below → footer 43. Shown only in the date mode.

### 11.4 Time panel (`.ant-picker-time-panel`)
* Columns **56** wide (timeColumnWidth = controlHeightLG × 1.4), margin 4 0, 1 px colorSplit between them;
  TimePicker: panel padding-top 4 + **224** (timeColumnHeight = 8 × 28) → columns 216 visible; in a
  date-time panel the time panel has its own header (the time, 14/600) and matches the date body (268 →
  columns 260), with a 1 px colorSplit border at its start (**169** wide).
* Cells **28** high (timeCellHeight), margin 0 4 (→ 48 wide), radius 4, 14/28 colorText; selected bg
  **controlItemBgActive**; hover controlItemBgHover; disabled colorTextDisabled; keyboard column tinted
  controlItemBgActive at 20 %. A spacer of (height − 28) after the last cell lets every value scroll to the
  top; the selected one does.
* 12-hour: hours 12, 01 … 11 plus an AM / PM column; steps list every hourStep / minuteStep / secondStep.

### 11.5 Calendar (`.ant-picker-calendar`)
* **Fullscreen**: header **56** (padding 12 0), right-aligned Select year (min 80) + Select month (min 70,
  margin 8) + Radio.Group buttons "Month | Year" (margin 8), middle size. Body padding 8 0; weekday row
  22 (line 18 + padding-bottom 4), right-aligned with padding-end 12. Cells: `calendar-date` margin **0 4**,
  padding **4 8 0**, **2 px** top line colorSplit (today **colorPrimary**), height **116** = 24 (date value,
  right-aligned, two digits) + **86** content (3 × (fontHeightSM 20 + marginXS 8) + 2) + 4 + 2; hover bg
  controlItemBgHover, selected bg **controlItemBgActive** with the value in colorPrimary, other months
  colorTextDisabled; `background 0.3s`. Year mode: 3 × 4 months, same cells.
* **Card** (`fullscreen={false}`): header padding 12 8 with small controls (24 high) → 48; panel with a 1 px
  colorSplit top border, body padding 8 0, content **256** (weekday row 18, 6 rows of 39.67), picker cells
  (§11.3) with two-digit days; bottom corners borderRadiusLG.

### 11.6 Facet.Ant mapping
`DatePicker`, `RangePicker`, `TimePicker` and `CalendarView` (antd Calendar; QtQuick.Controls already has a
`Calendar` type) reproduce §11.1–11.5; `MonthGrid`, `DayOfWeekRow` and `WeekNumberColumn` draw Qt's calendar
controls with the §11.3 cells (WeekNumberColumn keeps Qt's ISO week numbers). Formats are Qt date formats
plus `gggg` (week-based year), `w` / `ww` / `wo` (week) and `q` (quarter): antd's defaults become
`yyyy-MM-dd`, `gggg-wo`, `yyyy-MM`, `yyyy-'Q'q`, `yyyy`, `yyyy-MM-dd HH:mm:ss`, `HH:mm:ss` and
`hh:mm:ss AP`. Weeks follow the locale: Sunday starts count US weeks (week 1 holds Jan 1, as dayjs en),
Monday starts ISO 8601 weeks. Deviations: the panel ignores Ant.size (antd's does too); RangePicker has no
showTime; the week number column of MonthGrid shows Qt's ISO numbers.

## 12. Select modes, AutoComplete, Cascader; Switch and Slider extras

Measured the same way (a separate reference page rendered with the harness's build script) plus
`select/style/select-input*.js`, `select/style/dropdown.js`, `cascader/style/columns.js`, `switch/style`
and `slider/style`. Renders: `screenshots/2026-12-10_missing-components/ant-select/`.

### 12.1 Select, multiple / tags (`.ant-select-multiple`)
* Box as §4.4 but padding `1 11 1 3` (SM `1 7 1 3`): `multi-padding-base = (height − itemHeight) / 2`
  = 4, padding-block = base − 2 (INTERNAL_FIXED_ITEM_MARGIN) − lineWidth = 1, padding-start = base −
  lineWidth = 3. Content starts at x 4, y 2 and ends 6 px (showArrowPaddingInlineEnd − 12) before the
  12 px arrow; `cursor: text` (showSearch is on by default).
* Tags (`.ant-select-selection-item`): **multipleItemHeight 24** (= controlHeightSM; SM 16 =
  controlHeightXS, LG 32 = controlHeight), 1 px transparent border, margin `2 4 2 0`, padding `0 4 0 8`,
  radius 4 (SM 2 = borderRadiusXS, LG 6 = borderRadius), bg colorFillSecondary (#000/6% | #fff/12%),
  text 14 (LG 16) with line-height = itemHeight − 2. Label then margin 4, then the remove icon:
  `CloseOutlined` **10 px**, colorIcon (#000/45% | #fff/45%) → hover colorIconHover. Width of "Jack":
  1 + 8 + 28.8 + 4 + 10 + 4 + 1 = 56.8. Disabled: no remove icon, text colorTextDisabled, tag bg
  unchanged, box bg colorBgContainerDisabled. **Filled variant: tags colorBgContainer with a 1 px
  colorSplit border** (#050505/6% | #fdfdfd/12%), transparent again when disabled.
* Tags wrap; rows are itemHeight + 4 apart (28: three rows → 88 high box). The search input follows the
  last tag: min width 4, line-height itemHeight + 4. Placeholder: x = content + 8
  (inputPaddingHorizontalBase − padding-block − 2 × lineWidth), vertically centered, colorTextPlaceholder.
* `maxTagCount`: the rest becomes one non-closable tag "**+ N ...**" (`maxTagPlaceholder`);
  `"responsive"` keeps one line. `maxCount`: options beyond it become disabled (deselecting works).
* Suffix: `DownOutlined` 12 px colorTextQuaternary; **`SearchOutlined` while open with showSearch**;
  `LoadingOutlined` spinning when `loading`. allowClear: `CloseCircleFilled` 12 px fades in (opacity
  0.2 s) **on hover and focus-within** while the arrow fades out; colorTextQuaternary → hover colorIcon.
* Single + open: the value at **opacity 0.25**; once a search text is typed it is hidden and the input
  shows the text.
* Keyboard (rc-select): Up/Down move the active option (wrapping, skipping disabled and groups), Enter
  toggles it, Backspace with an empty search removes the last tag, Escape closes. A new search text makes
  the first option active (defaultActiveFirstOption).
* Filtering (rc-select useFilterOptions): case-insensitive `includes` on the option **value** (group
  title for groups; a matching group keeps all its options), or on `optionFilterProp`; `filterOption`
  function(input, option) or false. Tags mode offers the search text as the first option unless an
  option has that value, and lists values that are not options after the options (sorted).

### 12.2 Select dropdown rows (`.ant-select-item`)
* Option 32 high (optionHeight = controlHeight), padding `5 12`, radius 4 (borderRadiusSM), 14/22.
  Active (hover/keyboard) optionActiveBg = colorFillTertiary (#000/4% | #fff/8%); selected
  optionSelectedBg = controlItemBgActive (#e6f4ff | #15325b) + **fontWeight 600**; selected + active
  controlItemBgActiveHover (#bae0ff | #15417e); disabled colorTextDisabled (selected+disabled bg
  colorBgContainerDisabled). Runs of selected options **join** (no radius between them).
* Multiple: a selected option shows `CheckOutlined` **14 px colorPrimary** at the right (content width
  shrinks by 14).
* Group title: same 32 px row, **12 px (fontSizeSM) colorTextDescription**, line 18.86, block layout
  (top-aligned at padding 5, not centered). Grouped options: padding-left 24 (controlPaddingHorizontal × 2).
* Empty (`notFoundContent`): `.ant-select-item-empty` padding `5 12`, a small Empty (margin 8, simple
  image **35 px** = controlHeightLG × 0.875, margin-bottom 8, "No data" 14/22 colorTextDescription) →
  91 px; dropdown 99 px. `notFoundContent={null}` hides the dropdown.
* Dropdown 4 px below the box, padding 4, radius 8, colorBgElevated, boxShadowSecondary; listHeight 256.

### 12.3 AutoComplete (`.ant-select-auto-complete`, combobox mode)
Box = single Select without suffix (padding `4 11`, text at x 12) = the Input box; `cursor: text`.
Dropdown rows as §12.2 (no check marks); **the first option is active** while open; no dropdown when
nothing matches (no default notFoundContent). Default filter as §12.1 (value).

### 12.4 Cascader (`.ant-cascader`)
* Box = single Select, default width **184** (controlWidth), `cursor: pointer`; value = labels joined
  " / "; **allowClear defaults to true**.
* Dropdown: padding 0, columns side by side. Column (`.ant-cascader-menu`): **min-width 111**
  (controlItemWidth), **height 180** (dropdownHeight), padding 4 (menuPadding), scrolls, `border-inline-end
  1 px colorSplit` except the last.
* Item: padding `5 12` (optionPadding), 14/22, radius 4, max-width 400, `transition all 0.2s`; hover
  controlItemBgHover; on the active path (`-active`) **controlItemBgActive + fontWeight 600**; disabled
  colorTextDisabled. Expand icon `RightOutlined` **12 px (fontSizeIcon) colorIcon**, margin-start 4.
* Search: one column of matching paths ("Zhejiang / Hangzhou / West Lake"), keyword in colorHighlight;
  showSearch.limit 50.

### 12.5 Switch inner content (`.ant-switch-inner`)
* checkedChildren / unCheckedChildren: **12 px (fontSizeSM) colorTextLightSolid**, line-height =
  track height (22 | SM 16); icons 12 px.
* Inner padding: innerMinMargin = handleSize / 2 (**9**, SM 6) on the far side, innerMaxMargin =
  handleSize + 3 × trackPadding (**24**, SM 18) on the handle side; they swap when toggled. Track width
  = max(44 | SM 28, wider content + 33 | SM 24): "ON"/"OFF" → **57**, "1"/"0" → 44, icons → 45,
  "Notifications"/"Off" → 98.4; small "ON"/"OFF" → 48.
* Positions: the visible content sits at innerMinMargin (checked) / innerMaxMargin (unchecked); the other
  waits outside: checked content at −(content + 2), unchecked at width + 2. Margins animate 0.2 s
  ease-in-out with the handle.

### 12.6 Slider marks and dots (`.ant-slider-with-marks`)
* With marks the root's margin-bottom is **30** (marginPartWithMark = controlHeightLG − handleSize).
* Dots (`.ant-slider-dot`): **8 × 8**, 2 px border (handleLineWidth), radius 50 %, fill colorBgElevated,
  centered on the value on the rail; border dotBorderColor = colorBorderSecondary (#f0f0f0 | #303030),
  **colorFillContentHover (#000/15%) while the slider is hovered**, dotActiveBorderColor =
  colorPrimaryBorder (#91caff | #15325b) inside the selected range; disabled colorBgContainerDisabled.
  Marks always get a dot; `dots` adds one per step.
* Labels (`.ant-slider-mark-text`): 14/22, centered under the dot at y 12 (strip bottom); vertical:
  centered on the value, **x = strip + 5** (railSize × 3 + marginFull). Inside the range colorText, else
  colorTextDescription; a mark can carry its own style (antd demo: `#f50`, bold).
* `included={false}`: no track and **no active marks or dots**. Range: active = between the handles.
* `step={null}`: values snap to marks only.

Facet mapping: `Select { mode: "multiple" | "tags" }` (ComboBox stays the Qt-model single select),
`AutoComplete` (an Input), `Cascader`; `Switch { checkedText; uncheckedText; checkedIcon; uncheckedIcon }`;
`Slider` / `RangeSlider { marks; dots; included }` — antd's `step={null}` is stepSize 0 with a snapMode
other than NoSnap.

## 13. Table sorting and pagination, Pagination extras, editable Tabs, checkable Tree

Measured from a reference page of Table sorters / filters / pagination, Pagination options,
editable-card Tabs and checkable / showLine Trees (antd 6.7.2, light | dark, forced states).

**Table sorter** (table/style/sorter.js): the title and the sorter share a flex row (title flex 1, sorter
at the end of the cell, margin-left marginXXS 4). Sorter = `CaretUpOutlined` over `CaretDownOutlined`,
fontSizeIcon 12 each, the second pulled up by 0.3em (pitch 8.4, a 12 × 20.4 column centred on the title
line); only the carets in sortDirections are drawn. Inactive **headerIconColor** = colorIcon ×
opacityLoading (#000/29.25% | #fff/29.25%), active colorPrimary, header hovered → **headerIconHoverColor**
= colorIconHover × opacityLoading (#000/57.2% | #fff/55.25%), `color 0.3s`. Sortable th: `all 0.3s`;
hover bg **headerSortHoverBg** = colorFillContent over the container (#f0f0f0 | #303030); sorted th
**headerSortActiveBg** = colorFillSecondary over the container (#f0f0f0 | #303030); both drop the th's
split line; focus-visible turns the title colorPrimary (no ring). Sorted body cells **bodySortBg** =
colorFillAlter over the container (#fafafa | #1d1d1d); selected rows keep rowSelectedBg. showSorterTooltip
(default, whole header): "Click to sort ascending" / "Click to sort descending" / "Click to cancel
sorting". A click moves to the next of sortDirections ([ascend, descend]) and then cancels; another
column starts at its first direction; sorting keeps the current page.

**Table filter** (table/style/filter.js): trigger = `FilterFilled` at fontSizeSM 12, padding 0 4 (20 wide),
margin-block −4 (30 high over the 22 px title line), margin-inline 4 / −cell padding ÷ 2 (−8 large, −4
middle and small), radius borderRadius 6, `all 0.3s`; headerIconColor → hover colorTextDescription on
**headerFilterHoverBg** = colorFillContent (#000/6% | #fff/12%); colorPrimary while a filter applies.
Dropdown (bottomRight, marginXXS below the trigger): **filterDropdownBg** = colorBgContainer (#fff |
#141414), radius borderRadius 6, boxShadowSecondary, min-width 120. Menu padding 4, max-height 264; items
32 high, padding 5 12, radius 4, checkbox (radio with `filterMultiple: false`) 16 + label padding-left 8;
hover controlItemBgHover; selected item bg controlItemBgActive (#e6f4ff | #15325b) — checkbox labels stay
colorText, radio labels turn colorPrimary. Buttons: border-top 1 colorBorderSecondary (#f0f0f0 | #303030),
padding 7 8, space-between: **Reset** small link Button (colorTextDisabled while nothing is selected),
**OK** small primary Button. Reset clears the selection only; OK applies and closes; closing applies too
(filterOnClose). Rows stay when onFilter(value, record) holds for one selected value (without onFilter
nothing is filtered locally); applying a filter goes back to page 1.

**Table pagination**: on by default, pageSize 10; `.ant-table-pagination` margin **16 0**, justify end
(bottomRight); small Pagination for size small / middle tables; hidden while there is no data. The
selection-column header checkbox selects the current page.

**Pagination options** (pagination/style): total text first — height itemSize, line-height itemSize − 2,
margin-right item spacing (8 | small 4 | large 12), colorText. Options after the next button: margin-left
margin 16 (small marginXXS ÷ 2 = 2). Size changer = Select at the pager's size (32 / 24 / 40 high, radius
6 / 4 / 8, padding 4 11 / 0 7 / 7 11), width fits the value ("10 / page" ≈ 100), arrow 12
colorTextQuaternary; **shown by default when total > 50** (totalBoundaryShowSizeChanger); options
pageSizeOptions ([10, 20, 50, 100]) plus the current size, label "N / page". A new size keeps the page if
it still exists (otherwise the last page), then onShowSizeChange(current, size) and onChange(page, size).
Quick jumper (only when total > pageSize): margin-left marginXS 8, "Go to" [input] "Page" with
line-height itemSize; input = outlined Input at the pager's size, width controlHeightLG × 1.25 = 50 (small
× 1.1 = 44), height itemSize, margin 0 item-spacing; digits only; Enter or blur goes to the page (clamped)
and clears it. Disabled: pager and options disabled, "Go to" / "Page" / total keep colorText. `align`
start | center | end = justify-content; hideOnSinglePage hides the pager when total ≤ pageSize.

**Editable card tabs** (`type="editable-card"`): card tabs (§8.1) with a remove button after the label:
`CloseOutlined` fontSizeSM 12, colorIcon (#000/45% | #fff/45%) → hover / pressed colorIconHover (#000/88% |
#fff/85%), padding 1 6 (24 wide), margin 0 −4 0 8, `all 0.3s`, focus-visible 3 px colorPrimaryBorder
offset 1. Tab width = 1 + 16 + label + 8 + 24 − 4 + 16 + 1 (small: padding 8). Add button: a square as
tall as the tabs (40 / 32 / 48), margin-left cardGutter 2, border 1 colorBorderSecondary, radius **8 8 0 0
in every size**, no fill; `PlusOutlined` 14 colorText → hover itemHoverColor (#4096ff | #3c89e8) →
pressed itemActiveColor (#0958d9 | #1554ad); focus ring 3 px inside (offset −3).

**Tree checkable / showLine** (tree/style): the checkbox (§5.1 box, 16) follows the switcher (margin
4 4 0 0), so titles start at switcher + 4 + 16 + 4. Conduction (rc-tree conductCheck): checking a node
checks its non-disabled descendants; an ancestor is checked when all its non-disabled children are,
half-checked (the indeterminate square) when some are or are half-checked, unchecked otherwise; disabled
nodes keep their state and do not count; checkStrictly turns conduction off. `showLine`: 1 px colorBorder
(#d9d9d9 | #424242) guides — in every 24 px indent unit a vertical line at x 11 (insetInlineEnd 12) over
the row and its 4 px gap, omitted when the ancestor of that level is the last child; leaves get a vertical
line at x 11 (only the upper half for the last child) and a 9.6 px (12 × 0.8) horizontal one at y 11;
parents show `PlusSquareOutlined` / `MinusSquareOutlined` (fontSize 14, colorText) instead of the caret;
switcher hover bg colorBgTextHover (#000/6% | #fff/12%).

**SelectionRectangle** (Qt only, no antd counterpart): handles = the Slider handle (§5.4) on a 28 px
target.

Facet deviations: `sorter: true` sorts locally by value (antd treats `true` as remote sorting); index
arguments and selectedRows are indexes into `rows`; tree conduction reads Qt::ItemIsEnabled for other
nodes (no `disableCheckbox`); no filter search, tree filters, custom filter dropdowns, expandable rows,
fixed columns or vertical tabs.

## 14. ColorPicker and the remaining Qt Quick Controls

Measured with antd 6.7.2 rendered client-side (the panels open only after mount, so SSR shows the
trigger alone): `ColorPicker` triggers, `ColorPicker._InternalPanelDoNotUseOrYouWillBeFired` panels,
`TimePicker` panel columns, `Card`, `InputNumber`. Light | dark.

### 14.1 ColorPicker trigger (`div.ant-color-picker-trigger`)
* `min-width = min-height = controlHeight` (**32**; SM **24**, LG **40**), radius 6 (SM 4, LG 8),
  **1 px colorBorder**, bg **colorBgElevated** (#fff | #1f1f1f), padding `paddingXXS − lineWidth`
  (**3**), so the swatch sits at (4, 4). `align-items: flex-start`, `transition all motionDurationMid`.
* Swatch (`.ant-color-picker-color-block`): **controlHeightSM 24** (SM controlHeightXS **16**,
  LG controlHeight **32**), radius borderRadiusSM 4 (SM borderRadiusXS 2, LG borderRadius 6),
  `box-shadow: inset 0 0 1px colorTextQuaternary`, over a checkerboard
  (`conic-gradient(colorFillSecondary 25%, transparent 25% 50%, colorFillSecondary 50% 75%,
  transparent 75%)`, `background-size 50% 50%`: squares a quarter of the swatch). Inner block: the
  color plus `inset 0 0 0 1px colorFillSecondary`.
* Hover: border **colorPrimaryHover**. Open (`-trigger-active`): border **colorPrimary** +
  `0 0 0 2px controlOutline` (#0591ff/10%). Status error / warning: border colorError /
  colorWarning, hover colorErrorHover / colorWarningHover, open + colorErrorOutline /
  colorWarningOutline. Disabled: bg **colorBgContainerDisabled** (#000/4% | #fff/8%), text
  colorTextDisabled.
* `showText`: 14 px colorText (LG 16; SM line-height 16), margin-left **marginXS 8**, margin-right
  **5** (marginXS − (paddingXXS − lineWidth)); "#1677FF" → 101 px wide trigger. Texts: hex
  `#1677FF`, translucent `#1677FF,50%` (`hex.slice(0,7) + "," + round(a·100) + "%"`); rgb
  `rgb(22,119,255)` / `rgba(22,119,255,0.5)`; hsb `hsb(215, 91%, 100%)` /
  `hsba(215, 91%, 100%, 0.50)`; cleared `Transparent`.
* Cleared (`.ant-color-picker-clear`): same size and radius as the swatch, 1 px **colorSplit**
  border (hover colorBorder), overflow hidden, `::after` a **2 px red6** line (#f5222d | #d32029)
  40 px long, `right −1, top −1`, rotated −45° about `calc(100% − 1px) 1px`: the diagonal from
  the top-right corner.

### 14.2 ColorPicker panel (Popover, `.ant-color-picker-inner-content`)
* Popover surface: padding **12**, radius borderRadiusLG 8, colorBgElevated, the popover drop
  shadows and arrow; `placement bottomLeft` (arrow 12 px in), `trigger click`.
* Content column **234** wide (colorPickerWidth): optional operation bar (allowClear): 24 px clear
  swatch at the trailing end, margin-bottom **marginXS 8**.
* Palette: **234 × controlHeightLG·4 (160)**, radius borderRadiusSM 4, overflow hidden; bg the
  pure hue, `linear-gradient(0deg, #000, transparent), linear-gradient(90deg, #fff, transparent)`,
  `inset 0 0 1px colorTextQuaternary`. Handle **16 px**, `border 2px (lineWidthBold) solid
  colorBgElevated`, bg the color (with alpha), `box-shadow inset 0 0 1px colorTextQuaternary,
  0 0 0 1px colorFillSecondary`; centred on (s·w, (1 − b)·h) and clipped at the edges.
  margin-bottom **marginSM 12**.
* Sliders + preview row (gap marginSM 12, margin-bottom 12): sliders column **194** wide,
  `justify-content space-between` (centre when disabledAlpha); preview swatch **28** (2·8 + 12),
  radius 4, checkerboard 7 px squares.
* Slider (antd Slider restyled): rail **8** high, radius 4, `inset 0 0 1px colorTextQuaternary`;
  hue `linear-gradient(90deg, #f00 0%, #ff0 17%, #0f0 33%, #0ff 50%, #00f 67%, #f0f 83%, #f00 100%)`,
  alpha `linear-gradient(90deg, transparent, <color opaque>)` over a 4 px checkerboard. Handle: an
  8 px dot of the handle color (hue: the pure hue; alpha: the color) inside a **12 px** ring
  (`::after`: border 2 colorBgElevated, `inset 0 0 1px colorTextQuaternary, 0 0 0 1px
  colorFillSecondary`), 16 px hover target; focus: outer line **colorPrimaryActive**. Hue steps 1°,
  alpha 1 %.
* Inputs row (height controlHeightSM 24): format select (borderless, padding 0, **12 px**
  text, line 24, DownOutlined 12 px colorTextQuaternary 4 px after the text, margin-right 8;
  dropdown 68 px, bottomRight, options HEX / HSB / RGB at 12/20), then the field(s) (flex 1), then
  the alpha input (**44**, margin-left 4, `NN%`).
  * Hex: small Input, padding 0 8, prefix `#` 14 px colorTextPlaceholder + 4, text 12 px
    uppercase; keeps six digits (eight pasted digits carry alpha); a valid value applies at once
    with alpha 100 %.
  * RGB / HSB: three small InputNumbers, gap 4, 12/20, input padding-left 4, handlers **16** wide;
    R/G/B 0–255, H 0–360, S/B 0–100 `%`.
* Presets: divider (1 px colorSplit, margin 12 0 8), then a ghost Collapse, groups gap 4. Header
  height fontHeightSM 20: RightOutlined 12 px colorTextQuaternary (rotated 90° when open), label
  12/20 colorText at x 28. Body padding 8 0; swatches **24**, gap 6 (8 per row), radius 4; hover
  `::before` 28 px ring, radius borderRadius 6, 1 px **colorFill**; checked: the checkbox tick
  (24/13·5 × 24/13·8, 2 px, white, `rgba(0,0,0,.45)` on bright colors (isBright)), scaled in
  with motionEaseOutBack. Empty group: "Empty" 12 px colorTextQuaternary.
* Behaviour: dragging from a cleared value brings alpha back to 100 % (hue drag: s = b = 100 %;
  alpha drag: red); `onChange(color, css)` on every change (css = rgb string),
  `onChangeComplete` on release / input / preset.

### 14.3 Remaining Qt Quick Controls
* **DoubleSpinBox** = InputNumber (§4.3), sharing SpinBox's code (InputNumberStyle /
  InputNumberText / InputNumberHandler).
* **GroupBox** = Card with a title: 1 px colorBorderSecondary, radius 8, colorBgContainer; head
  **headerHeight = fontSizeLG·lineHeightLG + 2·padding = 56** including its 1 px bottom rule,
  `margin-bottom −1` (the body overlaps the rule), padding 0 24, title 16 / 600 colorTextHeading;
  body padding **24**. Small: head **38** (fontSize·lineHeight + 2·paddingXS), padding 0 12,
  title 14; body **12**. 300 px card with two lines: 149 high.
* **Tumbler** = TimePicker panel column: width **56** (controlHeightLG·1.4), cells **28** high
  inset 4 (48 wide), radius borderRadiusSM 4, 14/28 colorText centred; selected cell bg
  **controlItemBgActive** (#e6f4ff | #15325b), hover controlItemBgHover, `transition background
  motionDurationMid`.
* **DelayButton**, **SwipeDelegate**: no antd counterpart. DelayButton draws Button (§3) with a
  colorPrimary (danger colorError; primary type colorPrimaryActive) fill growing from the leading
  edge, label colorTextLightSolid over it. SwipeDelegate draws ItemDelegate's menu row on an
  opaque colorBgContainer so the swipe actions stay hidden.
