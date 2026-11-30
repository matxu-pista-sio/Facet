// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Resolves antd 6 button colors (button/style/variant.js): a button has a
// color (default, primary, danger, link) and a variant (solid, outlined,
// dashed, filled, text, link); each pair defines base / hover / active.
// `Ant.type` picks the pair like antd's `type` prop does.
import QtQuick
import Facet.Ant

QtObject {
    id: root

    required property AntToken token
    property int type: Ant.Default
    property bool danger
    property bool ghost
    property bool hovered
    property bool pressed
    property bool enabled: true

    readonly property string variant: type === Ant.Primary ? "solid"
                                    : type === Ant.Dashed ? "dashed"
                                    : type === Ant.Text ? "text"
                                    : type === Ant.Link ? "link" : "outlined"
    readonly property string colorName: danger ? "danger"
                                      : type === Ant.Primary ? "primary"
                                      : type === Ant.Link ? "link" : "default"
    readonly property string state: !enabled ? "disabled" : pressed ? "active" : hovered ? "hover" : "rest"

    // Palette of the color: base / hover / active, light variants and shadow.
    readonly property var palette: {
        const t = token
        if (colorName === "primary")
            return { base: t.colorPrimary, hover: t.colorPrimaryHover, active: t.colorPrimaryActive,
                     light: t.colorPrimaryBg, lightHover: t.colorPrimaryBgHover, lightActive: t.colorPrimaryBorder,
                     shadow: t.controlOutline, solidText: t.colorTextLightSolid }
        if (colorName === "danger")
            return { base: t.colorError, hover: t.colorErrorHover, active: t.colorErrorActive,
                     light: t.colorErrorBg, lightHover: t.colorErrorBgFilledHover, lightActive: t.colorErrorBgActive,
                     shadow: t.colorErrorOutline, solidText: t.colorTextLightSolid }
        if (colorName === "link")
            return { base: t.colorLink, hover: t.colorLinkHover, active: t.colorLinkActive,
                     light: t.colorPrimaryBg, lightHover: t.colorPrimaryBgHover, lightActive: t.colorPrimaryBorder,
                     shadow: t.controlOutline, solidText: t.colorTextLightSolid }
        return { base: t.colorBorder, hover: t.colorPrimaryHover, active: t.colorPrimaryActive,
                 light: t.colorFillTertiary, lightHover: t.colorFillSecondary, lightActive: t.colorFill,
                 shadow: t.controlTmpOutline, solidText: t.colorTextLightSolid }
    }
    readonly property color base: state === "hover" ? palette.hover : state === "active" ? palette.active : palette.base

    readonly property color background: {
        const t = token
        if (state === "disabled") {
            if (variant === "text" || variant === "link")
                return "transparent"
            return t.colorBgContainerDisabled
        }
        if (ghost)
            return "transparent"
        switch (variant) {
        case "solid":
            return colorName === "default"
                ? (state === "hover" ? t.colorBgSolidHover : state === "active" ? t.colorBgSolidActive : t.colorBgSolid)
                : base
        case "outlined":
        case "dashed":
            return t.colorBgContainer
        case "filled":
            return state === "hover" ? palette.lightHover : state === "active" ? palette.lightActive : palette.light
        case "text":
            if (colorName === "default")
                return state === "hover" ? t.colorFillTertiary : state === "active" ? t.colorFill : "transparent"
            return state === "hover" ? palette.light : state === "active" ? palette.lightActive : "transparent"
        }
        return "transparent"
    }

    readonly property color border: {
        const t = token
        if (state === "disabled")
            return variant === "text" || variant === "link" ? "transparent" : t.colorBorderDisabled
        if (variant === "outlined" || variant === "dashed") {
            if (ghost && colorName === "default")
                return t.colorBgContainer
            return base
        }
        if (variant === "solid" && ghost)
            return base
        return "transparent"
    }

    readonly property color text: {
        const t = token
        if (state === "disabled")
            return t.colorTextDisabled
        switch (variant) {
        case "solid":
            if (ghost)
                return base
            return colorName === "default" ? t.colorTextLightSolid : palette.solidText
        case "outlined":
        case "dashed":
            if (colorName === "default")
                return ghost ? t.colorBgContainer
                     : state === "hover" ? t.colorPrimaryHover : state === "active" ? t.colorPrimaryActive : t.colorText
            return base
        case "filled":
            return colorName === "default" ? t.colorText : palette.base
        case "text":
            return colorName === "default" ? t.colorText : base
        case "link":
            return base
        }
        return t.colorText
    }

    // 0 2px 0 shadow under solid, outlined and dashed buttons.
    readonly property color shadow: state === "disabled" || ghost || variant === "text" || variant === "link"
                                    || variant === "filled" ? "transparent" : palette.shadow
    // antd shows the wave for every variant except text and link.
    readonly property bool waves: variant !== "text" && variant !== "link"
    readonly property color waveColor: variant === "solid" && !ghost ? background : border
}
