// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Resolves antd's `color` props (Tag, Badge, BadgeRibbon): a preset name
// ("magenta", "blue", ...), a status ("success", "processing", "error",
// "warning") or any CSS color ("#f50"). Mirrors antd 6 tag/style (preset,
// status) and tag/hooks/useColor.
import QtQuick
import Facet.Ant

QtObject {
    id: root

    required property AntToken token

    readonly property list<string> presetNames: ["blue", "purple", "cyan", "green", "magenta", "pink", "red",
                                                "orange", "yellow", "volcano", "geekblue", "lime", "gold"]

    function isPreset(name: string): bool {
        return presetNames.indexOf(name) >= 0
    }
    function isStatus(name: string): bool {
        return name === "success" || name === "processing" || name === "error" || name === "warning"
    }
    // Token suffix of a status: processing uses the info colors.
    function statusKey(name: string): string {
        return name === "processing" ? "Info" : name.charAt(0).toUpperCase() + name.slice(1)
    }
    // Step 1..10 of a preset palette in the current theme (token.magenta6, ...).
    function preset(name: string, step: int): color {
        return root.token[name + step]
    }
    function statusColor(name: string, suffix: string): color {
        return root.token["color" + root.statusKey(name) + suffix]
    }
    // `c` painted over `background`, as an opaque color (antd onBackground).
    function solid(c: color, background: color): color {
        const a = c.a
        return Qt.rgba(c.r * a + background.r * (1 - a), c.g * a + background.g * (1 - a),
                       c.b * a + background.b * (1 - a), 1)
    }
    function isBright(c: color): bool {
        const s = root.solid(c, "#ffffff")
        return (s.r * 299 + s.g * 587 + s.b * 114) / 1000 > 0.5
    }
    // The color a Badge dot / count / ribbon uses for `name` (or the default).
    function badgeColor(name: string, fallback: color): color {
        if (name.length === 0)
            return fallback
        if (root.isPreset(name))
            return root.preset(name, 6)
        if (root.isStatus(name))
            return root.statusColor(name, "")
        if (name === "default")
            return root.token.colorTextPlaceholder
        return name
    }

    // { background, border, text, icon } of a Tag. variant: Ant.Filled,
    // Ant.Outlined or Ant.Solid.
    function tag(name: string, variant: int, disabled: bool): var {
        const t = root.token
        const solidVariant = variant === Ant.Solid
        const outlined = variant === Ant.Outlined
        const defaultBg = root.solid(t.colorFillTertiary, t.colorBgContainer)
        const none = Qt.rgba(0, 0, 0, 0)
        if (disabled) {
            return { background: t.colorBgContainerDisabled, border: outlined ? t.colorBorderDisabled : none,
                     text: t.colorTextDisabled, icon: t.colorTextDisabled }
        }
        if (name.length === 0 || name === "default") {
            if (solidVariant)
                return { background: t.colorBgSolid, border: none,
                         text: root.isBright(t.colorBgSolid) ? "#000000" : "#ffffff", icon: t.colorIcon }
            return { background: defaultBg, border: outlined ? t.colorBorder : none, text: t.colorText, icon: t.colorIcon }
        }
        if (root.isPreset(name)) {
            if (solidVariant)
                return { background: root.preset(name, 6), border: root.preset(name, 6),
                         text: t.colorTextLightSolid, icon: t.colorIcon }
            return { background: root.preset(name, 1), border: outlined ? root.preset(name, 3) : none,
                     text: root.preset(name, 7), icon: t.colorIcon }
        }
        if (root.isStatus(name)) {
            if (solidVariant)
                return { background: root.statusColor(name, ""), border: root.statusColor(name, ""),
                         text: t.colorTextLightSolid, icon: t.colorIcon }
            return { background: root.statusColor(name, "Bg"), border: outlined ? root.statusColor(name, "Border") : none,
                     text: root.statusColor(name, ""), icon: t.colorIcon }
        }
        // A custom color: solid fills with it, the others tint (HSL lightness .95).
        const c = Qt.color(name)
        if (solidVariant)
            return { background: c, border: none, text: t.colorTextLightSolid, icon: t.colorIcon }
        return { background: Qt.hsla(c.hslHue, c.hslSaturation, 0.95, 1), border: outlined ? c : none,
                 text: c, icon: t.colorIcon }
    }
}
