// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ApplicationWindow {
    id: window

    readonly property AntToken __t: Ant.token

    color: __t.colorBgLayout
    font.pixelSize: __t.fontSize

    // Controls this style does not draw itself (Basic fallbacks) and plain
    // Qt Quick items that use the palette still follow the antd theme.
    palette {
        window: __t.colorBgLayout
        windowText: __t.colorText
        base: __t.colorBgContainer
        alternateBase: __t.colorFillQuaternary
        text: __t.colorText
        button: __t.colorBgContainer
        buttonText: __t.colorText
        brightText: __t.colorTextLightSolid
        highlight: __t.colorPrimary
        highlightedText: __t.colorTextLightSolid
        link: __t.colorLink
        placeholderText: __t.colorTextPlaceholder
        toolTipBase: __t.colorBgSpotlight
        toolTipText: __t.colorTextLightSolid
        light: __t.colorBgElevated
        midlight: __t.colorFillQuaternary
        mid: __t.colorBorder
        dark: __t.colorTextTertiary
        shadow: Qt.rgba(0, 0, 0, 0.45)
        accent: __t.colorPrimary
        disabled {
            windowText: __t.colorTextDisabled
            text: __t.colorTextDisabled
            buttonText: __t.colorTextDisabled
        }
    }
}
