# Which design systems should Facet support next?

Research report for Facet (Qt Quick Controls 2 styles that reproduce web design
systems; today `Facet.Blueprint` and `Facet.Ant`). As of **2026-12-10**.

**Method.** Licenses were read from the LICENSE / COPYING / REUSE files in the
GitHub repositories (via the GitHub API), from `license` fields and LICENSE
files inside the published npm tarballs (registry.npmjs.org, cdn.jsdelivr.net),
and from vendor license pages. Popularity numbers come from the GitHub REST API
(stars, retrieved 2026-12-10) and the npm downloads API (window 2026-12-02 to
2026-12-08). Raw numbers are in the appendix at the end. Anything not checked
against a primary source is marked **(unverified)**.

**Legal yardstick.** Facet is Apache-2.0 (`LICENSE`, `NOTICE`). An asset is
"clear" when its license allows redistribution inside an Apache-2.0 library:
MIT, BSD, ISC, Apache-2.0, CC0/public domain for code and icons; OFL-1.1 (or
Apache-2.0) for fonts shipped as separate font files. CC BY requires
attribution; CC BY-SA / LGPL / GPL assets bring copyleft obligations; CC BY-ND
forbids adapted versions; vendor-only licenses (usable only inside the vendor's
platform) block the asset. This report is not legal advice; the "Blocked" and
"needs review" verdicts flag where a lawyer should look.

**Effort scale** (relative to what Facet has already built):
**S** = smaller than `Facet.Blueprint` (small token set, simple visuals, few
extra components); **M** = about `Facet.Blueprint` (fixed themes, about 50
styled controls, 20-30 extra components, reusable pipeline); **L** = about
`Facet.Ant` or more (algorithmic theming and/or no web reference to measure,
many extras, custom motion or shapes).

---

## 1. Executive summary: the top 5, in order

