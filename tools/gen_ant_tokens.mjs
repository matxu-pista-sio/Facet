#!/usr/bin/env node
// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Generates the Ant Design token plumbing from the real antd package:
//
//   src/Facet/Ant/anttoken_properties.inc   one Q_PROPERTY per alias token
//   src/Facet/Ant/anttoken_assign.inc       copies the engine output into AntToken
//   tests/ant_tokens/fixtures/*.json        antd's own output for several seeds,
//                                           which tst_ant_tokens compares against
//
// The C++ derivation itself lives in src/Facet/Ant/antthemeengine.cpp; this
// script only fixes the token list, their types and the expected values.
//
// Usage (when antd updates):
//
//   mkdir /tmp/antd && cd /tmp/antd && npm install antd @ant-design/colors @ant-design/fast-color
//   node tools/gen_ant_tokens.mjs /tmp/antd/node_modules
//   cmake --build build/default && ctest --test-dir build/default -R ant_tokens

import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const nodeModules = process.argv[2] || process.env.ANTD_NODE_MODULES;
if (!nodeModules) {
    console.error('usage: node tools/gen_ant_tokens.mjs <path/to/node_modules>');
    process.exit(2);
}
const require = createRequire(path.join(path.resolve(nodeModules), '..', '__facet_gen__.js'));
const antd = require('antd');
const { theme } = antd;
const { FastColor } = require('@ant-design/fast-color');
const { generate, presetPalettes, presetDarkPalettes } = require('@ant-design/colors');
const antdVersion = require('antd/package.json').version;

// ---------------------------------------------------------------- seeds ----
// Every fixture is a full AntSeed (see anttoken.h); missing keys use antd's
// defaults.
const seedDefaults = {
    colorPrimary: '#1677ff',
    colorSuccess: '#52c41a',
    colorWarning: '#faad14',
    colorError: '#ff4d4f',
    colorInfo: '#1677ff',
    borderRadius: 6,
    fontSize: 14,
    controlHeight: 32,
    dark: false,
    compact: false,
};

const customSeeds = {
    colorPrimary: '#13c2c2',
    colorSuccess: '#389e0d',
    colorWarning: '#d48806',
    colorError: '#cf1322',
    colorInfo: '#2f54eb',
    fontSize: 13,
    controlHeight: 30,
    borderRadius: 5,
};

const configs = [
    { name: 'default' },
    { name: 'dark', dark: true },
    { name: 'compact', compact: true },
    { name: 'dark-compact', dark: true, compact: true },
    { name: 'green', colorPrimary: '#00b96b' },
    { name: 'green-dark', colorPrimary: '#00b96b', dark: true },
    { name: 'purple-radius2', colorPrimary: '#722ed1', borderRadius: 2 },
    { name: 'red-compact', colorPrimary: '#f5222d', compact: true },
    { name: 'orange-radius16-dark', colorPrimary: '#fa8c16', borderRadius: 16, dark: true },
    { name: 'custom-seeds', ...customSeeds },
    { name: 'custom-seeds-dark-compact', ...customSeeds, dark: true, compact: true },
];

function designToken(config) {
    const seed = { ...seedDefaults, ...config };
    delete seed.name;
    const algorithm = [];
    if (seed.dark)
        algorithm.push(theme.darkAlgorithm);
    if (seed.compact)
        algorithm.push(theme.compactAlgorithm);
    const token = {};
    for (const key of Object.keys(seedDefaults)) {
        if (key !== 'dark' && key !== 'compact')
            token[key] = seed[key];
    }
    return { seed, tokens: theme.getDesignToken({ token, algorithm }) };
}

// --------------------------------------------------------------- values ----
function parseColor(value) {
    const v = String(value).trim();
    if (v === 'transparent')
        return [0, 0, 0, 0];
    const c = new FastColor(v);
    return [c.r, c.g, c.b, c.a];
}

