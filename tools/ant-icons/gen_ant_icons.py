#!/usr/bin/env python3
"""Build the Ant Design icon fonts used by Facet.Ant.

Ant Design ships its icons as SVG (@ant-design/icons-svg, MIT). Facet turns
them into two fonts so icons render like text and recolor freely:

  facet-ant-icons.ttf            Outlined, Filled and the primary layer of TwoTone icons
  facet-ant-icons-secondary.ttf  the secondary (light) layer of TwoTone icons

Every icon gets a private-use codepoint, recorded in anticons_table.inc under
its React component name (SearchOutlined, HeartFilled, HeartTwoTone, ...).

Paths are merged with Skia path ops so even-odd SVG paths render correctly
with the fonts' nonzero fill rule.

    cd tools/ant-icons && npm pack @ant-design/icons-svg && tar xzf ant-design-icons-svg-*.tgz
    node dump-icons.mjs package > icons.json
    python3 gen_ant_icons.py icons.json        # needs: pip install fonttools skia-pathops
"""
import json
import pathlib
import re
import sys

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

UPEM = 1024
FIRST_CODEPOINT = 0xE000

root = pathlib.Path(__file__).resolve().parents[2]
module = root / "src" / "Facet" / "Ant"


def parse_transform(t):
    """Affine matrix (a, b, c, d, e, f) for the SVG transforms used by the icons."""
    m = (1, 0, 0, 1, 0, 0)
    if not t:
        return m
    for fn, args in re.findall(r"(\w+)\(([^)]*)\)", t):
        v = [float(x) for x in re.split(r"[\s,]+", args.strip()) if x]
        if fn == "translate":
            n = (1, 0, 0, 1, v[0], v[1] if len(v) > 1 else 0)
        elif fn == "scale":
            n = (v[0], 0, 0, v[1] if len(v) > 1 else v[0], 0, 0)
        elif fn == "matrix":
            n = tuple(v)
        elif fn == "rotate":
            import math
            a = math.radians(v[0])
            cx, cy = (v[1], v[2]) if len(v) == 3 else (0, 0)
            c, s = math.cos(a), math.sin(a)
            n = (c, s, -s, c, cx - c * cx + s * cy, cy - s * cx - c * cy)
        else:
            raise ValueError(f"unsupported transform {fn}")
        a1, b1, c1, d1, e1, f1 = m
        a2, b2, c2, d2, e2, f2 = n
        m = (a1 * a2 + c1 * b2, b1 * a2 + d1 * b2, a1 * c2 + c1 * d2, b1 * c2 + d1 * d2,
             a1 * e2 + c1 * f2 + e1, b1 * e2 + d1 * f2 + f1)
    return m


def layer_path(icon, layer):
    """Union of the icon's paths in `layer`, in font units, as a pathops.Path."""
    vx, vy, vw, vh = (float(x) for x in icon["viewBox"].split())
    scale = UPEM / max(vw, vh)
    # SVG y grows down, font y grows up; center non-square viewBoxes.
    dx = (UPEM - vw * scale) / 2
    dy = (UPEM - vh * scale) / 2
    to_font = (scale, 0, 0, -scale, -vx * scale + dx, UPEM + vy * scale - dy)
    result = pathops.Path()
    for p in icon["paths"]:
        if p["layer"] != layer:
            continue
        sub = pathops.Path()
        sub.fillType = pathops.FillType.EVEN_ODD if p["evenodd"] else pathops.FillType.WINDING
        local = parse_transform(p["transform"])
        a1, b1, c1, d1, e1, f1 = to_font
        a2, b2, c2, d2, e2, f2 = local
        matrix = (a1 * a2 + c1 * b2, b1 * a2 + d1 * b2, a1 * c2 + c1 * d2, b1 * c2 + d1 * d2,
                  a1 * e2 + c1 * f2 + e1, b1 * e2 + d1 * f2 + f1)
        parse_path(p["d"], TransformPen(sub.getPen(), matrix))
        sub.simplify(fix_winding=True)
        result = pathops.op(result, sub, pathops.PathOp.UNION, fix_winding=True)
    return result


def glyph(path):
    pen = TTGlyphPen(None)
    path.draw(Cu2QuPen(pen, max_err=1.0, reverse_direction=True))
    return pen.glyph()


def build_font(family, glyphs, cmap, out):
    names = [".notdef"] + list(glyphs)
    fb = FontBuilder(UPEM, isTTF=True)
    fb.setupGlyphOrder(names)
    fb.setupCharacterMap(cmap)
    empty = TTGlyphPen(None).glyph()
    fb.setupGlyf({".notdef": empty, **glyphs})
    fb.setupHorizontalMetrics({n: (UPEM, 0) for n in names})
    fb.setupHorizontalHeader(ascent=UPEM, descent=0)
    fb.setupNameTable({"familyName": family, "styleName": "Regular",
                       "copyright": "Icons: Ant Design (MIT), https://github.com/ant-design/ant-design-icons"})
    fb.setupOS2(sTypoAscender=UPEM, sTypoDescender=0, sTypoLineGap=0,
                usWinAscent=UPEM, usWinDescent=0, fsType=0)
    fb.setupPost()
    fb.save(out)


def main():
    icons = json.loads(pathlib.Path(sys.argv[1]).read_text())
    icons.sort(key=lambda i: i["name"])
    primary, secondary, cmap1, cmap2, table = {}, {}, {}, {}, []
    for index, icon in enumerate(icons):
        cp = FIRST_CODEPOINT + index
        gname = f"u{cp:04X}"
        primary[gname] = glyph(layer_path(icon, "primary"))
        cmap1[cp] = gname
        two_tone = any(p["layer"] == "secondary" for p in icon["paths"])
        if two_tone:
            secondary[gname] = glyph(layer_path(icon, "secondary"))
            cmap2[cp] = gname
        table.append(f'{{ "{icon["name"]}", 0x{cp:04X}, {"true" if two_tone else "false"} }},')

    fonts = module / "fonts"
    fonts.mkdir(exist_ok=True)
    build_font("facet-ant-icons", primary, cmap1, str(fonts / "facet-ant-icons.ttf"))
    build_font("facet-ant-icons-secondary", secondary, cmap2, str(fonts / "facet-ant-icons-secondary.ttf"))
    (module / "anticons_table.inc").write_text(
        "// Generated by tools/ant-icons/gen_ant_icons.py from @ant-design/icons-svg. Do not edit.\n"
        "// { React component name, codepoint, has a secondary (two-tone) layer }\n"
        + "\n".join(table) + "\n")
    print(f"{len(icons)} icons, {len(secondary)} two-tone")


if __name__ == "__main__":
    main()
