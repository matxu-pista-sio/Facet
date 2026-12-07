// Dumps antd 6 design tokens:
//   tokens-{light,dark,compact,dark-compact}.json  – theme.getDesignToken() (all seed/map/alias tokens)
//   component-tokens.json – { Component: { token: [light, dark] } } read from the CSS variables the
//                           SSR gallery emitted (antd-extracted.css.html), names from version/token.json
//   palettes.json         – 13 preset palettes, light (presetPalettes) and dark (presetDarkPalettes)
// usage: node tokens.cjs <outDir>   (run after build.cjs wrote <outDir>/antd-extracted.css.html)
const fs = require('fs');
const path = require('path');
const { theme } = require('antd');
const { token2CSSVar } = require('@ant-design/cssinjs');
const colors = require('@ant-design/colors');
const tokenMeta = require('antd/lib/version/token.json');

const outDir = process.argv[2];
const w = (f, o) => fs.writeFileSync(path.join(outDir, f), JSON.stringify(o, null, 1));
const variants = {
  light: undefined,
  dark: { algorithm: theme.darkAlgorithm },
  compact: { algorithm: theme.compactAlgorithm },
  'dark-compact': { algorithm: [theme.darkAlgorithm, theme.compactAlgorithm] },
};
for (const [name, cfg] of Object.entries(variants)) w(`tokens-${name}.json`, theme.getDesignToken(cfg));

// ---- component tokens from the emitted CSS variables
const css = fs.readFileSync(path.join(outDir, 'antd-extracted.css.html'), 'utf8');
const blocks = {}; // cssVarClass -> { var: value }
for (const m of css.matchAll(/\.(css-var-[\w-]+)(?:\.[\w-]+)*\{((?:--[^;{}]+:[^;{}]*;)+)\}/g)) {
  const vars = (blocks[m[1]] ||= {});
  for (const d of m[2].split(';')) {
    const i = d.indexOf(':');
    if (i > 0) vars[d.slice(0, i)] = d.slice(i + 1);
  }
}
const themeOf = {};
for (const [cls, vars] of Object.entries(blocks)) {
  const bg = vars['--ant-color-bg-container'];
  if (bg) themeOf[cls] = bg === '#ffffff' ? 'light' : 'dark';
}
const comp = {};
for (const [Comp, meta] of Object.entries(tokenMeta)) {
  const names = Object.keys(meta.component || {});
  if (!names.length) continue;
  const res = {};
  for (const t of names) {
    const v = token2CSSVar(`${Comp}${t[0].toUpperCase()}${t.slice(1)}`, 'ant');
    const val = { light: undefined, dark: undefined };
    for (const [cls, vars] of Object.entries(blocks)) {
      const th = themeOf[cls] || null;
      if (vars[v] !== undefined) {
        if (th && val[th] === undefined) val[th] = vars[v];
        else if (!th) { val.light ??= vars[v]; val.dark ??= vars[v]; }
      }
    }
    res[t] = [val.light ?? String(meta.component[t]), val.dark ?? null];
  }
  comp[Comp] = res;
}
w('component-tokens.json', comp);

// ---- palettes
w('palettes.json', { light: colors.presetPalettes, dark: colors.presetDarkPalettes });
console.log('tokens:', Object.keys(theme.getDesignToken()).length, 'components:', Object.keys(comp).length,
  'css-var classes:', JSON.stringify(themeOf));