function splitTopLevel(s) {
    const parts = [];
    let depth = 0;
    let start = 0;
    for (let i = 0; i < s.length; ++i) {
        const ch = s[i];
        if (ch === '(')
            ++depth;
        else if (ch === ')')
            --depth;
        else if (ch === ',' && depth === 0) {
            parts.push(s.slice(start, i));
            start = i + 1;
        }
    }
    parts.push(s.slice(start));
    return parts.map(p => p.trim()).filter(p => p.length > 0);
}

function parseShadowLayer(layer) {
    let t = layer.trim();
    let inset = false;
    if (t.startsWith('inset')) {
        inset = true;
        t = t.slice(5).trim();
    }
    const colorAt = t.search(/rgba?\(|#/);
    const color = parseColor(t.slice(colorAt));
    const lengths = t.slice(0, colorAt).trim().split(/\s+/).map(n => parseFloat(n));
    const [x = 0, y = 0, blur = 0, spread = 0] = lengths;
    return { x, y, blur, spread, color, inset };
}

function parseShadow(value) {
    const s = value.trim();
    if (s.startsWith('drop-shadow')) {
        // filter: drop-shadow(x y blur color) drop-shadow(...)
        return [...s.matchAll(/drop-shadow\(((?:[^()]|\([^()]*\))*)\)/g)].map(m => parseShadowLayer(m[1]));
    }
    return splitTopLevel(s).map(parseShadowLayer);
}

// Tokens whose value is fractional for some seed even if not in the fixtures.
const forcedReal = new Set([
    'controlHeightSM', 'controlHeightXS', 'controlHeightLG', 'controlInteractiveSize',
    'motionUnit', 'motionBase', 'opacityImage', 'opacityLoading',
]);

function kindOf(name, value, allFixtures) {
    switch (typeof value) {
    case 'boolean':
        return 'bool';
    case 'number':
        if (forcedReal.has(name) || allFixtures.some(f => !Number.isInteger(f.tokens[name])))
            return 'real';
        return 'int';
    case 'string': {
        const v = value.trim();
        if (/^(#|rgba?\(|transparent$)/.test(v))
            return 'color';
        if (/^\d+(\.\d+)?s$/.test(v))
            return 'duration';
        if (v.startsWith('cubic-bezier'))
            return 'bezier';
        if (/(^|\s)-?\d+(\.\d+)?px/.test(v) && /rgba?\(|#/.test(v))
            return 'shadow';
        return 'string';
    }
    }
    throw new Error(`unsupported token ${name}: ${JSON.stringify(value)}`);
}

function normalize(kind, value) {
    switch (kind) {
    case 'color':
        return parseColor(value);
    case 'duration':
        return Math.round(parseFloat(value) * 1000);
    case 'bezier':
        return [...value.match(/-?\d*\.?\d+/g).map(Number), 1, 1];
    case 'shadow':
        return parseShadow(value);
    default:
        return value;
    }
}

// -------------------------------------------------------------- compute ----
const computed = configs.map(config => ({ name: config.name, ...designToken(config) }));
const reference = computed[0].tokens;
// Skip the dashed preset entries (blue-1 …); the Colors singleton has them.
const names = Object.keys(reference).filter(n => !n.includes('-')).sort();
for (const c of computed) {
    const keys = Object.keys(c.tokens).filter(n => !n.includes('-')).sort();
    if (keys.join() !== names.join())
        throw new Error(`token set differs for ${c.name}`);
}
const kinds = Object.fromEntries(names.map(n => [n, kindOf(n, reference[n], computed)]));

// ------------------------------------------------------------- fixtures ----
const fixtureDir = path.join(root, 'tests', 'ant_tokens', 'fixtures');
fs.mkdirSync(fixtureDir, { recursive: true });
for (const f of fs.readdirSync(fixtureDir))
    fs.unlinkSync(path.join(fixtureDir, f));

fs.writeFileSync(path.join(fixtureDir, 'types.json'),
                 JSON.stringify({ antd: antdVersion, types: kinds }, null, 1) + '\n');

for (const c of computed) {
    const tokens = Object.fromEntries(names.map(n => [n, normalize(kinds[n], c.tokens[n])]));
    const fixture = { antd: antdVersion, name: c.name, seed: c.seed, tokens };
    fs.writeFileSync(path.join(fixtureDir, `tokens-${c.name}.json`), JSON.stringify(fixture, null, 1) + '\n');
}

const generateCases = [];
for (const color of ['#1677ff', '#00b96b', '#722ed1', '#f5222d', '#faad14', '#666666', '#13c2c2', '#000000', '#ffffff', '#8B4513', '#fadb14']) {
    generateCases.push({ color, dark: false, result: generate(color) });
    generateCases.push({ color, dark: true, result: generate(color, { theme: 'dark' }) });
}
generateCases.push({ color: '#1677ff', dark: true, background: '#ffffff', result: generate('#1677ff', { theme: 'dark', backgroundColor: '#ffffff' }) });
generateCases.push({ color: '#eb2f96', dark: true, background: '#000000', result: generate('#eb2f96', { theme: 'dark', backgroundColor: '#000000' }) });

const presetNames = ['blue', 'purple', 'cyan', 'green', 'magenta', 'pink', 'red', 'orange', 'yellow',
                     'volcano', 'geekblue', 'gold', 'lime', 'grey'];
const presetOf = (palettes, name) => [...(palettes[name === 'pink' ? 'magenta' : name])];
fs.writeFileSync(path.join(fixtureDir, 'palettes.json'), JSON.stringify({
    antd: antdVersion,
    generate: generateCases,
    presetNames,
    presets: Object.fromEntries(presetNames.map(n => [n, presetOf(presetPalettes, n)])),
    presetsDark: Object.fromEntries(presetNames.map(n => [n, presetOf(presetDarkPalettes, n)])),
}, null, 1) + '\n');

// ------------------------------------------------------------ C++ code ----
const cppType = {
    color: 'QColor', int: 'int', real: 'qreal', duration: 'int', bezier: 'QList<qreal>',
    shadow: 'QVariantList', string: 'QString', bool: 'bool',
};
const reader = {
    color: 'color', int: 'integer', real: 'real', duration: 'durationMs', bezier: 'bezier',
    shadow: 'shadows', string: 'string', bool: 'boolean',
};
const header = `// Generated by tools/gen_ant_tokens.mjs from antd ${antdVersion}. Do not edit.\n`;

const props = [header, '// One read-only property per antd alias token (theme.getDesignToken()).', ''];
for (const n of names)
    props.push(`    Q_PROPERTY(${cppType[kinds[n]]} ${n} READ ${n} CONSTANT FINAL)`);
props.push('', 'public:');
for (const n of names)
    props.push(`    ${cppType[kinds[n]]} ${n}() const { return m_${n}; }`);
props.push('', 'private:');
for (const n of names)
    props.push(`    ${cppType[kinds[n]]} m_${n}${kinds[n] === 'int' || kinds[n] === 'duration' ? ' = 0' : kinds[n] === 'real' ? ' = 0.0' : kinds[n] === 'bool' ? ' = false' : ''};`);
fs.writeFileSync(path.join(root, 'src', 'Facet', 'Ant', 'anttoken_properties.inc'), props.join('\n') + '\n');

const assign = [header, '// Copies the derived tokens (AntThemeEngine::TokenSet) into the members.', ''];
for (const n of names)
    assign.push(`    m_${n} = tokens.${reader[kinds[n]]}(QStringLiteral("${n}"));`);
fs.writeFileSync(path.join(root, 'src', 'Facet', 'Ant', 'anttoken_assign.inc'), assign.join('\n') + '\n');

const counts = {};
for (const n of names)
    counts[kinds[n]] = (counts[kinds[n]] || 0) + 1;
console.log(`antd ${antdVersion}: ${names.length} tokens`, counts);
console.log(`wrote ${computed.length} token fixtures and palettes.json to ${path.relative(root, fixtureDir)}`);
