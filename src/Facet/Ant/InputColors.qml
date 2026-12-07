// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Resolves antd 6 input colors (input/style/variants.js, select-input.js)
// for a variant (outlined, filled, borderless, underlined), a status
// (error, warning) and the hover / focus / disabled state. Shared by
// TextField, TextArea, SpinBox, ComboBox, SearchField and Input.
import QtQuick
import Facet.Ant

QtObject {
    id: root

    required property AntToken token
    property int variant: Ant.Outlined
    property int status: Ant.NoStatus
    property bool hovered
    property bool focused
    property bool enabled: true

    readonly property bool outlined: variant === Ant.Outlined || variant === Ant.Solid
    readonly property bool filled: variant === Ant.Filled
    readonly property bool borderless: variant === Ant.Borderless
    readonly property bool underlined: variant === Ant.Underlined
    readonly property bool error: status === Ant.Error
    readonly property bool warning: status === Ant.Warning

    readonly property string state: !enabled ? "disabled" : focused ? "active" : hovered ? "hover" : "rest"

    // Border (outlined, filled) or bottom line (underlined).
    readonly property color border: {
        const t = token
        if (borderless)
            return "transparent"
        if (state === "disabled") {
            if (error && !filled)
                return t.colorError
            if (warning && !filled)
                return t.colorWarning
            return underlined ? t.colorBorder : filled ? t.colorBorderDisabled : t.colorBorderDisabled
        }
        if (filled) {
            if (state !== "active")
                return "transparent"
            return error ? t.colorError : warning ? t.colorWarning : t.colorPrimary
        }
        if (error)
            return state === "hover" ? t.colorErrorBorderHover : t.colorError
        if (warning)
            return state === "hover" ? t.colorWarningBorderHover : t.colorWarning
        return state === "active" ? t.colorPrimary : state === "hover" ? t.colorPrimaryHover : t.colorBorder
    }

    readonly property color background: {
        const t = token
        if (borderless)
            return "transparent"
        if (state === "disabled")
            return underlined ? t.colorBgContainer : t.colorBgContainerDisabled
        if (filled) {
            if (state === "active")
                return t.colorBgContainer
            if (error)
                return state === "hover" ? t.colorErrorBgHover : t.colorErrorBg
            if (warning)
                return state === "hover" ? t.colorWarningBgHover : t.colorWarningBg
            return state === "hover" ? t.colorFillSecondary : t.colorFillTertiary
        }
        return t.colorBgContainer
    }

    // The 0 0 0 2px focus shadow (outlined only).
    readonly property color shadow: outlined && state === "active"
                                    ? (error ? token.colorErrorOutline : warning ? token.colorWarningOutline : token.controlOutline)
                                    : "transparent"

    // Borderless inputs draw a 1px inner outline while focused instead.
    readonly property color focusOutline: borderless && state === "active"
                                          ? (error ? token.colorError : warning ? token.colorWarning : token.colorPrimary)
                                          : "transparent"

    readonly property color text: {
        const t = token
        if (state === "disabled")
            return t.colorTextDisabled
        if (filled && state !== "active")
            return error ? t.colorErrorText : warning ? t.colorWarningText : t.colorText
        if (borderless)
            return error ? t.colorError : warning ? t.colorWarning : t.colorText
        return t.colorText
    }

    // Prefix / suffix icons and text.
    readonly property color affix: error ? token.colorErrorAffix : warning ? token.colorWarningAffix : token.colorText

    // Addon boxes (addonBefore / addonAfter) next to outlined and filled inputs.
    readonly property color addonBackground: !enabled ? token.colorBgContainerDisabled
                                           : filled ? (error ? token.colorErrorBg : warning ? token.colorWarningBg : token.colorFillTertiary)
                                           : token.colorFillAlter
    readonly property color addonBorder: filled ? "transparent"
                                       : !enabled ? token.colorBorderDisabled
                                       : error ? token.colorError : warning ? token.colorWarning : token.colorBorder
    readonly property color addonText: !enabled ? token.colorTextDisabled
                                     : error ? token.colorErrorText : warning ? token.colorWarningText : token.colorText

    // CSS `transition: all <motionDurationMid>` uses the default `ease` curve.
    readonly property list<real> easeCurve: [0.25, 0.1, 0.25, 1, 1, 1]
}
