// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SearchField drawn as a Blueprint InputGroup: a search icon on the left, a
// minimal clear button on the right and suggestions in a menu popover.
//
//     SearchField { suggestionModel: ["Apple", "Banana"] }
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.SearchField {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property int __buttonHeight: Blueprint.size === Blueprint.Small ? 20
                                        : Blueprint.size === Blueprint.Large ? 30 : 24
    readonly property bool __focused: activeFocus || (contentItem && contentItem.activeFocus)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __height
    rightPadding: clearIndicator.indicator && clearIndicator.indicator.visible ? __height : 8
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : Blueprint.size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize

    delegate: T.ItemDelegate {
        id: row

        required property var model
        required property int index

        width: ListView.view.width
        implicitHeight: 30
        leftPadding: 8
        rightPadding: 8
        text: model[control.textRole]
        font: control.font
        highlighted: control.highlightedIndex === index
        hoverEnabled: control.hoverEnabled

        contentItem: Text {
            text: row.text
            font: row.font
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            color: control.__t.text
        }
        background: Rectangle {
            radius: Tokens.radius
            color: row.down ? control.__t.rowPressed
                 : row.highlighted || row.hovered ? control.__t.rowHover : "transparent"
        }
    }

    searchIndicator.indicator: Icon {
        x: control.mirrored ? control.width - width - (control.__height - Tokens.iconSize) / 2
                            : (control.__height - Tokens.iconSize) / 2
        y: (control.height - height) / 2
        name: "search"
        color: control.enabled ? control.__t.icon : control.__t.textDisabled
    }

    clearIndicator.indicator: Item {
        readonly property real margin: (control.__height - control.__buttonHeight) / 2
        x: control.mirrored ? margin : control.width - width - margin
        y: (control.height - height) / 2
        width: control.__buttonHeight
        height: control.__buttonHeight
        visible: control.text.length > 0

        readonly property string state_: control.clearIndicator.pressed ? "pressed"
                                       : control.clearIndicator.hovered ? "hover" : "rest"
        readonly property var colors: Tokens.button(control.Blueprint.dark, Blueprint.NoIntent,
                                                    Blueprint.Minimal, state_)
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: parent.colors.background
        }
        Icon {
            anchors.centerIn: parent
            name: "cross"
            color: parent.colors.icon
        }
    }

    contentItem: T.TextField {
        topPadding: 0
        bottomPadding: 0
        text: control.text
        font: control.font
        color: control.enabled ? control.__t.text : control.__t.textDisabled
        selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
        selectedTextColor: color
        placeholderTextColor: control.__t.textDisabled
        verticalAlignment: TextInput.AlignVCenter
    }

    background: InputBackground {
        implicitWidth: 180
        implicitHeight: control.__height
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        focused: control.__focused
        enabled: control.enabled
    }

    popup: T.Popup {
        y: control.height + 4
        width: Math.max(control.width, 180)
        height: Math.min(contentItem.implicitHeight + topPadding + bottomPadding,
                         (T.Overlay.overlay ? T.Overlay.overlay.height : control.height * 10)
                         - topMargin - bottomMargin)
        topMargin: 8
        bottomMargin: 8
        padding: 4

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
        }

        background: SurfaceBackground {
            color: control.__t.popover
            dark: control.Blueprint.dark
            elevation: 3
            outerBorder: control.Blueprint.dark ? "#5e6064" : "transparent"
        }
    }
}