1. **Microsoft Fluent 2 (web: Fluent UI React v9 / Web Components v3).**
   Of all the look-alikes, Fluent ones have the most demand among Qt users:
   the QML library zhuzichu520/FluentUI has 4,607 stars and the Qt Widgets
   library PyQt-Fluent-Widgets has 8,190. Qt's own FluentWinUI3 covers only
   the Windows 11 *desktop* look. It is still "under development" (Dial,
   Drawer, SplitView, StackView, SwipeView and Tumbler fall back to Fusion),
   is built from image assets, and has no brand theming or extra components.
   A Facet.Fluent would add the Microsoft 365 / Teams web look on every
   platform. It would also add seed theming from a 16-shade brand ramp (the
   same architecture as Facet.Ant's seed tokens) and the extra components
   (DatePicker, Combobox/TagPicker, Tree, DataGrid, Toast, Drawer, Nav).
   Legal: code and icons are MIT, and Microsoft ships the icons as ready-made
   TTF fonts. Segoe UI must not be bundled: use the system font on Windows,
   with the web stack's fallbacks elsewhere. Effort **M**.
2. **IBM Carbon (v11).** Carbon is an enterprise, data-heavy, accessible design
   system with a distinctive look. Everything is legally clear and bundleable:
   code and 2,000+ icons are Apache-2.0, and IBM Plex is OFL-1.1. It is very
   active (v11.122.1 on 2026-12-03). It ships both React and web-component
   implementations to measure, with four fixed themes (White, Gray 10, Gray 90,
   Gray 100). We found no Qt port. Effort **M**.
3. **shadcn/ui** (with Radix/Base UI underneath). It is by far the most
   popular web UI look of 2026: 130,364 stars, and the `shadcn` CLI is
   downloaded 18.9 M times a week. Its token set is tiny (about 30 CSS
   variables, a base color, a `--radius`). Everything is clear: MIT code,
   Lucide icons (ISC), Geist and Inter fonts (OFL). The existing QML attempts
   (QtShadcn, 32 stars; SWB-QML-UI, 21; QSkin, 9) are months old and are not
   measured against the original. This is the quick win, effort **S-M**, and
   the best project for building the shared token and icon pipeline first.
4. **SAP Fiori "Horizon" (UI5 Web Components).** It is the most complete
   enterprise kit, with real **Cozy/Compact density**, light, dark and
   high-contrast themes, date and time pickers, tables, trees, value help,
   ShellBar and FlexibleColumnLayout. It is unusually easy to bundle: the
   `theming-base-content` repo is Apache-2.0 for *all* files, including the
   **72 font** and ready-made **TTF icon fonts** (SAP-icons,
   BusinessSuiteInAppSymbols), plus per-theme `design-tokens.json` and CSS
   variables. Users are concentrated in the SAP ecosystem. Effort **M-L**,
   because of its breadth.
5. **Adobe Spectrum 2 (React Spectrum S2 / Spectrum Web Components).** Its
   tokens are the most machine-readable we found: 2,724 tokens with *desktop*
   and *mobile* scale sets and light/dark color sets, all Apache-2.0. Code and
   icons are Apache-2.0 too. It fits pro and creative desktop tools, a big Qt
   segment. The one blocker is the font: Adobe Clean is "restricted ... for
   the exclusive use of Adobe products", so Facet must substitute
   **Source Sans 3** (Adobe's own OFL font) and accept some visual drift.
   Effort **M-L**.

**Runners-up (good, legally clear, M effort each):** Red Hat **PatternFly 6**
(MIT, OFL fonts; its pure HTML/CSS reference is the easiest to measure),
**AWS Cloudscape** (Apache-2.0, Open Sans, comfortable/compact density, made
for data-heavy consoles), **GitHub Primer** (MIT, DTCG tokens with
high-contrast and colorblind themes, developer tools) and **Siemens iX**
(MIT; industrial HMI, which is core Qt territory; only the "Community" theme
is open). Interesting but harder: **Material 3 Expressive** (no official web
implementation), **GNOME libadwaita** (fills a real Linux gap, but no web
reference and LGPL) and **JetBrains Int UI** (IDE-style desktop look; Swing
and Compose references only).

**Blocked:**

- **Shopify Polaris:** license restricted to Shopify apps.
- **Atlassian Design System:** the ADS license forbids derivative works and
  redistribution.
- **Elastic EUI:** SSPL / Elastic License 2.0.
- **PrimeVue / PrimeReact (Aura, Lara):** relicensed as commercial in
  2026-07.
- **Tailwind Plus / Catalyst:** a commercial license that forbids derivative
  libraries.
- **Workday Canvas:** tokens and icons are CC BY-ND.
- **Assets only:** Apple HIG (SF fonts and Symbols), GOV.UK (GDS Transport)
  and Salesforce Sans. See section 4.

---

## 2. Comparison table

Legend: **R** = Recommend, **M?** = Maybe, **B** = Blocked, **NF** = Not a fit.
"dl/wk" = npm downloads in the week 2026-12-02..08; "★" = GitHub stars on
2026-12-10.

| System | Owner | Code license | Icons license | Font (license / open substitute) | Tokens | Reference impl to render | Coverage vs QQC2 | Maintenance | Popularity | Desktop fit | Effort | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Fluent 2 (web)** | Microsoft | MIT | Fluent System Icons MIT, ships TTFs. Old Fabric MDL2 icons and Segoe are under a Microsoft-only assets license | Segoe UI (system font, not redistributable) / Selawik (OFL) or platform sans | `@fluentui/tokens` (TS); 16-shade brand ramp, then light/dark/high-contrast themes | `@fluentui/web-components` v3, `@fluentui/react-components` v9 | Full, plus Tree, DataGrid, DatePicker (compat), TagPicker, Toast, Drawer, Nav | Very active (WC 3.2.6, React 9.75.3, Dec 2026) | 20.5k ★; react-components 730k dl/wk; react-icons 995k | High | M | **R** |
| **IBM Carbon v11** | IBM | Apache-2.0 | Apache-2.0 (`@carbon/icons`, SVG) | IBM Plex (OFL), bundle it | `@carbon/themes` (JS/SCSS), 4 fixed themes, layer tokens | `@carbon/web-components`, `@carbon/react` + `@carbon/styles` | Full, plus DataTable, TreeView, DatePicker, UI Shell, Notification, ProgressIndicator | Very active (v11.122.1, 2026-12-03) | 9.7k ★; @carbon/react 209k, styles 240k | High | M | **R** |
| **shadcn/ui** | shadcn (Vercel) | MIT | Lucide ISC (Tabler etc. optional) | Geist / Inter (OFL) | about 30 CSS variables (oklch) plus `--radius`; base colors; light/dark | React + Tailwind registry (build a small harness) | Core controls, plus Combobox, Calendar/DatePicker, DataTable (TanStack), Sidebar, Sonner toasts | Very active (CLI 4.24.1, 2026-12-04) | 130k ★; CLI 18.9M dl/wk; lucide-react 150M | Medium-high | S-M | **R** |
| **SAP Fiori Horizon** | SAP | Apache-2.0 | Apache-2.0, ready TTF icon fonts | **72** (Apache-2.0), bundle it | `design-tokens.json` + CSS vars per theme (Horizon light/dark/HCB/HCW, Quartz); Cozy/Compact | `@ui5/webcomponents` (+ fiori, React wrappers) | Very broad: DatePicker/DateTime/Time, ComboBox, MultiComboBox, Table, Tree, ShellBar, SideNavigation, FlexibleColumnLayout, Wizard | Very active (v2.29.0, 2026-11-18) | 1.8k ★; @ui5/webcomponents 76k, theming-base-content 95k | Very high | M-L | **R** |
| **Adobe Spectrum 2** | Adobe | Apache-2.0 | Apache-2.0 (S2 icons, workflow icons) | Adobe Clean (Adobe-only) / **Source Sans 3** (OFL) | `@adobe/spectrum-tokens` 15.9: 2,724 tokens, desktop/mobile scale, light/dark | `@react-spectrum/s2`, Spectrum Web Components | Broad: Picker, ComboBox, DatePicker, TableView, TreeView, color tools, Toast | Very active (S2 1.9.0, 2026-12) | 16.1k ★; @adobe/react-spectrum 2.35M, s2 43k | High | M-L | **R** (font substitute) |
| **PatternFly 6** | Red Hat | MIT | PF icons MIT + Font Awesome Free (CC BY 4.0) | Red Hat Display/Text/Mono (OFL) | CSS vars (about 960 `--pf-t--*`), `@patternfly/react-tokens`; light, dark, high-contrast, plus glass/felt theme classes | `@patternfly/patternfly` (pure HTML/CSS), `@patternfly/react-core` | Very broad: Table/TreeTable, TreeView, DualListSelector, Wizard, DatePicker | Active (v6.7.0, 2026-10-15) | 0.8k ★; react-core 237k | High | M | **M?** (strong) |
| **AWS Cloudscape** | Amazon | Apache-2.0 | Apache-2.0 (in components) | Open Sans (OFL) | `@cloudscape-design/design-tokens`; light/dark; Comfortable/Compact | `@cloudscape-design/components` (React) | Data-heavy: Table, PropertyFilter, Cards, DatePicker, AppLayout, SplitPanel | Very active (3.0.1436, 2026-12-08) | 2.7k ★; 228k | High | M | **M?** (strong) |
| **GitHub Primer** | GitHub | MIT | Octicons MIT (GitHub logos excluded) | System stack (Mona Sans OFL optional) | `@primer/primitives` **DTCG** JSON5; light/dark/dimmed/HC/colorblind | `@primer/css`, `@primer/react` | Good: ActionMenu, SelectPanel, TreeView, DataTable, UnderlineNav. No DatePicker | Very active (@primer/react 38.48, 2026-12) | 13.1k ★ (css); react 84k, octicons 591k | High | M | **M?** (strong) |
| **Siemens iX** | Siemens | MIT | MIT (`@siemens/ix-icons`) | Community theme: Arial stack. Brand font and theme Siemens-only | CSS vars (`--si-sys-*`, `--si-ref-*`); light/dark; default/compact | `@siemens/ix` (Stencil web components) | Good (125 `ix-*` elements): DatePicker/DateTimePicker/TimePicker, Tree, Tabs, Pane, Toast, Upload, KPI, workflow steps; AG Grid and ECharts themes | Very active (6.1.0, 2026-12-08) | 0.4k ★; 35k | High (industrial) | M | **M?** |
| **Material 3 Expressive** | Google | Apache-2.0 (MWC); m3e MIT | Material Symbols Apache-2.0 (ships TTF) | Google Sans Flex / Roboto Flex (OFL) | material-color-utilities (has a **C++** port); M3 tokens | Material Web: maintenance mode, no Expressive. Community `@m3e/web` | Expressive extras: button groups, split button, FAB menu, loading indicator | MWC idle; m3e active (2.14.1) | MWC 11.5k ★ / 159k; m3e 0.4k ★ / 10k | Low-medium (touch-first) | L | **M?** (overlaps Qt Material) |
| **GNOME libadwaita** | GNOME | LGPL-2.1+ | LGPL-3.0 or CC BY-SA 3.0 US | Adwaita Sans/Mono (OFL) | CSS vars in GTK CSS (accent, window, view colors) | None on the web (GTK4 C) | Small, opinionated set (headerbar, boxed lists, toasts) | Active (1.10.0) | GNOME-hosted (n/a) | High on Linux | M | **M?** |
| **JetBrains Int UI** | JetBrains | Apache-2.0 | Apache-2.0 (IntelliJ icons) | Inter / JetBrains Mono (OFL) | IntelliJ `expUI_*.theme.json` | Swing (IntelliJ), Compose (Jewel). Ring UI is the web sibling | IDE-style: tool windows, tabs, trees, tables | Active (intellij-community) | intellij-community 20.8k ★; ring-ui 3.8k ★ | Very high | M-L | **M?** |
| **Radix Themes** | WorkOS | MIT | Radix Icons MIT | System | CSS vars, Radix Colors scales | `@radix-ui/themes` | Core, few data components | Slower (3.3.0, 2026-01-31) | 8.9k ★; 1.59M | Medium | S-M | **M?** (as shadcn variant) |
| **Bootstrap 5.3** | Bootstrap team | MIT | Bootstrap Icons MIT | System stack | Sass + CSS vars; light/dark color modes | `bootstrap` (pure CSS) | Core controls; no date picker or tree | Active (5.3.9, 2026-11-11) | 175k ★; 8.5M | Medium (web-page look) | S | **M?** |
| **SLDS 1 / SLDS 2 (Cosmos)** | Salesforce | BSD-3-Clause | CC BY-ND 4.0 | System stack (Salesforce Sans is Salesforce-only) | SLDS 2: `@salesforce-ux/design-tokens` (Style Dictionary, DTCG; Cosmos + Lightning Blue); license file missing | `@salesforce-ux/design-system` CSS (GitHub repo archived; npm still published) | Very broad CRM set | npm active (2.264.3 "Winter '27"); repo archived | 3.7k ★; 73k | High | M | **M?** (low priority) |
| **MUI Material UI / Joy** | MUI | MIT | Material Icons (Apache-2.0) | Roboto (OFL/Apache) | JS theme object | `@mui/material` | Broad (DataGrid and Pickers in MUI X; Pro tiers commercial) | Active (v9.6.0); Joy "on hold" | 99.5k ★; 16.1M | Medium | M | **M?** (overlaps Qt Material) |
| **Element Plus** | Element team | MIT | MIT (`@element-plus/icons-vue`) | System | CSS vars (per docs, unverified detail) | `element-plus` (Vue 3) | Broad (Table, Tree, DatePicker, Cascader) | Active (2.14.9) | 27.9k ★; 1.0M | High | M | **M?** (Ant-like) |
| **Arco Design** | ByteDance | MIT | MIT | System | Less/CSS vars; theme platform (unverified) | `@arco-design/web-react` / `web-vue` | Broad (Ant-like) | Active (2.66.19) | 5.8k ★ + 3.1k ★; 87k + 33k | High | M | **M?** |
| **Semi Design** | ByteDance (Douyin) | MIT | MIT | System | CSS vars, Semi DSM (unverified) | `@douyinfe/semi-ui` | Broad (Ant-like) | Active (2.105.2) | 10.5k ★; 38k | High | M | **M?** |
| **TDesign** | Tencent | MIT | MIT (`tdesign-icons`) | System | CSS vars (unverified detail) | `tdesign-vue-next`, `tdesign-react` | Broad (Ant-like) | Very active | 4.2k ★; 57k + 41k | High | M | **M?** |
| **Naive UI** | TuSimple / community | MIT | xicons (MIT, aggregated) | System | JS theme overrides | `naive-ui` (Vue 3) | Broad | Active (2.45.3) | 18.6k ★; 248k | Medium-high | M | **NF** (no distinct identity) |
| **Chakra UI v3** | Chakra team | MIT | none (BYO) | System | Panda-style tokens/recipes | `@chakra-ui/react` | Core | Active (3.38) | 40.8k ★; 2.5M | Medium | M | **NF** |
| **Mantine 9** | Mantine | MIT | Tabler MIT | System | CSS vars | `@mantine/core` | Broad incl. dates | Very active (9.9.0) | 32.1k ★; 4.2M | Medium-high | M | **NF** |
| **daisyUI 5 / Flowbite** | community / Themesberg | MIT (Flowbite Pro commercial) | Heroicons / Flowbite icons MIT | System | CSS vars; many themes | Tailwind plugins | Core, web-page oriented | Active | 43k ★ / 9.4k ★; 1.5M / 0.9M | Low-medium | S | **NF** (use as theme presets) |
| **Tailwind Plus / Catalyst** | Tailwind Labs | Commercial | Heroicons MIT | Inter (OFL) | Tailwind | paid | n/a | Active | n/a | n/a | n/a | **B** |
| **PrimeVue / PrimeReact (Aura, Lara)** | PrimeTek | **Commercial since 2026-07-15** (MIT until 4.5.5) | primeicons 8 commercial (7.0.0 MIT) | System | `@primeuix/themes` (now commercial) | paid | Broad | Active (commercial) | 14.5k ★; 1.18M | High | n/a | **B** |
| **Shopify Polaris** | Shopify | Custom: Shopify-integrated apps only | same | Inter | `@shopify/polaris-tokens` (same license) | archived React; closed web components | n/a | React deprecated (13.9.5, 2025-03) | 6.1k ★; 480k | n/a | n/a | **B** |
| **Atlassian DS** | Atlassian | npm Apache-2.0, but ADS license is Add-Ons only | same | Atlassian Sans (Inter derivative, employees only) / Inter (OFL) | `@atlaskit/tokens` (many themes) | `@atlaskit/*` | Broad | Very active | tokens 3.0M; button 295k | High | M | **B** (needs legal review) |
| **Elastic EUI** | Elastic | **SSPL-1.0 / Elastic License 2.0** | same | Inter | Sass/JS | `@elastic/eui` | Broad | Very active (v124) | 6.4k ★; 224k | High | n/a | **B** |
| **Workday Canvas** | Workday | Apache-2.0 (kit) | **CC BY-ND 4.0** | Roboto (unverified) | **CC BY-ND 4.0** tokens | `@workday/canvas-kit-react` | Broad | Active | 0.4k ★; 14k | High | n/a | **B** (ND) |
| **Uber Base Web** | Uber | MIT | MIT | Uber Move (proprietary, unverified) / system | JS theme | `baseui` | Broad | **Maintenance status** (last GH release 2023-06) | 9.0k ★; 107k | Medium | M | **NF** |
| **HPE Grommet / HPE DS** | HPE | Apache-2.0 | Apache-2.0 | Metric (HPE brand, unverified license) / Arial | `hpe-design-tokens` | `grommet` + `grommet-theme-hpe` | Medium | Active | 8.4k ★; 58k | Medium | M | **NF** |
| **VMware/Broadcom Clarity** | Broadcom | MIT | MIT | Clarity City (OFL, archived repo) | Sass/CSS vars | `@clr/angular` (Angular only); Clarity Core "no longer supported" | Broad | Declining | 0.4k ★; 51k | High | M | **NF** |
| **GOV.UK Frontend** | UK GDS | MIT | n/a | **GDS Transport: gov.uk domains only** / Arial or Roboto | Sass | `govuk-frontend` | Forms and web pages | Active (6.6.0) | 1.5k ★; 311k | Low | S | **NF** (font blocked) |
| **USWDS 3** | US GSA | Public domain / CC0 (+OFL, Apache parts) | Material Icons Apache-2.0 + CC0 changes | Public Sans, Source Sans Pro, Merriweather (OFL) | Sass tokens | `@uswds/uswds` | Web-page patterns | Active (3.14.0) | 7.3k ★; 88k | Low | S | **NF** |
| **Vercel Geist** | Vercel | Not published (`@vercel/geistcn` not on npm) | n/a | Geist (OFL) | docs only | none open | n/a | n/a | font 4.0M dl/wk | n/a | n/a | **NF** (use the font with shadcn) |
| **Apple HIG** | Apple | n/a (Qt ships macOS/iOS styles) | SF Symbols: Apple platforms only | SF Pro: Apple-platform mock-ups only | n/a | none on the web | n/a | n/a | n/a | n/a | n/a | **NF / B** (assets) |
| **KDE Breeze** | KDE | GPL/LGPL | Breeze icons LGPL | Noto Sans (OFL) | KColorScheme | already a Qt style (`org.kde.desktop`, `qqc2-breeze-style`) | n/a | Active | n/a | High | n/a | **NF** (already exists) |
| **elementary Granite** | elementary | LGPL-3.0 (Granite), GPL-3.0 (stylesheet) | GPL-3.0 | Inter (OFL) | GTK CSS | none on the web | Small | Active | 0.3k ★ | Medium | M | **NF** |

Notes on the table: npm counts include CI and transitive installs (lucide-react
and the Radix packages are pulled in by shadcn/ui, for example), so compare them
only as orders of magnitude. For reference, Facet's current systems are at
22.3k ★ / 424k dl/wk (Blueprint, `@blueprintjs/core`) and 100.5k ★ / 5.81M dl/wk
(Ant Design, `antd`).

---

## 3. Per-candidate notes

### 3.1 Microsoft Fluent 2 (web), compared with Qt's FluentWinUI3: Recommend, #1

**Owner and status.** Microsoft owns
[microsoft/fluentui](https://github.com/microsoft/fluentui) (20,460 ★). It is
very active: `@fluentui/react-components` 9.75.3 and `@fluentui/web-components`
3.2.6 were published in December 2026.

**Licensing.** The code is MIT, but the
[LICENSE](https://github.com/microsoft/fluentui/blob/master/LICENSE) adds:
"Usage of the fonts and icons referenced in Fluent UI React is subject to the
terms listed at https://aka.ms/fluentui-assets-license". That link resolves to
the *Microsoft Fabric Assets License Agreement* (Nov 2019,
[PDF](https://res-1.cdn.office.net/files/fabric/assets/microsoft_fabric_assets_license_agreement_nov_2019.pdf)).
It covers the "Segoe font, Microsoft Office icons, Microsoft Fabric icons" and
licenses them "exclusively" for applications that use a Microsoft API or
interact with a Microsoft service. So Facet must not bundle Segoe UI or the old
MDL2 icon font. The current icon set,
[Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons),
is plain MIT (11,036 ★; `@fluentui/react-icons` 995k dl/wk), and it already
ships `FluentSystemIcons-Regular.ttf`, `-Filled.ttf` and `-Light.ttf`, which
Facet can use as-is, like Blueprint's TTFs.

**Fonts.** The font token is
`'Segoe UI', 'Segoe UI Web (West European)', -apple-system, BlinkMacSystemFont, Roboto, 'Helvetica Neue', sans-serif`
([`packages/tokens/src/global/fonts.ts`](https://github.com/microsoft/fluentui/blob/master/packages/tokens/src/global/fonts.ts)).
Facet should use the system font: Segoe UI on Windows, the platform sans
elsewhere. [Selawik](https://github.com/microsoft/Selawik) (OFL-1.1) is
"an open source replacement for Segoe UI", but it is "missing kerning" and was
last released in 2015, so treat it as a last resort.

**Tokens and theming.** `BrandVariants` is a 16-step ramp
(`Brands = 10 | 20 | ... | 160` in
[`packages/tokens/src/types.ts`](https://github.com/microsoft/fluentui/blob/master/packages/tokens/src/types.ts)).
It feeds `createLightTheme` / `createDarkTheme`, and there are built-in web
light/dark and Teams light/dark/high-contrast themes. This is seed theming,
the same shape as Facet.Ant's seed-to-map token engine.

**What Facet would add over FluentWinUI3.** Qt's
[FluentWinUI3](https://doc.qt.io/qt-6/qtquickcontrols-fluentwinui3.html)
(since Qt 6.8) "is not a native style and can be run on all supported
platforms". However, it is "under development": Dial, Drawer, SplitView,
StackView, SwipeView and Tumbler fall back to Fusion, and it "incorporates
image assets" that limit customization. Facet.Fluent would add:

- the Fluent 2 *web* (Microsoft 365 / Teams) look, consistent on every
  platform;
- brand theming from one key color;
- full control coverage;
- density through the size props;
- the extra components Qt lacks: Calendar/DatePicker (compat), Combobox,
  TagPicker, Tree, DataGrid, Toast, Drawer, Nav, MessageBar, InfoLabel,
  SearchBox, SwatchPicker and ColorPicker (component list per the
  [Storybook](https://react.fluentui.dev), not individually verified).

**Existing Qt ports.** The demand is real, but the ports are component sets,
not Qt Quick Controls styles measured against the original:

- [zhuzichu520/FluentUI](https://github.com/zhuzichu520/FluentUI) (MIT,
  4,607 ★). Its last release was 1.7.7 on 2024-07-10, and the README now says
  "PLEASE USE THE BRAND NEW FluentUI Pro", which is
  [FluentUI2](https://github.com/zhuzichu520/FluentUI2), under GPL-3.0.
- [PySide6-FluentUI-QML](https://github.com/zhuzichu520/PySide6-FluentUI-QML)
  (MIT, 461 ★).
- [Rin-UI](https://github.com/RinLit-233-shiroko/Rin-UI) (MIT, 194 ★).
- For Widgets: [PyQt-Fluent-Widgets](https://github.com/zhiyiYo/PyQt-Fluent-Widgets)
  (GPL-3.0 or commercial, 8,190 ★) and
  [ElaWidgetTools](https://github.com/Liniyous/ElaWidgetTools) (MIT, 2,535 ★).

**Effort M.** The work is:

- port the brand-ramp generation (the algorithm behind the theme designer's
  key-color to ramp; its details are unverified);
- render `@fluentui/web-components` in the harness, which needs shadow-DOM
  traversal;
- no icon conversion is needed.

### 3.2 IBM Carbon v11: Recommend, #2

**Owner and status.** IBM owns
[carbon-design-system/carbon](https://github.com/carbon-design-system/carbon)
(Apache-2.0, 9,681 ★, v11.122.1 on 2026-12-03). The legacy
`carbon-components` package is deprecated on npm.

**Licensing.** Everything Facet needs is clear:

- Icons: `@carbon/icons` 11.93.0 is Apache-2.0, with about 2,800 SVG files.
- Font: [IBM Plex](https://github.com/IBM/plex) is OFL-1.1 (11,836 ★;
  `@ibm/plex` 559k dl/wk).
- Brand: IBM's logo and marks are not part of the kit.

**Themes and tokens.** There are four themes: White (the default), Gray 10,
Gray 90 and Gray 100
([themes overview](https://carbondesignsystem.com/elements/themes/overview/)).
"Tokens are universal and never change across themes", and custom themes
override token values. That maps cleanly onto Facet's QML token singletons.

**References to render.** `@carbon/web-components` (41k dl/wk) and
`@carbon/react` 1.122.1 (209k) + `@carbon/styles` (240k). The extra
enterprise patterns in `@carbon/ibm-products` (43k) include Tearsheet, side
panels and data grids.

**Coverage and fit.** Coverage includes DataTable (with expansion, selection,
batch actions and toolbar), TreeView, DatePicker and TimePicker,
ComboBox/MultiSelect/FilterableMultiSelect, Menu/MenuButton/OverflowMenu,
Modal, Tabs, Notification/Toast, ProgressIndicator, Tile, UI Shell and
ContentSwitcher
([components](https://carbondesignsystem.com/components/overview/)). It fits
data-heavy desktop UI well: there are small and extra-small sizes, condensed
tables, a strong focus and keyboard model, and IBM accessibility requirements.

**Existing Qt ports.** None found (GitHub search, 2026-12-10).

**Effort M.** The work is:

- generate the four themes from `@carbon/themes`;
- convert the SVGs to a font with the existing Ant tool;
- bundle Plex Sans and Plex Mono.

There is no seed engine to write.

### 3.3 shadcn/ui: Recommend, #3 (the quick win)

**Owner and status.** [shadcn-ui/ui](https://github.com/shadcn-ui/ui) (MIT,
130,364 ★; `shadcn` CLI 4.24.1, 18.9M dl/wk) is copy-paste React components
on Radix (`@radix-ui/react-dialog` 104.6M dl/wk) or Base UI (`@base-ui/react`
34.2M dl/wk), styled with Tailwind.

**Theming.** Per [the theming docs](https://ui.shadcn.com/docs/theming):

- CSS variables: `--background`, `--foreground`, `--card`, `--popover`,
  `--primary`, `--secondary`, `--muted`, `--accent`, `--destructive`,
  `--border`, `--input`, `--ring`, `--chart-1..5` and `--sidebar-*`;
- oklch values;
- base colors Neutral, Stone, Zinc, Mauve, Olive, Mist and Taupe;
- `--radius`, default 0.625rem, from which a scale is derived;
- light values on `:root`, dark values on `.dark`;
- visual styles chosen in `components.json` (for example `"style": "base-nova"`).

**Licensing.** All clear: [Lucide](https://github.com/lucide-icons/lucide)
icons are ISC (some derived from Feather, MIT; `lucide-react` 150M dl/wk),
and the Geist ([vercel/geist-font](https://github.com/vercel/geist-font)) and
Inter ([rsms/inter](https://github.com/rsms/inter)) fonts are OFL-1.1.

**Reference implementation.** There is no published component package, so
Facet needs a small Vite + React + Tailwind harness that renders the registry
components in one chosen style. Expose base color and radius as attached
properties.

**Existing Qt ports.** All small, young, and not measured against the
original:

- [QtShadcn/qtshadcn](https://github.com/QtShadcn/qtshadcn) (MIT, 32 ★,
  created 2026-08-17);
- [xxmzwf/SWB-QML-UI](https://github.com/xxmzwf/SWB-QML-UI) (MIT, 21 ★);
- [jnchen/QSkin](https://github.com/jnchen/QSkin) (Apache-2.0, 9 ★; "One
  style contract, four design languages (TDesign, Ant Design, Arco Design,
  shadcn)");
- [JunchongTang/shadcn-qtquick](https://github.com/JunchongTang/shadcn-qtquick)
  (1 ★).

**Fit.** Medium-high on the desktop: it suits dashboards and admin tools, and
Facet could add a compact density. It is also a natural home for palette
presets (Nord, Catppuccin, Dracula) and an alternative Radix Themes
color-scale preset.

**Effort S-M.** It is the best first project for building the generic
CSS-variable token importer and the SVG-to-font pipeline.

### 3.4 SAP Fiori "Horizon" (UI5 Web Components): Recommend, #4

**Owner and status.** SAP owns
[UI5/webcomponents](https://github.com/UI5/webcomponents) (Apache-2.0,
1,803 ★, v2.29.0 on 2026-11-18). The README says the components "Implement the
SAP Fiori design and follow the SAP Fiori Design Guidelines"; React wrappers
are in [UI5/webcomponents-react](https://github.com/UI5/webcomponents-react).

**Licensing.** Every asset can be bundled.
[SAP/theming-base-content](https://github.com/SAP/theming-base-content)
declares `Files: * ... License: Apache-2.0` in its REUSE `.reuse/dep5`. That
includes the **72** font files and the **TTF icon fonts** `SAP-icons.ttf`,
`SAP-icons-TNT.ttf` and `BusinessSuiteInAppSymbols.ttf`. SAP's designer
toolkit also says the 72 download is under Apache 2.0
([designer toolkit](https://experience.sap.com/fiori-design-web/explore_category/designer-toolkit)).

**Tokens.** Each theme folder has `design-tokens.json` (Style-Dictionary-like
`value`/`type` with `{ref}` aliases), `css_variables.css` (about 1,600
`--sap*` variables for Horizon) and LESS files.

**Themes and density.** The themes are
[`sap_horizon` (Morning Horizon, the default), `sap_horizon_dark` (Evening Horizon), `sap_horizon_hcb`, `sap_horizon_hcw`](https://ui5.github.io/webcomponents/docs/advanced/configuration/),
plus the older Quartz (`sap_fiori_3*`) family. Compact density uses the
`data-ui5-compact-size` attribute or the `ui5-content-density-compact` class
([RTL & compact mode](https://github.com/UI5/webcomponents/blob/main/docs/2-advanced/02-RTL-and-compact-mode.md)).
That is a direct match for a `Fiori.density` attached property.

**Popularity and adoption.** `@ui5/webcomponents` has 76k dl/wk,
`@sap-theming/theming-base-content` 95k and `@openui5/sap.m` 59k. Adoption is
enterprise-wide in the SAP ecosystem: S/4HANA and BTP apps.

**Trademarks.** SAP and Fiori are SAP trademarks, so use a neutral module
name or an explicit "not affiliated" notice. SAP describes the guidelines as
developed primarily for SAP's own apps (seen in search results around the
[SAP design system pages](https://www.sap.com/design-system/fiori-design-web/v1-120/discover/sap-design-system/sap-fiori);
the exact page is unverified). That is not a license restriction.

**Existing Qt ports.** None found.

**Effort M-L.** The catalogue is very broad: ShellBar, SideNavigation,
FlexibleColumnLayout, Wizard, value-help dialogs, tables and trees. The
harness needs shadow-DOM traversal. Following the scope rule in Facet's notes,
port the Qt-relevant subset first: controls, date and time pickers,
ComboBox/MultiComboBox, Table and Tree delegates, ShellBar and SideNavigation.

### 3.5 Adobe Spectrum 2: Recommend, #5 (font substitute)

**Owner and status.** Adobe owns
[adobe/react-spectrum](https://github.com/adobe/react-spectrum) (Apache-2.0,
16,122 ★). It describes Spectrum as "Adobe's design system ... for all Adobe
applications". `@react-spectrum/s2` 1.9.0 has 43k dl/wk; the Spectrum 1
`@adobe/react-spectrum` has 2.35M.
[Spectrum Web Components](https://github.com/adobe/spectrum-web-components)
is also Apache-2.0 (gen1-1.12.6, 2026-11-10). spectrum-css is archived on
GitHub.

**Tokens.** The best structured of any candidate:
[adobe/spectrum-design-data](https://github.com/adobe/spectrum-design-data)
publishes `@adobe/spectrum-tokens` 15.9.1 (Apache-2.0) with 2,724 tokens,
including per-component tokens (accordion, action-button, ...), **desktop and
mobile scale sets**, light and dark color sets, and JSON schemas.

**Icons.** `@spectrum-icons/workflow` (Apache-2.0, 2.25M dl/wk),
`@adobe/spectrum-css-workflow-icons` (Apache-2.0) and the S2 icon modules in
`@react-spectrum/s2` (Apache-2.0).

**Font: the one blocker.** S2 loads `adobe-clean-spectrum-vf` from
`use.typekit.net`. Adobe's Spectrum fonts page states: "Adobe Clean, Adobe
Clean Serif, and Adobe Clean Han are restricted fonts for the exclusive use of
Adobe products and software" ([spectrum.adobe.com/page/fonts](https://spectrum.adobe.com/page/fonts),
as indexed by search; the page returned 404 on 2026-12-10). Substitute
[Source Sans 3](https://github.com/adobe-fonts/source-sans) (OFL-1.1). The
code font, Source Code Pro, is already OFL.

**Fit.** Very good for pro and creative desktop tools, thanks to the dark
themes, the desktop scale and the dense ActionButton/ActionBar patterns.

**Existing Qt ports.** None found.

**Effort M-L.** Tokens import almost directly. But S2 styles are generated at
build time by style macros, and every text metric must be re-checked with the
substitute font.

### 3.6 Red Hat PatternFly 6: Maybe (strong runner-up)

**Owner and status.** "PatternFly is sponsored and maintained by Red Hat, but
is open to all", and "enables teams to create consistent and scalable
enterprise products" ([patternfly.org](https://www.patternfly.org/)). Both
[patternfly/patternfly](https://github.com/patternfly/patternfly) (pure
HTML/CSS) and [patternfly-react](https://github.com/patternfly/patternfly-react)
are MIT, at v6.7.0 (2026-10-15); `@patternfly/react-core` has 237k dl/wk.

**Licensing.** Fonts are Red Hat Display, Text and Mono
([RedHatOfficial/RedHatFont](https://github.com/RedHatOfficial/RedHatFont),
OFL-1.1). `@patternfly/react-icons` is MIT but bundles Font Awesome Free
5.15.4 SVGs. Those icons are CC BY 4.0, so attribution is required, and the
brand icons are trademarks, so skip them.

**Tokens.** About 960 `--pf-t--*` CSS custom properties in
`patternfly-base.css` 6.7.0, also exported as `@patternfly/react-tokens`. The
themes are switched with `pf-v6-theme-dark`, `pf-v6-theme-high-contrast`,
`pf-v6-theme-glass` and `pf-v6-theme-felt` classes.

**Coverage and effort.** Coverage is the broadest after SAP: tables and tree
tables, TreeView, DualListSelector, Wizard and DatePicker. Its pure CSS
reference is the easiest of all candidates to measure. Effort M.

### 3.7 AWS Cloudscape: Maybe (strong runner-up)

**Owner and status.**
[cloudscape-design/components](https://github.com/cloudscape-design/components)
is Apache-2.0 (2,701 ★, 3.0.1436 on 2026-12-08, 228k dl/wk). Cloudscape "was
built for and is used by Amazon Web Services (AWS) products and services"
([cloudscape.design](https://cloudscape.design/)).

**Fonts and density.** The default font is Open Sans
([typography](https://cloudscape.design/foundation/visual-foundation/typography/)).
There are Comfortable and Compact modes
([content density](https://cloudscape.design/foundation/visual-foundation/content-density/))
and a dark mode. Tokens are in `@cloudscape-design/design-tokens`
(Apache-2.0).

**Fit and effort.** It is the best fit for data-heavy console and admin apps:
Table, PropertyFilter, Cards, SplitPanel, AppLayout and DatePicker. Avoid
AWS marks. Effort M.

### 3.8 GitHub Primer: Maybe (strong runner-up)

**Owner and status.** [primer/react](https://github.com/primer/react) (MIT,
`@primer/react` 38.48.0, 84k dl/wk) and
[primer/css](https://github.com/primer/css) (MIT, 13,069 ★). Tokens are in
[primer/primitives](https://github.com/primer/primitives) (161k dl/wk).

**Tokens.** Real **DTCG** (`$value`, `$type`, JSON5), with light, dark, dark
dimmed, high-contrast and colorblind overrides.

**Icons and fonts.** [Octicons](https://github.com/primer/octicons) are MIT
(591k dl/wk). The exception is the GitHub logos: "When using the GitHub
logos, be sure to follow the GitHub logo guidelines", so leave them out. The
font is the system stack, with [Mona Sans](https://github.com/github/mona-sans)
(OFL) optional.

**Fit and effort.** Best for developer tools. There is no date picker. It is
a good second customer for a DTCG token pipeline. Effort M.

### 3.9 Siemens Industrial Experience (iX): Maybe (industrial niche)

**Owner and status.** [siemens/ix](https://github.com/siemens/ix) (MIT,
@siemens/ix 6.1.0, 35k dl/wk) is "a design system ... for industrial software
products". Icons are MIT ([siemens/ix-icons](https://github.com/siemens/ix-icons)).

**Themes.** Only the Community light and dark themes ship in the package
(`dist/siemens-ix/theme/community-*.css`). They have about 1,600
`--si-sys-*`/`--si-ref-*` variables, an Arial font stack and
`data-ix-density=default|compact`. The Siemens AG brand theme "is exclusively
available for official Siemens AG products"
([theming docs](https://ix.siemens.io/docs/styles/theming/usage-developers);
[community thread](https://community.siemens.com/t/where-can-i-find-siemens-ix-brand-theme/595)).

**Coverage.** The package has 125 `ix-*` elements, including date, time
and date-time pickers, tree, tabs, slide-in panes, toasts, upload, KPI,
event list and workflow steps. There are also MIT AG Grid and ECharts themes
(`@siemens/ix-aggrid` 6.0.1, `@siemens/ix-echarts` 5.0.0).

**Fit and effort.** Industrial HMI is core Qt territory, but the open theme
is less recognizable than the Siemens brand look. Effort M.

### 3.10 Material 3 Expressive, compared with Qt's Material style: Maybe (overlap)

**What Qt already has.** Qt's Material style "was updated to Material 3" in
Qt 6.5 ([What's new in 6.5](https://doc.qt.io/qt-6/whatsnew65.html)). It has
Normal and Dense variants and `containerStyle`, but its docs mention neither
Expressive nor dynamic color
([Material style](https://doc.qt.io/qt-6/qtquickcontrols-material.html)).

**No official web reference.** The official
[Material Web](https://github.com/material-components/material-web) README
says "MWC is in maintenance mode pending new maintainers", and it has no
Expressive components. The community
[matraic/m3e](https://github.com/matraic/m3e) (MIT, 359 ★, `@m3e/web` 2.14.1,
9.9k dl/wk; "not affiliated with or endorsed by Google") implements M3
Expressive web components and could serve as the measured reference.

**Licensing.** All clear:

- Google Sans Flex and Google Sans are OFL in google/fonts
  ([ofl/googlesansflex](https://github.com/google/fonts/tree/main/ofl/googlesansflex),
  released as OFL on 2025-11-18 per
  [9to5Google](https://9to5google.com/2025/11/18/google-sans-flex-font-available/));
- Material Symbols are Apache-2.0 with ready variable TTFs
  ([google/material-design-icons](https://github.com/google/material-design-icons));
- [material-color-utilities](https://github.com/material-foundation/material-color-utilities)
  (Apache-2.0) includes a `cpp/` implementation, so seed-based dynamic color
  can be ported directly.

**What Facet would add.** Expressive shapes and spring motion, dynamic color,
the new components (button groups, split button, FAB menu, loading indicator;
the list is unverified against Google's spec) and date and time pickers.

**Existing ports.** [Qaterial](https://github.com/OlivierLDff/Qaterial) (MIT,
362 ★, active), [lirios/fluid](https://github.com/lirios/fluid) (MPL-2.0,
892 ★, last release 2023-11) and papyros/qml-material (archived).

**Fit and effort.** Effort L. It is touch-first, so its desktop fit is lower.

### 3.11 GNOME libadwaita: Maybe (fills a Linux gap)

**Owner and status.** [GNOME/libadwaita](https://gitlab.gnome.org/GNOME/libadwaita)
([mirror](https://github.com/GNOME/libadwaita)) is LGPL-2.1+, version 1.10.0.

**Licensing.**

- Icons: [adwaita-icon-theme](https://github.com/GNOME/adwaita-icon-theme)
  is under "either the GNU LGPL v3 or Creative Commons Attribution-Share
  Alike 3.0 United States".
- Fonts: [Adwaita Sans and Adwaita Mono](https://github.com/GNOME/adwaita-fonts)
  ("a variation of Inter" and a customized Iosevka) are OFL-1.1.

**The gap.** The Qt Adwaita bridges are dead:
[FedoraQt/adwaita-qt](https://github.com/FedoraQt/adwaita-qt) is archived
(last release 2022-09) and
[QGnomePlatform](https://github.com/FedoraQt/QGnomePlatform) is archived
(2023-08). Qt Quick apps on GNOME therefore look foreign.

**Constraints.** There is no web reference, so measure GTK4 renders (for
example the libadwaita demo) and the SCSS sources. Because of the LGPL, either
license this one module LGPL-2.1+ or have a lawyer confirm that measured values
are fine. On Linux, prefer the system icon theme (`QIcon::fromTheme`) over
bundling. Effort M.

### 3.12 JetBrains Int UI (IntelliJ "New UI"): Maybe (desktop-native)

**Sources.** The New UI is defined in machine-readable theme JSON in
[JetBrains/intellij-community](https://github.com/JetBrains/intellij-community)
(Apache-2.0; `platform/platform-resources/src/themes/expUI/expUI_light.theme.json`
and `expUI_dark.theme.json`). [Jewel](https://github.com/JetBrains/jewel)
re-implements it for Compose Desktop and has moved into intellij-community.
[Ring UI](https://github.com/JetBrains/ring-ui) (Apache-2.0, 3,797 ★) is the
web kit "for web-based products built inside JetBrains, as well as
third-party plugins". It is not the IDE look.

**Fit.** Very good for IDE-like Qt tools.

**Effort M-L.** There is no web reference, so measure Swing or Compose
renders. The default UI fonts (Inter, JetBrains Mono, both OFL) are
unverified for each OS.

### 3.13 Radix Themes: Maybe, as a preset of the shadcn module

[radix-ui/themes](https://github.com/radix-ui/themes) (MIT, "Maintained by
@workos", 8,916 ★, 1.59M dl/wk) has slowed: its last release was 3.3.0 on
2026-01-31. Its 12-step [Radix Colors](https://github.com/radix-ui/colors)
(MIT) are useful as color presets.

### 3.14 Bootstrap 5.3: Maybe (cheap, web-familiar)

[twbs/bootstrap](https://github.com/twbs/bootstrap) (MIT, 175,177 ★, 8.5M dl/wk,
5.3.9 on 2026-11-11) has CSS variables and light/dark color modes;
[Bootstrap Icons](https://github.com/twbs/icons) are MIT. Effort S, but it has
little desktop identity. The old QML attempts are stale: StratifyLabs/StratifyQML
(2018) and brexis/qml-bootstrap (2017, Ionic-like).

### 3.15 Salesforce SLDS 1 / SLDS 2 (Cosmos): Maybe, low priority

**Status.** The GitHub repo
[salesforce-ux/design-system](https://github.com/salesforce-ux/design-system)
is archived (last GitHub release v2.27.2, 2025-07-10). npm
`@salesforce-ux/design-system` 2.264.3 ("Winter '27", BSD-3-Clause, 73k dl/wk)
is still published from a private repository.

**Licensing.**

- Icons and images: "Creative Commons Attribution-NoDerivatives 4.0" (README
  Licenses). They can be bundled unmodified with attribution.
- Salesforce Sans: licensed only "to create applications with the Salesforce
  Lightning Design System that run in Salesforce or on a Salesforce platform"
  ([font license](https://github.com/salesforce-ux/licenses/blob/master/LICENSE-font.txt)).
  The current tokens use a system font stack instead, so the font is not
  needed.

**SLDS 2 tokens.** `@salesforce-ux/design-tokens` 4.1.0 has Cosmos and
Lightning Blue themes, CSS/iOS/Android outputs, Style Dictionary and a DTCG
validator, with 524 `--slds-g-*` variables. Its license field points to a
LICENSE.txt that is not in the package **(unverified)**.

**Fit.** The look is CRM-specific.

### 3.16 MUI (Material UI / Joy UI): Maybe, low

[mui/material-ui](https://github.com/mui/material-ui) (MIT, 99,471 ★,
`@mui/material` 9.6.0, 16.1M dl/wk) follows Google's Material Design. Material
Design 3 support is not confirmed for v9 (unverified). Joy UI: "Joy UI is in
beta and development is currently on hold"
([v7 docs](https://v7.mui.com/joy-ui/getting-started/)). It overlaps Qt
Material, and its data grid and date pickers have commercial Pro/Premium tiers
in MUI X.

### 3.17 Element Plus, Arco, Semi, TDesign (Maybe later) and Naive UI (Not a fit)

All are MIT (npm and GitHub verified) and popular in China:

| Library | Stars | Weekly downloads |
|---|---|---|
| Element Plus | 27.9k | 1.0M |
| Arco (React / Vue) | 5.8k / 3.1k | 87k / 33k |
| Semi | 10.5k | 38k |
| TDesign (Vue Next / React) | 4.2k | 57k / 41k |
| Naive UI | 18.6k | 248k |

They share Ant's enterprise visual language, so they add less to Facet than a
new family does. QSkin (QML, Apache-2.0) already targets TDesign, Arco and
shadcn, and [HuskarUI](https://github.com/mengps/HuskarUI) (MIT, 616 ★,
active) targets Ant. If Facet later wants a second Chinese enterprise module,
pick Element Plus (largest user base) or TDesign (Tencent, very active across
Vue, React, Flutter and mini-program). Naive UI is popular but has no visual
identity of its own, so it is not a fit.

### 3.18 Chakra UI, Mantine, daisyUI, Flowbite: Not a fit

All are MIT and popular (Chakra 40.8k ★ / 2.5M; Mantine 32.1k ★ / 4.2M;
daisyUI 43.1k ★ / 1.5M; Flowbite 9.4k ★ / 0.9M). They are generic web kits
without a recognizable design language that Qt users ask for by name, and
daisyUI and Flowbite are website-oriented Tailwind plugins. Their palettes
could become theme presets in the shadcn module.

### 3.19 Other systems considered (one line each)

- **GitLab Pajamas:** `@gitlab/ui` and `@gitlab/svgs` are MIT (138k / 96k
  dl/wk). It overlaps Primer in the developer-tools segment; prefer Primer.
- **Grafana Saga:** `@grafana/ui` is Apache-2.0 (189k dl/wk), but Grafana
  itself is AGPL-3.0. A dark-first dashboard niche; maybe later.
- **Oracle Redwood (Oracle JET):** UPL-1.0 (6.7k dl/wk). The Redwood font
  licensing is unverified and adoption outside Oracle is low. Not evaluated
  further.
- **Canonical Vanilla:** LGPL-3.0 (27k dl/wk). Ubuntu web look; low desktop
  value.
- **System76 COSMIC:** [libcosmic](https://github.com/pop-os/libcosmic) is
  MPL-2.0 (978 ★). Rust/iced, no web reference. Revisit with Adwaita if Linux
  desktop looks become a theme.
- **Palettes:** Nord, Catppuccin and Dracula are palettes, not design systems.
  Offer them only as color presets for token-light modules (shadcn, Radix).

---

## 4. Blocked or not recommended

### 4.1 Blocked by license (do not build)

| System | Blocking reason (primary source) |
|---|---|
| **Shopify Polaris** | [LICENSE.md](https://github.com/Shopify/polaris-react-archive/blob/main/LICENSE.md): rights "may only be exercised to develop and distribute applications that integrate or interoperate with Shopify software or services", and stand-alone apps must be "dissimilar and visually distinct from Shopify products". A look-alike style is the opposite of that. `@shopify/polaris-icons` and `@shopify/polaris-tokens` point to the same license. Polaris React is deprecated and the repo is archived. |
| **Atlassian Design System** | The [ADS license](https://atlassian.design/license) (updated 2025-03-13) grants use only for Add-Ons that interoperate with Atlassian products. It forbids you to "modify or adapt", "create any derivative works based upon" or "distribute or transfer the ADS". The `@atlaskit/*` npm packages are Apache-2.0, and the ADS license says OSS licenses "may grant you additional rights to the OSS code itself". But a full visual clone is a derivative of the ADS, and the UI font (Atlassian Sans, an Inter derivative) is employee-only. Blocked unless Atlassian confirms otherwise in writing. |
| **Elastic EUI** | [LICENSE.txt](https://github.com/elastic/eui/blob/main/LICENSE.txt): "a dual license under the Server Side Public License, v 1 and the Elastic License 2.0" by default. These are not OSI licenses and are incompatible with an Apache-2.0 library that would carry derived tokens and icons. |
| **PrimeVue / PrimeReact (Aura, Lara, Nora), PrimeIcons** | Relicensed. primevue 5.0.0, @primeuix/themes 3.0.0 and primeicons 8.0.0 were published on 2026-07-15 under the "PrimeUI License". It is commercial, with a free Community tier only for small organizations, and needs a license key. It says "You may not ... redistribute it as a component library or development tool". The last MIT versions (primevue 4.5.5, @primeuix/themes 2.0.3, primeicons 7.0.0) are frozen and their repos are archived. Porting them would be legal, but tied to an abandoned version. |
| **Tailwind Plus (incl. Catalyst UI kit)** | Paid license. Per [tailwindcss.com/plus/license](https://tailwindcss.com/plus/license) (read via a search summary; the page needs a login), you may not publish components or templates, or derivatives of them, in public repositories, build UI kits from them, or convert them to other frameworks for distribution. The Catalyst-specific wording is **(unverified)**. |
| **Workday Canvas** | The kit is Apache-2.0, but `@workday/canvas-tokens-web` and `@workday/canvas-system-icons-web` are **CC-BY-ND-4.0** (npm license fields). Porting the token values or re-encoding the icons into Facet would be an "adapted" work. That needs legal review, and the demand is low (14k dl/wk). |

### 4.2 Assets cannot be bundled, and the system is not a fit anyway

- **Apple HIG.** SF fonts are licensed for creating mock-ups of UIs for Apple
  platforms
  ([Apple Design Resources License](https://developer.apple.com/support/downloads/terms/apple-design-resources/Apple-Design-Resources-License-20230621-English.pdf),
  [Apple fonts](https://developer.apple.com/fonts/)), and SF Symbols are for
  Apple platforms only. Qt already ships the macOS and iOS styles, which use
  the real system font and native rendering, so Facet has nothing to add.
- **GOV.UK Design System.** The code is MIT, but GDS Transport is licensed
  only for www.gov.uk, *.service.gov.uk and *.blog.gov.uk
  ([GDS design notes](https://designnotes.blog.gov.uk/2015/03/11/can-i-use-the-gov-uk-fonts);
  [typeface guidance](https://design-system.service.gov.uk/styles/typeface)).
  The crown and GOV.UK branding are reserved for government services, and the
  patterns are for transactional web pages, not desktop apps.
- **Salesforce Sans.** It is licensed only for SLDS apps "that run in
  Salesforce or on a Salesforce platform". This does not block SLDS itself,
  because current SLDS tokens use a system font stack.

### 4.3 Not a fit (legal or not, low value for Qt)

- **KDE Breeze.** It already exists as a Qt Quick style:
  [`org.kde.desktop`](https://github.com/KDE/qqc2-desktop-style) and
  [`qqc2-breeze-style`](https://github.com/KDE/qqc2-breeze-style), with
  Kirigami.
- **elementary OS Granite.** The stylesheet and icons are GPL-3.0
  ([stylesheet](https://github.com/elementary/stylesheet),
  [icons](https://github.com/elementary/icons)), it is GTK-only, and the
  audience is small.
- **USWDS.** It is legally clean (public domain, CC0, OFL and Apache parts),
  but it is a US-government website identity built from web-page patterns.
- **Vercel Geist.** There is no open implementation: `@vercel/geistcn` is not
  on public npm, and geist-org/geist-ui is an unrelated archived community
  project. Use the Geist font (OFL) in the shadcn module instead.
- **Uber Base Web.** It is in "Maintenance status" ([README](https://github.com/uber/baseweb)):
  the last GitHub release was v13.0.0 (2023-06-13), and the brand font Uber
  Move is proprietary (unverified).
- **HPE Grommet / HPE Design System.** The code, icons and tokens are
  Apache-2.0, but the brand font Metric has no open license (unverified), and
  it is a niche look.
- **VMware/Broadcom Clarity.** The README says "Clarity Core is no longer
  supported" ([vmware-clarity/core](https://github.com/vmware-clarity/core)),
  only the Angular flavor is active, and Clarity City now lives in an archived
  repo.
- **Chakra UI, Mantine, Naive UI, daisyUI, Flowbite.** These are generic
  kits, not design languages that people ask for by name. Their palettes can
  become presets.
- **MUI and Material 3 Expressive** are not blocked, but they overlap Qt's
  Material style. Revisit Expressive only after the top five.

---

## 5. Suggested roadmap and the cross-cutting work it implies

### 5.1 Order of work

The build order differs from the ranking in section 1, because the cheapest
module should come first to build the shared tooling:

1. **shadcn/ui (S-M).** It builds the generic CSS-variable token importer,
   the React + Tailwind reference harness, a stroke-to-fill SVG icon pipeline
   (Lucide is stroke-based) and OFL font bundling (Geist, Inter). It also
   ships base-color, radius and palette presets (Neutral/Zinc/..., Nord,
   Catppuccin, Radix Colors).
2. **Fluent 2 web (M).** The module with the most user demand. It adds
   shadow-DOM support to the harness (`@fluentui/web-components`), a C++
   brand-ramp generator next to `AntToken`, shipped-TTF icon support and the
   "system font, never bundle" policy.
3. **IBM Carbon (M).** It reuses the web-component harness and the SVG font
   generator, bundles IBM Plex, and has four fixed themes.
4. **SAP Fiori Horizon (M-L).** It introduces the shared density
   infrastructure (Cozy/Compact), an importer for `design-tokens.json`, TTF
   icon fonts and the 72 font. Port the Qt-relevant subset first.
5. **Adobe Spectrum 2 (M-L).** It uses the DTCG-style importer with token
   "sets" (desktop/mobile scale maps to the density infrastructure, plus
   light/dark), and validates metrics with the substitute font.
6. **Later, each M with mostly pipeline reuse:** PatternFly 6, Cloudscape,
   Primer. Add Siemens iX if industrial users ask for it. Add Adwaita as a
   separately licensed (LGPL) module if Linux users ask for it. Material 3
   Expressive comes last (L).

### 5.2 Cross-cutting work

1. **One token pipeline with several front ends** (`tools/tokens/`), all
   producing per-theme QML singletons (fixed themes) or C++ tables (seeded
   themes), with tests against the web values like today's antd tests. It
   needs three readers:
   - **CSS custom properties:** shadcn, Radix, Siemens iX, PatternFly, SAP
     `css_variables.css`, SLDS 2.
   - **DTCG / Style Dictionary JSON**, with alias (`{ref}`) resolution and
     modes/sets: Primer (`$value`/`$type` JSON5), Spectrum (2,724 tokens with
     scale and color sets), SAP `design-tokens.json` (value/type), SLDS 2
     (DTCG-validated) and Cloudscape `design-tokens`.
   - **JS/TS token modules**, exported by a small Node script: Carbon
     `@carbon/themes`, Fluent `@fluentui/tokens`.
2. **Shared color engines in C++:**
   - the existing Ant derivation;
   - the Fluent brand ramp from a key color;
   - Material HCT/dynamic color, by porting
     [material-color-utilities `cpp/`](https://github.com/material-foundation/material-color-utilities)
     (Apache-2.0);
   - OKLCH math for shadcn and Radix presets.

   Put the color-space utilities (sRGB, linear, OKLCH, HCT) in one internal
   library.
3. **A generic icon-font generator.** Generalize
   `tools/ant-icons/gen_ant_icons.py` into SVG → TTF plus a name→codepoint
   JSON, with:
   - multiple sizes (Carbon 16/20/24/32, Octicons 16/24);
   - **stroke-to-outline conversion** for stroke icon sets (Lucide, Tabler);
   - attribution metadata (Font Awesome Free in PatternFly is CC BY 4.0);
   - a logo blocklist (the GitHub marks in Octicons, Font Awesome brands).

   Use the vendor TTFs as-is where they exist: Fluent System Icons, SAP-icons,
   BusinessSuiteInAppSymbols, Material Symbols.
4. **Font policy and fallbacks.**
   - Bundle only OFL or Apache fonts: IBM Plex, 72, Geist, Inter, Red Hat,
     Open Sans, Source Sans 3, Google Sans Flex/Roboto Flex, Adwaita Sans.
   - Never bundle vendor-only fonts: Segoe UI, Adobe Clean, SF, Salesforce
     Sans, GDS Transport, HPE Metric, Atlassian Sans, Uber Move.
   - Give each attached type a font-family fallback list, with the system
     font first where the original uses a system stack (Fluent, Primer, SLDS,
     iX).
   - In the reference harness, inject the substitute font with `@font-face`,
     so measured metrics match what Qt users will actually see.
5. **Reference harness generalization** (from `tools/ant-reference`). It
   needs three modes, all with forced `:hover`/`:active`/`:focus-visible`
   states through the Chrome DevTools Protocol:
   - (a) static HTML/CSS pages: PatternFly, Primer CSS, Bootstrap, SLDS;
   - (b) React apps: shadcn, Cloudscape, Spectrum S2, Fluent React;
   - (c) web components, with computed-style capture that pierces shadow
     roots: UI5, Carbon WC, Fluent WC, Spectrum WC, iX, m3e.
6. **A shared density/scale concept.** SAP Cozy/Compact, Cloudscape
   Comfortable/Compact, iX default/compact, Spectrum desktop/mobile, Carbon
   and Fluent size props, and Qt Material's Dense variant are all the same
   idea. Use one internal enum that each module maps to its own token sets.
7. **Shared behavior for extra components.** Blueprint and Ant already
   implement date pickers, selects with tags, toasts, drawers and table/tree
   delegates. Move the common logic into internal base types
   (`QT_QML_INTERNAL_TYPE`) with per-system skins, so each new module mainly
   pays for visuals. Keep to the project's scope rule: port only the extras
   that are useful in Qt apps, and list what was skipped and why.
8. **Legal hygiene per module:**
   - NOTICE entries, as `NOTICE` does today;
   - shipped OFL texts;
   - CC BY attributions;
   - "not affiliated" disclaimers, and neutral module names where the mark
     is strong (SAP/Fiori, AWS, Siemens, Adobe Spectrum, Microsoft Fluent).
9. **Upstream tracking.** Carbon, Fluent, Cloudscape and UI5 publish weekly
   or monthly. A CI job that watches npm dist-tags and re-runs the reference
   comparison would keep the modules honest.

---

## 6. Sources

All retrieved on 2026-12-09/10. GitHub repository metadata (stars, license
SPDX, archive flag, latest release) came from `https://api.github.com/repos/<owner>/<repo>`.
npm download counts came from `https://api.npmjs.org/downloads/point/last-week/<package>`,
and package metadata from `https://registry.npmjs.org/<package>/latest`.
Package files were read from `https://cdn.jsdelivr.net/npm/<package>@<version>/...`.

**Qt and KDE**
- https://doc.qt.io/qt-6/qtquickcontrols-styles.html (built-in styles, Qt 6.12.1)
- https://doc.qt.io/qt-6/qtquickcontrols-fluentwinui3.html
- https://doc.qt.io/qt-6/qtquickcontrols-material.html
- https://doc.qt.io/qt-6/whatsnew65.html ("The Material style was updated to Material 3")
- https://github.com/KDE/qqc2-desktop-style, https://github.com/KDE/qqc2-breeze-style, https://github.com/KDE/kirigami

**Microsoft Fluent**
- https://github.com/microsoft/fluentui (LICENSE with assets note; packages/tokens/src/types.ts; packages/tokens/src/global/fonts.ts)
- https://aka.ms/fluentui-assets-license, resolving to https://res-1.cdn.office.net/files/fabric/assets/microsoft_fabric_assets_license_agreement_nov_2019.pdf
- https://github.com/microsoft/fluentui-system-icons (MIT; fonts/*.ttf)
- https://github.com/microsoft/Selawik
- https://react.fluentui.dev (Storybook)

**IBM Carbon**
- https://github.com/carbon-design-system/carbon
- https://carbondesignsystem.com/elements/themes/overview/
- https://carbondesignsystem.com/components/overview/
- https://github.com/IBM/plex
- https://www.npmjs.com/package/@carbon/icons, https://www.npmjs.com/package/@carbon/web-components

**shadcn/ui, Radix, Lucide, Geist**
- https://github.com/shadcn-ui/ui, https://ui.shadcn.com/docs/theming
- https://github.com/radix-ui/themes, https://github.com/radix-ui/primitives, https://github.com/radix-ui/colors
- https://github.com/lucide-icons/lucide (LICENSE, ISC)
- https://github.com/vercel/geist-font, https://vercel.com/geist, https://github.com/geist-org/geist-ui
- https://github.com/rsms/inter

**SAP**
- https://github.com/UI5/webcomponents (README; docs/2-advanced/02-RTL-and-compact-mode.md)
- https://ui5.github.io/webcomponents/docs/advanced/configuration/
- https://github.com/SAP/theming-base-content (.reuse/dep5; content/Base/baseLib/sap_horizon/{design-tokens.json,css_variables.css,fonts/})
- https://experience.sap.com/fiori-design-web/explore_category/designer-toolkit (72 font, Apache 2.0)
- https://www.sap.com/design-system/fiori-design-web/v1-120/discover/sap-design-system/sap-fiori

**Adobe Spectrum**
- https://github.com/adobe/react-spectrum, https://github.com/adobe/spectrum-web-components, https://github.com/adobe/spectrum-css (archived)
- https://github.com/adobe/spectrum-design-data (@adobe/spectrum-tokens; dist/json/variables.json)
- https://cdn.jsdelivr.net/npm/@react-spectrum/s2@1.9.0/dist/private/font-faces.css (Typekit-hosted Adobe Clean)
- https://spectrum.adobe.com/page/fonts (Adobe Clean restriction; quoted from the search index, the page returned 404 on 2026-12-10)
- https://github.com/adobe-fonts/source-sans

**Runners-up**
- https://github.com/patternfly/patternfly, https://github.com/patternfly/patternfly-react, https://www.patternfly.org/, https://github.com/RedHatOfficial/RedHatFont
- https://github.com/cloudscape-design/components, https://cloudscape.design/, https://cloudscape.design/foundation/visual-foundation/typography/, https://cloudscape.design/foundation/visual-foundation/content-density/
- https://github.com/primer/react, https://github.com/primer/css, https://github.com/primer/primitives, https://github.com/primer/octicons, https://github.com/github/mona-sans
- https://github.com/siemens/ix, https://github.com/siemens/ix-icons, https://ix.siemens.io/docs/styles/theming/usage-developers, https://community.siemens.com/t/where-can-i-find-siemens-ix-brand-theme/595

**Material**
- https://github.com/material-components/material-web (README: maintenance mode)
- https://github.com/matraic/m3e
- https://github.com/material-foundation/material-color-utilities (cpp/)
- https://github.com/google/fonts/tree/main/ofl/googlesansflex, https://github.com/google/fonts/tree/main/ofl/googlesans
- https://9to5google.com/2025/11/18/google-sans-flex-font-available/ (release date, secondary)
- https://github.com/google/material-design-icons (variablefont/)
- https://github.com/googlefonts/roboto-flex
- https://github.com/mui/material-ui, https://v7.mui.com/joy-ui/getting-started/, https://mui.com/blog/introducing-material-ui-v9/

**Linux desktops**
- https://gitlab.gnome.org/GNOME/libadwaita (mirror https://github.com/GNOME/libadwaita)
- https://github.com/GNOME/adwaita-icon-theme (COPYING), https://github.com/GNOME/adwaita-fonts
- https://github.com/FedoraQt/adwaita-qt, https://github.com/FedoraQt/QGnomePlatform (both archived)
- https://github.com/elementary/granite, https://github.com/elementary/stylesheet, https://github.com/elementary/icons
- https://github.com/pop-os/libcosmic

**JetBrains**
- https://github.com/JetBrains/intellij-community (platform/platform-resources/src/themes/expUI/)
- https://github.com/JetBrains/jewel, https://github.com/JetBrains/ring-ui

**Licenses of blocked or restricted systems**
- Shopify: https://github.com/Shopify/polaris-react-archive (LICENSE.md); npm `@shopify/polaris` deprecation notice
- Atlassian: https://atlassian.design/license; https://atlassian.design/foundations/typography/product-typefaces-and-scale; npm `@atlaskit/icon`, `@atlaskit/tokens` LICENSE (Apache-2.0)
- Elastic: https://github.com/elastic/eui (LICENSE.txt)
- PrimeTek: https://cdn.jsdelivr.net/npm/primevue@5.0.6/LICENSE.md (and the same file in @primeuix/themes@3.1.1, primeicons@8.1.0, primereact@11.2.4); https://primeui.dev/licenses; https://github.com/primefaces/primevue, https://github.com/primefaces/primeuix (archived)
- Tailwind: https://tailwindcss.com/plus/license, https://tailwindcss.com/blog/tailwind-plus
- Workday: npm `@workday/canvas-tokens-web`, `@workday/canvas-system-icons-web` (CC-BY-ND-4.0); https://github.com/Workday/canvas-kit
- Salesforce: https://github.com/salesforce-ux/design-system (README "Licenses"; archived); https://github.com/salesforce-ux/licenses (LICENSE-font.txt, LICENSE-icons-images.txt); npm `@salesforce-ux/design-system` 2.264.3 and `@salesforce-ux/design-tokens` 4.1.0
- Apple: https://developer.apple.com/fonts/, https://developer.apple.com/support/downloads/terms/apple-design-resources/Apple-Design-Resources-License-20230621-English.pdf
- GOV.UK: https://designnotes.blog.gov.uk/2015/03/11/can-i-use-the-gov-uk-fonts, https://design-system.service.gov.uk/styles/typeface, https://github.com/alphagov/govuk-frontend
- USWDS: https://github.com/uswds/uswds (LICENSE.md)
- Clarity: https://github.com/vmware-clarity/core (README), https://github.com/vmware-clarity/ng-clarity (LICENSE), https://github.com/vmware-archive/clarity-city
- Base Web: https://github.com/uber/baseweb (README maintenance status)
- HPE: https://github.com/grommet/grommet, https://github.com/grommet/hpe-design-system; Metric font licensing **(unverified)**

**Other libraries (license and popularity from GitHub/npm)**
- https://github.com/twbs/bootstrap, https://github.com/twbs/icons
- https://github.com/saadeghi/daisyui, https://github.com/themesberg/flowbite, https://github.com/tailwindlabs/tailwindcss, https://github.com/tailwindlabs/heroicons
- https://github.com/chakra-ui/chakra-ui, https://github.com/mantinedev/mantine, https://github.com/tabler/tabler-icons
- https://github.com/element-plus/element-plus, https://github.com/arco-design/arco-design, https://github.com/arco-design/arco-design-vue, https://github.com/DouyinFE/semi-design, https://github.com/Tencent/tdesign, https://github.com/Tencent/tdesign-vue-next, https://github.com/Tencent/tdesign-react, https://github.com/Tencent/tdesign-icons, https://github.com/tusen-ai/naive-ui
- https://github.com/oracle/oraclejet, https://github.com/canonical/vanilla-framework, https://github.com/grafana/grafana (npm `@grafana/ui`), npm `@gitlab/ui` / `@gitlab/svgs`

**Existing Qt/QML look-alikes**
- https://github.com/zhuzichu520/FluentUI, https://github.com/zhuzichu520/FluentUI2, https://github.com/zhuzichu520/PySide6-FluentUI-QML, https://github.com/RinLit-233-shiroko/Rin-UI
- https://github.com/zhiyiYo/PyQt-Fluent-Widgets, https://github.com/Liniyous/ElaWidgetTools, https://github.com/tsujan/Kvantum
- https://github.com/OlivierLDff/Qaterial, https://github.com/lirios/fluid, https://github.com/papyros/qml-material, https://github.com/sudoevolve/EvolveUI
- https://github.com/mengps/HuskarUI, https://github.com/jnchen/QSkin, https://github.com/QtShadcn/qtshadcn, https://github.com/xxmzwf/SWB-QML-UI, https://github.com/JunchongTang/shadcn-qtquick
- https://github.com/StratifyLabs/StratifyQML, https://github.com/brexis/qml-bootstrap
- Searches with no relevant result (GitHub, 2026-12-10): QML ports of Carbon, SAP Fiori/UI5, Spectrum, Primer, PatternFly, Cloudscape, Adwaita.

---

## Appendix: raw metrics

### A1. GitHub repositories (GitHub REST API via `gh api`, retrieved 2026-12-10)

| Repository | Stars | License (GitHub-detected SPDX) | Last push | Archived | Latest release (tag @ date) |
|---|---:|---|---|---|---|
| [palantir/blueprint](https://github.com/palantir/blueprint) | 22,274 | Apache-2.0 | 2026-12-09 | no | @blueprintjs/datetime2@3.3.6 @ 2026-12-04 |
| [ant-design/ant-design](https://github.com/ant-design/ant-design) | 100,534 | MIT | 2026-12-09 | no | 6.7.3 @ 2026-12-07 |
| [carbon-design-system/carbon](https://github.com/carbon-design-system/carbon) | 9,681 | Apache-2.0 | 2026-12-09 | no | v11.122.1 @ 2026-12-03 |
| [IBM/plex](https://github.com/IBM/plex) | 11,836 | OFL-1.1 | 2026-12-03 | no | @ibm/plex-sans@1.3.6 @ 2026-11-18 |
| [microsoft/fluentui](https://github.com/microsoft/fluentui) | 20,460 | NOASSERTION | 2026-12-09 | no | @fluentui/web-components_v3.2.2 @ 2026-11-25 |
| [microsoft/fluentui-system-icons](https://github.com/microsoft/fluentui-system-icons) | 11,036 | MIT | 2026-12-09 | no | tag react-icons-svg-sprite-subsetting-webpack-plugin@0.0.9 |
| [microsoft/Selawik](https://github.com/microsoft/Selawik) | 214 | OFL-1.1 | 2023-06-05 | no | 1.01 @ 2015-12-08 |
| [microsoft/fluentui-token-pipeline](https://github.com/microsoft/fluentui-token-pipeline) | 43 | NOASSERTION | 2024-06-18 | yes | build-demo @ 2020-05-20 (pre) |
| [material-components/material-web](https://github.com/material-components/material-web) | 11,524 | Apache-2.0 | 2026-12-08 | no | v2.5.0 @ 2026-07-15 |
| [material-components/material-components-android](https://github.com/material-components/material-components-android) | 17,500 | Apache-2.0 | 2026-12-07 | no | 1.14.0 @ 2026-05-13 |
| [google/material-design-icons](https://github.com/google/material-design-icons) | 54,467 | Apache-2.0 | 2026-10-23 | no | 4.0.0 @ 2020-08-31 |
| [material-foundation/material-color-utilities](https://github.com/material-foundation/material-color-utilities) | 2,322 | Apache-2.0 | 2026-12-01 | no |  |
| [googlefonts/roboto-flex](https://github.com/googlefonts/roboto-flex) | 531 | OFL-1.1 | 2026-11-10 | no | 3.200 @ 2023-06-30 |
| [primer/react](https://github.com/primer/react) | 3,950 | MIT | 2026-12-09 | no | @primer/react@38.48.0 @ 2026-12-01 |
| [primer/css](https://github.com/primer/css) | 13,069 | MIT | 2026-12-09 | no | v22.3.0 @ 2026-06-17 |
| [primer/primitives](https://github.com/primer/primitives) | 425 | MIT | 2026-12-07 | no | @primer/primitives@11.10.1 @ 2026-12-07 |
| [primer/octicons](https://github.com/primer/octicons) | 8,796 | MIT | 2026-12-09 | no | @primer/octicons-react@19.43.1 @ 2026-12-09 |
| [github/mona-sans](https://github.com/github/mona-sans) | 4,218 | OFL-1.1 | 2026-11-13 | no | v2.0.27 @ 2026-05-19 |
| [Shopify/polaris-react-archive](https://github.com/Shopify/polaris-react-archive) | 6,143 | NOASSERTION | 2026-09-11 | yes | @shopify/polaris@13.9.5 @ 2025-03-26 |
| [salesforce-ux/design-system](https://github.com/salesforce-ux/design-system) | 3,700 | NOASSERTION | 2026-06-02 | yes | v2.27.2 @ 2025-07-10 |
| [adobe/react-spectrum](https://github.com/adobe/react-spectrum) | 16,122 | Apache-2.0 | 2026-12-09 | no | react-aria-components@1.23.0 @ 2026-12-02 |
| [adobe/spectrum-web-components](https://github.com/adobe/spectrum-web-components) | 1,585 | Apache-2.0 | 2026-12-09 | no | gen1-1.12.6 @ 2026-11-10 |
| [adobe/spectrum-css](https://github.com/adobe/spectrum-css) | 1,294 | Apache-2.0 | 2026-10-13 | yes | @spectrum-css/typography@8.2.0 @ 2025-09-15 |
| [adobe/spectrum-tokens](https://github.com/adobe/spectrum-tokens) | 0 | Apache-2.0 | 2026-03-01 | no |  |
| [adobe/spectrum-design-data](https://github.com/adobe/spectrum-design-data) | 163 | Apache-2.0 | 2026-12-09 | no | design-data-cli@0.63.23 @ 2026-12-09 |
| [adobe-fonts/source-sans](https://github.com/adobe-fonts/source-sans) | 3,788 | OFL-1.1 | 2025-10-28 | no | 3.052R @ 2023-04-04 |
| [UI5/webcomponents](https://github.com/UI5/webcomponents) | 1,803 | Apache-2.0 | 2026-12-09 | no | v2.29.0 @ 2026-11-18 |
| [UI5/webcomponents-react](https://github.com/UI5/webcomponents-react) | 545 | Apache-2.0 | 2026-12-09 | no | v2.29.0 @ 2026-11-18 |
| [UI5/openui5](https://github.com/UI5/openui5) | 3,333 | Apache-2.0 | 2026-11-18 | no | 1.71.82 @ 2026-11-17 |
| [SAP/theming-base-content](https://github.com/SAP/theming-base-content) | 69 | Apache-2.0 | 2026-10-28 | no | 11.36.6 @ 2026-10-28 |
| [SAP/fundamental-styles](https://github.com/SAP/fundamental-styles) | 284 | Apache-2.0 | 2026-12-09 | no | v0.42.3 @ 2026-12-04 |
| [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | 130,364 | MIT | 2026-12-08 | no | shadcn@4.24.1 @ 2026-12-04 |
| [radix-ui/themes](https://github.com/radix-ui/themes) | 8,916 | MIT | 2026-04-11 | no | 3.3.0 @ 2026-01-31 |
| [radix-ui/primitives](https://github.com/radix-ui/primitives) | 19,832 | MIT | 2026-12-09 | no | tag 1.6.7 |
| [radix-ui/colors](https://github.com/radix-ui/colors) | 1,771 | MIT | 2025-12-17 | no |  |
| [radix-ui/icons](https://github.com/radix-ui/icons) | 2,716 | MIT | 2026-04-02 | no | @radix-ui/react-icons@1.0.3 @ 2021-04-13 |
| [lucide-icons/lucide](https://github.com/lucide-icons/lucide) | 26,411 | NOASSERTION | 2026-12-09 | no | 1.89.0 @ 2026-12-08 |
| [chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui) | 40,790 | MIT | 2026-12-09 | no | @chakra-ui/panda-preset@3.38.0 @ 2026-11-03 |
| [mantinedev/mantine](https://github.com/mantinedev/mantine) | 32,095 | MIT | 2026-12-09 | no | 9.9.0 @ 2026-12-04 |
| [tabler/tabler-icons](https://github.com/tabler/tabler-icons) | 22,990 | MIT | 2026-12-09 | no | v3.56.0 @ 2026-12-07 |
| [mui/material-ui](https://github.com/mui/material-ui) | 99,471 | MIT | 2026-12-09 | no | v9.6.0 @ 2026-11-23 |
| [twbs/bootstrap](https://github.com/twbs/bootstrap) | 175,177 | MIT | 2026-12-09 | no | v5.3.9 @ 2026-11-11 |
| [twbs/icons](https://github.com/twbs/icons) | 8,198 | MIT | 2026-12-07 | no | v1.13.2 @ 2026-10-08 |
| [saadeghi/daisyui](https://github.com/saadeghi/daisyui) | 43,149 | MIT | 2026-11-26 | no | v5.8.3 @ 2026-11-26 |
| [themesberg/flowbite](https://github.com/themesberg/flowbite) | 9,411 | MIT | 2026-12-05 | no | v5.0.0 @ 2026-12-05 |
| [tailwindlabs/tailwindcss](https://github.com/tailwindlabs/tailwindcss) | 99,240 | MIT | 2026-12-09 | no | v4.3.5 @ 2026-11-06 |
| [tailwindlabs/heroicons](https://github.com/tailwindlabs/heroicons) | 23,934 | MIT | 2026-05-12 | no | v2.2.0 @ 2024-11-18 |
| [element-plus/element-plus](https://github.com/element-plus/element-plus) | 27,902 | MIT | 2026-12-09 | no | 2.14.9 @ 2026-11-27 |
| [arco-design/arco-design](https://github.com/arco-design/arco-design) | 5,786 | MIT | 2026-11-26 | no | 2.66.19 @ 2026-11-26 |
| [arco-design/arco-design-vue](https://github.com/arco-design/arco-design-vue) | 3,127 | MIT | 2026-12-09 | no | 2.59.0 @ 2026-10-20 |
| [DouyinFE/semi-design](https://github.com/DouyinFE/semi-design) | 10,518 | NOASSERTION | 2026-11-24 | no | v2.88.2 @ 2025-11-18 |
| [Tencent/tdesign](https://github.com/Tencent/tdesign) | 4,151 | MIT | 2026-12-08 | no | v2026.12.7 @ 2026-12-08 |
| [Tencent/tdesign-vue-next](https://github.com/Tencent/tdesign-vue-next) | 2,212 | MIT | 2026-12-09 | no | tdesign-vue-next@1.21.1 @ 2026-12-08 |
| [Tencent/tdesign-react](https://github.com/Tencent/tdesign-react) | 983 | MIT | 2026-12-09 | no | @tdesign-react/chat@1.2.0 @ 2026-11-30 |
| [Tencent/tdesign-icons](https://github.com/Tencent/tdesign-icons) | 102 | MIT | 2026-12-04 | no | tdesign-icons-web-components@0.3.10 @ 2026-11-02 |
| [tusen-ai/naive-ui](https://github.com/tusen-ai/naive-ui) | 18,637 | MIT | 2026-11-14 | no | tag v2.45.3 |
| [primefaces/primevue](https://github.com/primefaces/primevue) | 14,454 | MIT | 2026-12-03 | no | 4.5.5 @ 2026-04-08 |
| [primefaces/primereact](https://github.com/primefaces/primereact) | 8,311 | MIT | 2026-12-03 | no | 10.9.9 @ 2026-08-27 |
| [primefaces/primeuix](https://github.com/primefaces/primeuix) | 93 | MIT | 2026-06-28 | yes | 0.6.0 @ 2025-06-18 |
| [primefaces/primeicons](https://github.com/primefaces/primeicons) | 328 | MIT | 2026-06-28 | yes | 7.0.0 @ 2024-03-29 |
| [GNOME/libadwaita](https://github.com/GNOME/libadwaita) | 123 | LGPL-2.1 | 2026-12-09 | no | tag 1.10.0 |
| [KDE/breeze](https://github.com/KDE/breeze) | 337 | None | 2026-12-09 | no | tag v6.8.4 |
| [KDE/qqc2-desktop-style](https://github.com/KDE/qqc2-desktop-style) | 87 | None | 2026-12-09 | no | tag v6.33.0-rc1 |
| [KDE/qqc2-breeze-style](https://github.com/KDE/qqc2-breeze-style) | 14 | None | 2026-12-03 | no | tag v6.8.4 |
| [KDE/kirigami](https://github.com/KDE/kirigami) | 330 | None | 2026-12-09 | no | tag v6.33.0-rc1 |
| [KDE/breeze-icons](https://github.com/KDE/breeze-icons) | 284 | LGPL-2.1 | 2026-12-09 | no | tag v6.33.0-rc1 |
| [elementary/granite](https://github.com/elementary/granite) | 337 | LGPL-3.0 | 2026-12-04 | no | 7.8.1 @ 2026-03-17 |
| [elementary/stylesheet](https://github.com/elementary/stylesheet) | 318 | GPL-3.0 | 2026-11-15 | no | 8.2.2 @ 2025-12-02 |
| [elementary/icons](https://github.com/elementary/icons) | 605 | GPL-3.0 | 2026-11-22 | no | 9.0.0 @ 2026-08-23 |
| [uber/baseweb](https://github.com/uber/baseweb) | 9,043 | MIT | 2026-09-25 | no | v13.0.0 @ 2023-06-13 |
| [grommet/grommet](https://github.com/grommet/grommet) | 8,351 | Apache-2.0 | 2026-12-09 | no | v2.59.0 @ 2026-11-24 |
| [grommet/hpe-design-system](https://github.com/grommet/hpe-design-system) | 67 | Apache-2.0 | 2026-12-09 | no | hpe-design-tokens@2.5.0 @ 2026-11-20 |
| [grommet/grommet-icons](https://github.com/grommet/grommet-icons) | 344 | Apache-2.0 | 2026-10-23 | no | v4.14.0 @ 2025-07-08 |
| [vmware-clarity/ng-clarity](https://github.com/vmware-clarity/ng-clarity) | 436 | NOASSERTION | 2026-12-09 | no | v18.5.1 @ 2026-11-13 |
| [vmware-clarity/core](https://github.com/vmware-clarity/core) | 184 | MIT | 2026-02-02 | yes | v6.17.0 @ 2026-02-02 |
| [vmware-archive/clarity-city](https://github.com/vmware-archive/clarity-city) | 123 | NOASSERTION | 2020-11-11 | yes | v1.0.0 @ 2020-07-23 |
| [elastic/eui](https://github.com/elastic/eui) | 6,387 | NOASSERTION | 2026-12-09 | no | v124.0.0 @ 2026-12-01 |
| [alphagov/govuk-frontend](https://github.com/alphagov/govuk-frontend) | 1,486 | MIT | 2026-12-09 | no | v6.6.0 @ 2026-10-15 |
| [uswds/uswds](https://github.com/uswds/uswds) | 7,259 | NOASSERTION | 2026-12-09 | no | v3.14.0 @ 2026-08-18 |
| [vercel/geist-font](https://github.com/vercel/geist-font) | 3,826 | OFL-1.1 | 2026-11-06 | no | v1.9.2 @ 2026-11-06 |
| [geist-org/geist-ui](https://github.com/geist-org/geist-ui) | 4,540 | MIT | 2026-06-01 | yes | v2.3.8 @ 2022-03-22 |
| [patternfly/patternfly](https://github.com/patternfly/patternfly) | 825 | MIT | 2026-12-09 | no | v6.7.0 @ 2026-10-15 |
| [patternfly/patternfly-react](https://github.com/patternfly/patternfly-react) | 859 | MIT | 2026-12-09 | no | v6.7.0 @ 2026-10-15 |
| [RedHatOfficial/RedHatFont](https://github.com/RedHatOfficial/RedHatFont) | 630 | OFL-1.1 | 2026-04-28 | no | 5.0.0 @ 2025-03-06 |
| [cloudscape-design/components](https://github.com/cloudscape-design/components) | 2,701 | Apache-2.0 | 2026-12-09 | no | 3.0.1436 @ 2026-12-08 |
| [siemens/ix](https://github.com/siemens/ix) | 403 | MIT | 2026-12-09 | no | @siemens/ix-react@6.1.0 @ 2026-12-08 |
| [siemens/ix-icons](https://github.com/siemens/ix-icons) | 52 | MIT | 2026-12-04 | no | v4.0.1 @ 2026-12-04 |
| [JetBrains/ring-ui](https://github.com/JetBrains/ring-ui) | 3,797 | Apache-2.0 | 2026-12-08 | no | tag v8.0.0-beta.17 |
| [JetBrains/jewel](https://github.com/JetBrains/jewel) | 859 | Apache-2.0 | 2025-04-02 | yes | v0.27.0 @ 2024-11-27 (pre) |
| [grafana/grafana](https://github.com/grafana/grafana) | 78,571 | AGPL-3.0 | 2026-12-09 | no | v13.4.0 @ 2026-12-08 |
| [Workday/canvas-kit](https://github.com/Workday/canvas-kit) | 372 | Apache-2.0 | 2026-12-08 | no | v16.2.28 @ 2026-12-07 |
| [oracle/oraclejet](https://github.com/oracle/oraclejet) | 542 | NOASSERTION | 2026-11-17 | no | 21.1.0 @ 2026-11-17 |
| [canonical/vanilla-framework](https://github.com/canonical/vanilla-framework) | 997 | LGPL-3.0 | 2026-12-09 | no | v4.62.4 @ 2026-12-08 |
| [pop-os/libcosmic](https://github.com/pop-os/libcosmic) | 978 | MPL-2.0 | 2026-12-09 | no | tag v0.12 |
| [rsms/inter](https://github.com/rsms/inter) | 20,168 | OFL-1.1 | 2024-11-19 | no | v4.1 @ 2024-11-16 |
| [zhuzichu520/FluentUI](https://github.com/zhuzichu520/FluentUI) | 4,607 | MIT | 2026-04-07 | no | 1.7.7 @ 2024-07-10 |
| [mengps/HuskarUI](https://github.com/mengps/HuskarUI) | 616 | MIT | 2026-12-07 | no | v0.7.0.1-beta @ 2026-10-17 |
| [OlivierLDff/Qaterial](https://github.com/OlivierLDff/Qaterial) | 362 | MIT | 2026-12-08 | no | v1.5.4 @ 2026-12-08 |
| [lirios/fluid](https://github.com/lirios/fluid) | 892 | NOASSERTION | 2026-12-08 | no | v1.3.0 @ 2023-11-10 |
| [FedoraQt/adwaita-qt](https://github.com/FedoraQt/adwaita-qt) | 554 | NOASSERTION | 2023-11-08 | yes | 1.4.2 @ 2022-09-20 |
| [FedoraQt/QGnomePlatform](https://github.com/FedoraQt/QGnomePlatform) | 271 | LGPL-2.1 | 2023-08-11 | yes | 0.9.2 @ 2023-08-11 |
| [zhiyiYo/PyQt-Fluent-Widgets](https://github.com/zhiyiYo/PyQt-Fluent-Widgets) | 8,190 | GPL-3.0 | 2026-11-01 | no | v1.7.0 @ 2024-10-20 |
| [Liniyous/ElaWidgetTools](https://github.com/Liniyous/ElaWidgetTools) | 2,535 | MIT | 2026-11-19 | no |  |
| [tsujan/Kvantum](https://github.com/tsujan/Kvantum) | 2,062 | None | 2026-11-30 | no | V1.1.9 @ 2026-11-08 |
| [material-components/material-components-web](https://github.com/material-components/material-components-web) | 17,023 | MIT | 2025-01-13 | yes | v14.0.0 @ 2022-04-28 |
| [matraic/m3e](https://github.com/matraic/m3e) | 359 | MIT | 2026-12-09 | no | v2.14.1 @ 2026-12-06 |
| [Shopify/polaris-viz](https://github.com/Shopify/polaris-viz) | 365 | NOASSERTION | 2025-06-05 | yes | tag working-version |

### A2. npm packages (api.npmjs.org last-week downloads for 2026-12-02..2026-12-08; registry.npmjs.org metadata)

| Package | Weekly downloads | Latest version | Registry last modified | Deprecated? |
|---|---:|---|---|---|
| [@blueprintjs/core](https://www.npmjs.com/package/@blueprintjs/core) | 423,833 | 6.24.0 | 2026-12-04 | no |
| [antd](https://www.npmjs.com/package/antd) | 5,810,240 | 6.7.3 | 2026-12-07 | no |
| [@carbon/react](https://www.npmjs.com/package/@carbon/react) | 209,129 | 1.122.1 | 2026-12-09 | no |
| [@carbon/styles](https://www.npmjs.com/package/@carbon/styles) | 240,224 | 1.121.0 | 2026-12-09 | no |
| [@carbon/web-components](https://www.npmjs.com/package/@carbon/web-components) | 41,478 | 2.69.0 | 2026-12-09 | no |
| [@carbon/icons](https://www.npmjs.com/package/@carbon/icons) | 135,213 | 11.93.0 | 2026-12-08 | no |
| [@carbon/themes](https://www.npmjs.com/package/@carbon/themes) | 252,566 | 11.87.0 | 2026-12-09 | no |
| [carbon-components](https://www.npmjs.com/package/carbon-components) | 118,323 | 10.58.15 | 2026-08-21 | yes: This package is no longer supported. More info at https://carbondesignsystem.com/deprecati |
| [@ibm/plex](https://www.npmjs.com/package/@ibm/plex) | 559,221 | 6.4.1 | 2026-08-21 | no |
| [@ibm/plex-sans](https://www.npmjs.com/package/@ibm/plex-sans) | 266,145 | 2.0.0 | 2026-11-18 | no |
| [@fluentui/react-components](https://www.npmjs.com/package/@fluentui/react-components) | 730,363 | 9.75.3 | 2026-12-09 | no |
| [@fluentui/web-components](https://www.npmjs.com/package/@fluentui/web-components) | 69,435 | 3.2.6 | 2026-12-09 | no |
| [@fluentui/react](https://www.npmjs.com/package/@fluentui/react) | 663,550 | 8.125.11 | 2026-11-25 | no |
| [@fluentui/react-icons](https://www.npmjs.com/package/@fluentui/react-icons) | 994,847 | 2.0.348 | 2026-12-09 | no |
| [@fluentui/tokens](https://www.npmjs.com/package/@fluentui/tokens) | 782,710 | 1.0.0-alpha.25 | 2026-12-09 | no |
| [@material/web](https://www.npmjs.com/package/@material/web) | 158,946 | 2.5.0 | 2026-12-09 | no |
| [@material/material-color-utilities](https://www.npmjs.com/package/@material/material-color-utilities) | 973,183 | 0.4.0 | 2026-01-21 | no |
| [@m3e/web](https://www.npmjs.com/package/@m3e/web) | 9,884 | 2.14.1 | 2026-12-06 | no |
| [@mui/material](https://www.npmjs.com/package/@mui/material) | 16,120,259 | 9.6.0 | 2026-11-23 | no |
| [@mui/joy](https://www.npmjs.com/package/@mui/joy) | 188,025 | 5.0.0-beta.52 | 2026-07-15 | no |
| [@mui/icons-material](https://www.npmjs.com/package/@mui/icons-material) | 11,387,995 | 9.6.0 | 2026-11-23 | no |
| [@primer/react](https://www.npmjs.com/package/@primer/react) | 84,183 | 38.48.0 | 2026-12-09 | no |
| [@primer/css](https://www.npmjs.com/package/@primer/css) | 86,636 | 22.3.3 | 2026-12-09 | no |
| [@primer/primitives](https://www.npmjs.com/package/@primer/primitives) | 160,604 | 11.10.1 | 2026-12-07 | no |
| [@primer/octicons](https://www.npmjs.com/package/@primer/octicons) | 590,761 | 19.43.0 | 2026-11-24 | no |
| [@primer/view-components](https://www.npmjs.com/package/@primer/view-components) | 45,163 | 0.54.0 | 2026-12-09 | no |
| [@shopify/polaris](https://www.npmjs.com/package/@shopify/polaris) | 479,648 | 13.9.5 | 2026-11-18 | yes: Polaris React is deprecated and no longer maintained. For building Shopify admin experienc |
| [@shopify/polaris-icons](https://www.npmjs.com/package/@shopify/polaris-icons) | 602,374 | 9.3.1 | 2026-11-18 | no |
| [@shopify/polaris-tokens](https://www.npmjs.com/package/@shopify/polaris-tokens) | 478,278 | 9.4.2 | 2026-11-18 | no |
| [@atlaskit/button](https://www.npmjs.com/package/@atlaskit/button) | 295,286 | 25.8.6 | 2026-12-02 | no |
| [@atlaskit/tokens](https://www.npmjs.com/package/@atlaskit/tokens) | 2,977,902 | 20.15.0 | 2026-11-25 | no |
| [@atlaskit/icon](https://www.npmjs.com/package/@atlaskit/icon) | 527,614 | 38.3.0 | 2026-11-30 | no |
| [@atlaskit/primitives](https://www.npmjs.com/package/@atlaskit/primitives) | 480,623 | 23.0.0 | 2026-12-02 | no |
| [@atlaskit/css-reset](https://www.npmjs.com/package/@atlaskit/css-reset) | 40,964 | 8.4.10 | 2026-11-18 | no |
| [@salesforce-ux/design-system](https://www.npmjs.com/package/@salesforce-ux/design-system) | 73,063 | 2.264.3 | 2026-10-29 | no |
| [@salesforce/design-system-react](https://www.npmjs.com/package/@salesforce/design-system-react) | 29,365 | 0.10.66 | 2026-12-05 | no |
| [@adobe/react-spectrum](https://www.npmjs.com/package/@adobe/react-spectrum) | 2,353,009 | 3.47.8 | 2026-12-02 | no |
| [@react-spectrum/s2](https://www.npmjs.com/package/@react-spectrum/s2) | 42,845 | 1.9.0 | 2026-12-02 | no |
| [@spectrum-web-components/bundle](https://www.npmjs.com/package/@spectrum-web-components/bundle) | 2,294 | 1.12.6 | 2026-11-09 | no |
| [@spectrum-web-components/button](https://www.npmjs.com/package/@spectrum-web-components/button) | 125,905 | 1.12.6 | 2026-11-09 | no |
| [@spectrum-css/tokens](https://www.npmjs.com/package/@spectrum-css/tokens) | 19,122 | 16.0.2 | 2025-10-30 | no |
| [@adobe/spectrum-tokens](https://www.npmjs.com/package/@adobe/spectrum-tokens) | 12,098 | 15.9.1 | 2026-11-22 | no |
| [@adobe/spectrum-design-data](https://www.npmjs.com/package/@adobe/spectrum-design-data) | 3,220 | 4.22.0 | 2026-12-09 | no |
| [@ui5/webcomponents](https://www.npmjs.com/package/@ui5/webcomponents) | 75,820 | 2.29.0 | 2026-11-26 | no |
| [@ui5/webcomponents-react](https://www.npmjs.com/package/@ui5/webcomponents-react) | 37,376 | 2.29.0 | 2026-11-18 | no |
| [@ui5/webcomponents-icons](https://www.npmjs.com/package/@ui5/webcomponents-icons) | 76,228 | 2.29.0 | 2026-11-26 | no |
| [@sap-theming/theming-base-content](https://www.npmjs.com/package/@sap-theming/theming-base-content) | 94,815 | 11.36.5 | 2026-08-04 | no |
| [@fundamental-styles/fn](https://www.npmjs.com/package/@fundamental-styles/fn) | 1,251 | 0.26.5 | 2026-05-27 | no |
| [@openui5/sap.m](https://www.npmjs.com/package/@openui5/sap.m) | 59,219 | 1.154.0 | 2026-11-17 | no |
| [shadcn](https://www.npmjs.com/package/shadcn) | 18,925,683 | 4.24.1 | 2026-12-04 | no |
| [@radix-ui/themes](https://www.npmjs.com/package/@radix-ui/themes) | 1,590,714 | 3.3.0 | 2026-01-31 | no |
| [@radix-ui/react-dialog](https://www.npmjs.com/package/@radix-ui/react-dialog) | 104,581,005 | 1.3.4 | 2026-12-09 | no |
| [@radix-ui/colors](https://www.npmjs.com/package/@radix-ui/colors) | 5,205,866 | 3.0.0 | 2025-12-24 | no |
| [lucide-react](https://www.npmjs.com/package/lucide-react) | 150,053,755 | 1.89.0 | 2026-12-08 | no |
| [@base-ui/react](https://www.npmjs.com/package/@base-ui/react) | 34,156,325 | 1.9.0 | 2026-10-09 | no |
| [@base-ui-components/react](https://www.npmjs.com/package/@base-ui-components/react) | 693,887 | 1.0.0-rc.0 | 2026-07-15 | yes: Package was renamed to @base-ui/react |
| [@chakra-ui/react](https://www.npmjs.com/package/@chakra-ui/react) | 2,502,305 | 3.38.0 | 2026-11-03 | no |
| [@mantine/core](https://www.npmjs.com/package/@mantine/core) | 4,248,215 | 9.9.0 | 2026-12-04 | no |
| [@tabler/icons-react](https://www.npmjs.com/package/@tabler/icons-react) | 5,804,161 | 3.56.0 | 2026-12-07 | no |
| [bootstrap](https://www.npmjs.com/package/bootstrap) | 8,540,603 | 5.3.9 | 2026-11-23 | no |
| [bootstrap-icons](https://www.npmjs.com/package/bootstrap-icons) | 1,201,407 | 1.13.2 | 2026-10-08 | no |
| [react-bootstrap](https://www.npmjs.com/package/react-bootstrap) | 1,778,361 | 2.10.10 | 2026-11-19 | no |
| [daisyui](https://www.npmjs.com/package/daisyui) | 1,542,635 | 5.8.3 | 2026-11-26 | no |
| [flowbite](https://www.npmjs.com/package/flowbite) | 904,884 | 5.0.0 | 2026-12-05 | no |
| [tailwindcss](https://www.npmjs.com/package/tailwindcss) | 198,441,129 | 4.3.5 | 2026-12-09 | no |
| [@headlessui/react](https://www.npmjs.com/package/@headlessui/react) | 10,460,782 | 2.2.10 | 2026-04-13 | no |
| [@heroicons/react](https://www.npmjs.com/package/@heroicons/react) | 6,344,094 | 2.2.0 | 2026-05-12 | no |
| [element-plus](https://www.npmjs.com/package/element-plus) | 1,008,960 | 2.14.9 | 2026-11-27 | no |
| [@arco-design/web-react](https://www.npmjs.com/package/@arco-design/web-react) | 86,926 | 2.66.19 | 2026-11-26 | no |
| [@arco-design/web-vue](https://www.npmjs.com/package/@arco-design/web-vue) | 32,980 | 2.59.0 | 2026-10-20 | no |
| [@douyinfe/semi-ui](https://www.npmjs.com/package/@douyinfe/semi-ui) | 38,335 | 2.105.2 | 2026-11-24 | no |
| [tdesign-vue-next](https://www.npmjs.com/package/tdesign-vue-next) | 57,089 | 1.21.1 | 2026-12-08 | no |
| [tdesign-react](https://www.npmjs.com/package/tdesign-react) | 40,543 | 1.19.0 | 2026-11-26 | no |
| [naive-ui](https://www.npmjs.com/package/naive-ui) | 248,206 | 2.45.3 | 2026-08-27 | no |
| [primevue](https://www.npmjs.com/package/primevue) | 1,181,676 | 5.0.6 | 2026-11-27 | no |
| [primereact](https://www.npmjs.com/package/primereact) | 456,314 | 11.2.4 | 2026-11-27 | no |
| [@primeuix/themes](https://www.npmjs.com/package/@primeuix/themes) | 1,273,252 | 3.1.1 | 2026-11-11 | no |
| [@primevue/themes](https://www.npmjs.com/package/@primevue/themes) | 238,285 | 4.5.4 | 2026-08-04 | yes: Deprecated. This package is no longer maintained. Please migrate to @primeuix/themes: http |
| [primeicons](https://www.npmjs.com/package/primeicons) | 1,723,165 | 8.1.0 | 2026-11-30 | no |
| [baseui](https://www.npmjs.com/package/baseui) | 107,458 | 18.2.0 | 2026-09-04 | no |
| [grommet](https://www.npmjs.com/package/grommet) | 58,066 | 2.59.0 | 2026-11-24 | no |
| [grommet-theme-hpe](https://www.npmjs.com/package/grommet-theme-hpe) | 16,683 | 8.3.2 | 2026-12-02 | no |
| [grommet-icons](https://www.npmjs.com/package/grommet-icons) | 48,892 | 4.14.0 | 2026-09-09 | no |
| [hpe-design-tokens](https://www.npmjs.com/package/hpe-design-tokens) | 13,145 | 2.5.0 | 2026-12-08 | no |
| [@hpe-design/tokens](https://www.npmjs.com/package/@hpe-design/tokens) | n/a | None | None | no |
| [@clr/angular](https://www.npmjs.com/package/@clr/angular) | 50,962 | 18.5.1 | 2026-11-13 | no |
| [@cds/core](https://www.npmjs.com/package/@cds/core) | 34,307 | 6.17.0 | 2026-02-18 | no |
| [@clr/ui](https://www.npmjs.com/package/@clr/ui) | 36,996 | 18.5.1 | 2026-11-13 | no |
| [@elastic/eui](https://www.npmjs.com/package/@elastic/eui) | 224,192 | 124.0.0 | 2026-12-09 | no |
| [govuk-frontend](https://www.npmjs.com/package/govuk-frontend) | 311,022 | 6.6.0 | 2026-10-15 | no |
| [@uswds/uswds](https://www.npmjs.com/package/@uswds/uswds) | 87,626 | 3.14.0 | 2026-08-18 | no |
| [geist](https://www.npmjs.com/package/geist) | 4,041,877 | 1.9.2 | 2026-11-06 | no |
| [@geist-ui/core](https://www.npmjs.com/package/@geist-ui/core) | 32,831 | 2.3.8 | 2022-04-05 | no |
| [@patternfly/react-core](https://www.npmjs.com/package/@patternfly/react-core) | 236,949 | 6.7.0 | 2026-12-07 | no |
| [@patternfly/patternfly](https://www.npmjs.com/package/@patternfly/patternfly) | 149,436 | 6.7.0 | 2026-12-08 | no |
| [@patternfly/react-tokens](https://www.npmjs.com/package/@patternfly/react-tokens) | 189,264 | 6.7.0 | 2026-12-01 | no |
| [@patternfly/react-icons](https://www.npmjs.com/package/@patternfly/react-icons) | 212,024 | 6.7.0 | 2026-12-01 | no |
| [@cloudscape-design/components](https://www.npmjs.com/package/@cloudscape-design/components) | 228,290 | 3.0.1436 | 2026-12-08 | no |
| [@cloudscape-design/design-tokens](https://www.npmjs.com/package/@cloudscape-design/design-tokens) | 106,785 | 3.0.120 | 2026-11-25 | no |
| [@cloudscape-design/global-styles](https://www.npmjs.com/package/@cloudscape-design/global-styles) | 171,106 | 1.0.73 | 2026-12-08 | no |
| [@siemens/ix](https://www.npmjs.com/package/@siemens/ix) | 35,270 | 6.1.0 | 2026-12-08 | no |
| [@siemens/ix-react](https://www.npmjs.com/package/@siemens/ix-react) | 16,594 | 6.1.0 | 2026-12-08 | no |
| [@siemens/ix-icons](https://www.npmjs.com/package/@siemens/ix-icons) | 34,251 | 4.0.1 | 2026-12-04 | no |
| [@jetbrains/ring-ui](https://www.npmjs.com/package/@jetbrains/ring-ui) | 28,584 | 7.0.137 | 2026-12-08 | no |
| [@jetbrains/ring-ui-built](https://www.npmjs.com/package/@jetbrains/ring-ui-built) | 48,023 | 7.0.137 | 2026-12-08 | no |
| [@gitlab/ui](https://www.npmjs.com/package/@gitlab/ui) | 137,872 | 145.0.0 | 2026-12-07 | no |
| [@gitlab/svgs](https://www.npmjs.com/package/@gitlab/svgs) | 95,708 | 3.175.0 | 2026-11-20 | no |
| [@grafana/ui](https://www.npmjs.com/package/@grafana/ui) | 188,521 | 13.4.0 | 2026-12-08 | no |
| [@workday/canvas-kit-react](https://www.npmjs.com/package/@workday/canvas-kit-react) | 14,415 | 16.2.28 | 2026-12-07 | no |
| [@workday/canvas-tokens-web](https://www.npmjs.com/package/@workday/canvas-tokens-web) | 3,176 | 5.2.0 | 2026-12-09 | no |
| [@oracle/oraclejet](https://www.npmjs.com/package/@oracle/oraclejet) | 6,717 | 21.1.0 | 2026-12-09 | no |
| [vanilla-framework](https://www.npmjs.com/package/vanilla-framework) | 27,013 | 4.62.4 | 2026-12-08 | no |
| [@salesforce/sds-styling-hooks](https://www.npmjs.com/package/@salesforce/sds-styling-hooks) | n/a | None | None | no |
| [@salesforce-ux/sds-styling-hooks](https://www.npmjs.com/package/@salesforce-ux/sds-styling-hooks) | 3,011 | 1.1.0-alpha.4 | 2026-06-01 | yes: This package is no longer maintained. Please use @salesforce-ux/design-tokens v4.0.0 inste |
| [@shopify/polaris-types](https://www.npmjs.com/package/@shopify/polaris-types) | 465,596 | 2.0.0 | 2026-12-09 | no |
| [@shopify/app-bridge-ui-types](https://www.npmjs.com/package/@shopify/app-bridge-ui-types) | 10,843 | 0.3.3 | 2026-11-18 | no |
| [@carbon/ibm-products](https://www.npmjs.com/package/@carbon/ibm-products) | 42,624 | 2.105.0 | 2026-12-09 | no |
| [@fluentui/react-northstar](https://www.npmjs.com/package/@fluentui/react-northstar) | 49,120 | 0.71.4 | 2026-07-24 | no |
| [@fluentui-contrib/react-data-grid-react-window](https://www.npmjs.com/package/@fluentui-contrib/react-data-grid-react-window) | 9,227 | 1.4.2 | 2026-07-29 | no |
| [@adobe/spectrum-css-workflow-icons](https://www.npmjs.com/package/@adobe/spectrum-css-workflow-icons) | 22,063 | 5.0.0 | 2026-10-01 | no |
| [@spectrum-icons/workflow](https://www.npmjs.com/package/@spectrum-icons/workflow) | 2,254,699 | 4.3.2 | 2026-10-08 | no |
| [@material/mwc-button](https://www.npmjs.com/package/@material/mwc-button) | 18,172 | 0.27.0 | 2024-04-04 | yes: MWC beta is longer supported. Please upgrade to @material/web |
| [lit](https://www.npmjs.com/package/lit) | 11,067,831 | 3.3.3 | 2026-05-14 | no |
