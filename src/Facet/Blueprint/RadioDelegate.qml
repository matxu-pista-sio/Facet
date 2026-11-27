// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A list row with a Blueprint radio on the right, styled like a menu item.
//
//     ListView { delegate: RadioDelegate { required property string modelData; text: modelData } }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.RadioDelegate {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property color __textColor: !enabled ? __t.textDisabled
                                       : highlighted ? Tokens.intentTextColor(Blueprint.Primary, Blueprint.dark)
                                       : __t.text

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    topPadding: 4
    bottomPadding: 4
    leftPadding: 8 + (mirrored && indicator ? indicator.width + spacing : 0)
    rightPadding: 8 + (!mirrored && indicator ? indicator.width + spacing : 0)
    spacing: 8
    font.pixelSize: Tokens.fontSize
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize
    icon.color: !enabled ? __t.textDisabled : hovered || highlighted ? __textColor : __t.icon

    indicator: SelectionIndicator {
        x: control.mirrored ? 8 : control.width - width - 8
        y: control.topPadding + (control.availableHeight - height) / 2
        radio: true
        checkState: control.checked ? Qt.Checked : Qt.Unchecked
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        hovered: control.hovered
        pressed: control.down
        disabled: !control.enabled
    }

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__textColor
        iconName: control.icon.name
        iconSource: control.icon.source
        iconColor: control.icon.color
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        alignment: control.mirrored ? Qt.AlignRight : Qt.AlignLeft
    }

    background: SelectionDelegateBackground {
        dark: control.Blueprint.dark
        hovered: control.hovered
        pressed: control.down
        highlighted: control.highlighted
        disabled: !control.enabled
        focusVisible: control.visualFocus
    }
}
