// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Tumbler drawn as a column of antd's TimePicker panel (date-picker/style):
// a 56px column (timeColumnWidth) of 28px cells (timeCellHeight) inset 4px,
// 14px colorText, with borderRadiusSM highlights: controlItemBgActive behind
// the current row, controlItemBgHover under the pointer.
//
//     Row {
//         Tumbler { model: 24 }
//         Tumbler { model: 60 }
//         Tumbler { model: ["AM", "PM"]; wrap: false }
//     }
//
// antd's column is a scrolling list; a Tumbler keeps the current item in the
// middle row instead, where the selection highlight stays. Clicking a cell
// makes it current. Items do not fade towards the edges, like antd.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.Tumbler {
    id: control

    readonly property AntToken __t: Ant.token
    // date-picker token: timeCellHeight 28, timeColumnWidth controlHeightLG * 1.4.
    readonly property real __cellHeight: 28
    readonly property real __delegateHeight: availableHeight / visibleItemCount

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    font.pixelSize: __t.fontSize

    delegate: Item {
        id: cell

        required property var modelData
        required property int index

        implicitHeight: control.__cellHeight

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: control.__t.marginXXS
            anchors.rightMargin: control.__t.marginXXS
            radius: control.__t.borderRadiusSM
            color: hover.hovered && control.enabled && cell.index !== control.currentIndex
                   ? control.__t.controlItemBgHover : "transparent"

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }
        }
        Text {
            anchors.fill: parent
            text: cell.modelData
            font: control.font
            color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        HoverHandler {
            id: hover
        }
        TapHandler {
            onTapped: control.currentIndex = cell.index
        }
    }

    // T.Tumbler expects a PathView or a ListView here; TumblerView (the Basic
    // style's) creates the right one for `wrap`, so tell qmllint it is fine.
    // qmllint disable Quick.unexpected-var-type
    contentItem: TumblerView {
        implicitWidth: control.__t.controlHeightLG * 1.4
        implicitHeight: control.__cellHeight * control.visibleItemCount
        model: control.model
        delegate: control.delegate
        path: Path {
            startX: control.contentItem.width / 2
            startY: -control.__delegateHeight / 2

            PathLine {
                x: control.contentItem.width / 2
                y: (control.visibleItemCount + 1) * control.__delegateHeight - control.__delegateHeight / 2
            }
        }
    }
    // qmllint enable Quick.unexpected-var-type

    background: Item {
        // The current row: controlItemBgActive, like antd's selected cell.
        Rectangle {
            x: control.leftPadding + control.__t.marginXXS
            y: control.topPadding + (control.availableHeight - height) / 2
            width: control.availableWidth - 2 * control.__t.marginXXS
            height: control.__delegateHeight
            radius: control.__t.borderRadiusSM
            color: control.enabled ? control.__t.controlItemBgActive : control.__t.colorBgContainerDisabled
        }
        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__t.borderRadiusSM
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
