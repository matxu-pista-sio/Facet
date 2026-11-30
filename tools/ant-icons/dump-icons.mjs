// Dumps every @ant-design/icons-svg icon as JSON for gen_ant_icons.py.
//   node dump-icons.mjs <path to node_modules/@ant-design/icons-svg> > icons.json
import { readdirSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const pkg = process.argv[2];
const dir = join(pkg, 'es', 'asn');
const out = [];
for (const file of readdirSync(dir).filter(f => f.endsWith('.js')).sort()) {
    const mod = await import(pathToFileURL(join(dir, file)).href);
    const def = mod.default;
    // Two-tone icons are render functions; tag their layers with role names.
    const svg = typeof def.icon === 'function' ? def.icon('primary', 'secondary') : def.icon;
    const paths = [];
    const walk = (node, inheritedFill) => {
        const attrs = node.attrs || {};
        const fill = attrs.fill || inheritedFill;
        if (node.tag === 'path')
            paths.push({ d: attrs.d, layer: fill === 'secondary' ? 'secondary' : 'primary',
                         evenodd: attrs['fill-rule'] === 'evenodd', transform: attrs.transform || null });
        else if (node.tag === 'defs' || node.tag === 'style')
            return;
        for (const c of node.children || []) walk(c, fill);
    };
    walk(svg, undefined);
    out.push({ name: file.replace(/\.js$/, ''), theme: def.theme, viewBox: svg.attrs.viewBox, paths });
}
process.stdout.write(JSON.stringify(out));
