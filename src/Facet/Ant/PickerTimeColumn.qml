// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One column of antd's time panel (date-picker/style/panel.js):
// timeColumnWidth (controlHeightLG * 1.4) wide, timeCellHeight (28px) cells
// with marginXXS on both sides and borderRadiusSM; the selected cell
// controlItemBgActive, hover cellHoverBg, disabled cells colorTextDisabled.
// A spacer after the last cell lets every cell scroll to the top, and the
// selected one does when the value changes. Columns after the first leave
// room for the panel's lineWidth colorSplit border at their start.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

ListView {
    id: root

    required property AntToken token
    // [{ value, label, disabled }]
    property var cells: []
    property var selectedValue
    property bool showBorder
    property bool mirrored

    signal picked(var value)

    readonly property real cellHeight: 28
    readonly property int selectedIndex: {
        for (let i = 0; i < cells.length; ++i) {
            if (cells[i].value === selectedValue)
                return i
        }
        return -1
    }

    function scrollToSelected(animated: bool) {
        if (selectedIndex < 0 || height <= 0)
            return
        scroll.stop()
        if (animated) {
            scroll.to = originY + selectedIndex * cellHeight
            scroll.start()
        } else {
            positionViewAtIndex(selectedIndex, ListView.Beginning)
        }
    }

    implicitWidth: token.controlHeightLG * 1.4
    model: cells
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    onSelectedIndexChanged: scrollToSelected(visible)
    onHeightChanged: scrollToSelected(false)
    onCountChanged: scrollToSelected(false)
    // Opening the panel shows the selected cells at the top.
    onVisibleChanged: {
        if (visible)
            scrollToSelected(false)
    }

    footer: Item {
        width: 1
        height: Math.max(0, root.height - root.cellHeight)
    }

    delegate: Item {
        id: cell
        required property var modelData
        required property int index
        readonly property bool selected: index === root.selectedIndex
        readonly property bool disabled: !!modelData.disabled

        width: ListView.view.width
        height: root.cellHeight

        Rectangle {
            x: (root.showBorder && !root.mirrored ? root.token.lineWidth : 0) + root.token.marginXXS
            width: cell.width - (root.showBorder ? root.token.lineWidth : 0) - 2 * root.token.marginXXS
            height: root.cellHeight
            radius: root.token.borderRadiusSM
            color: cell.selected && !cell.disabled ? root.token.controlItemBgActive
                 : area.containsMouse && !cell.disabled ? root.token.controlItemBgHover : "transparent"

            Behavior on color {
                ColorAnimation { duration: root.token.motionDurationMid }
            }

            Text {
                anchors.centerIn: parent
                text: cell.modelData.label
                font.pixelSize: root.token.fontSize
                color: cell.disabled ? root.token.colorTextDisabled : root.token.colorText
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: cell.disabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor
            onClicked: {
                if (!cell.disabled)
                    root.picked(cell.modelData.value)
            }
        }
    }

    NumberAnimation {
        id: scroll
        target: root
        property: "contentY"
        duration: root.token.motionDurationMid
        easing.type: Easing.OutCubic
    }

    // antd's 8px column scrollbar (colorTextTertiary thumb, borderRadiusSM),
    // shown while scrolling or hovered. Drawn from `token`, like the cells.
    T.ScrollBar.vertical: T.ScrollBar {
        id: bar
        x: root.mirrored ? 0 : root.width - width
        width: 8
        height: root.height
        hoverEnabled: true
        policy: T.ScrollBar.AsNeeded
        minimumSize: 0.1

        contentItem: Rectangle {
            implicitWidth: 8
            radius: root.token.borderRadiusSM
            color: root.token.colorTextTertiary
            opacity: bar.active || bar.hovered || bar.pressed ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: root.token.motionDurationMid }
            }
        }
    }
}
