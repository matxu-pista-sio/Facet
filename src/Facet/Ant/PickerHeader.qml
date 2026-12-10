// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The header of antd's picker panels (date-picker/style/panel.js): the
// super-prev and prev buttons, the view (month and year buttons or a plain
// title, fontWeightStrong in colorTextHeading, colorPrimary on hover), the
// next and super-next buttons, over a lineWidth colorSplit line. Buttons are
// 1.6em wide, textHeight (controlHeightLG) high, colorIcon turning
// colorIconHover. Hidden buttons keep their room so two panels of a range
// line their titles up.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // The view: [{ text, clickable }], paddingXS apart.
    property var labels: []
    property bool showSuperPrev: true
    property bool showPrev: true
    property bool showNext: true
    property bool showSuperNext: true
    // Prev / next buttons exist (date panels); month and year panels only
    // have the super buttons.
    property bool hasPrevNext: true
    property bool mirrored

    signal superPrev()
    signal prev()
    signal next()
    signal superNext()
    signal labelClicked(int index)

    readonly property real __buttonWidth: Math.round(token.fontSize * 1.6 * 100) / 100
    readonly property real __side: token.paddingXS + (hasPrevNext ? 2 : 1) * __buttonWidth

    implicitWidth: 2 * __side + view.implicitWidth
    implicitHeight: token.controlHeightLG + token.lineWidth

    component NavButton: T.AbstractButton {
        id: nav
        property bool doubled
        property bool next

        width: root.__buttonWidth
        height: root.token.controlHeightLG
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        Accessible.name: next ? (doubled ? qsTr("Next year") : qsTr("Next month"))
                              : (doubled ? qsTr("Last year") : qsTr("Previous month"))

        contentItem: Item {
            // Centered on its first square, like the CSS: the second chevron
            // of the super buttons sticks out beyond it.
            PickerChevron {
                anchors.centerIn: parent
                doubled: nav.doubled
                next: nav.next !== root.mirrored
                size: 7
                color: nav.hovered ? root.token.colorIconHover : root.token.colorIcon

                Behavior on color {
                    ColorAnimation { duration: root.token.motionDurationMid }
                }
            }
        }
        background: null
    }

    Row {
        x: root.mirrored ? root.width - width - root.token.paddingXS : root.token.paddingXS
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        NavButton {
            doubled: true
            opacity: root.showSuperPrev ? 1 : 0
            enabled: root.showSuperPrev
            onClicked: root.superPrev()
        }
        NavButton {
            visible: root.hasPrevNext
            opacity: root.showPrev ? 1 : 0
            enabled: root.showPrev
            onClicked: root.prev()
        }
    }

    Row {
        id: view
        anchors.horizontalCenter: parent.horizontalCenter
        height: root.token.controlHeightLG
        spacing: root.token.paddingXS
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            model: root.labels

            T.AbstractButton {
                id: label
                required property var modelData
                required property int index

                height: root.token.controlHeightLG
                enabled: !!modelData.clickable
                hoverEnabled: true
                focusPolicy: Qt.NoFocus
                implicitWidth: implicitContentWidth
                onClicked: root.labelClicked(index)

                contentItem: Text {
                    text: label.modelData.text
                    font.pixelSize: root.token.fontSize
                    font.weight: root.token.fontWeightStrong
                    verticalAlignment: Text.AlignVCenter
                    color: label.hovered && label.enabled ? root.token.colorPrimary : root.token.colorTextHeading

                    Behavior on color {
                        ColorAnimation { duration: root.token.motionDurationMid }
                    }
                }
                background: null
            }
        }
    }

    Row {
        x: root.mirrored ? root.token.paddingXS : root.width - width - root.token.paddingXS
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        NavButton {
            visible: root.hasPrevNext
            next: true
            opacity: root.showNext ? 1 : 0
            enabled: root.showNext
            onClicked: root.next()
        }
        NavButton {
            next: true
            doubled: true
            opacity: root.showSuperNext ? 1 : 0
            enabled: root.showSuperNext
            onClicked: root.superNext()
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.token.lineWidth
        color: root.token.colorSplit
    }
}
