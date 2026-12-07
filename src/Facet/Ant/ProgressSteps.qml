// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Progress with `steps`: a row of blocks.
//
//     ProgressSteps { steps: 5; percent: 60 }
//     ProgressSteps { steps: 5; percent: 100; Ant.size: Ant.Small }   // 2px blocks, success
//     ProgressSteps { steps: 3; percent: 50; strokeColor: "#52c41a" }
//
// Blocks are 14 x 8 (2 x 8 small), marginXXS / 2 apart; round(steps *
// percent / 100) of them are colorInfo (colorSuccess / colorError by
// status), the rest colorFillSecondary. The info text follows marginXS
// after the last block, like the line Progress.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property int steps: 5
    property real percent: 0
    property real stepWidth: Ant.size === Ant.Small ? 2 : 14
    property real strokeWidth: 8
    property bool showInfo: true
    property string format
    property color strokeColor: __status === Ant.Success ? __t.colorSuccess
                              : __status === Ant.Error ? __t.colorError : __t.colorInfo
    property color railColor: __t.colorFillSecondary

    readonly property AntToken __t: Ant.token
    readonly property real __percent: Math.max(0, Math.min(100, percent))
    readonly property int __status: Ant.status !== Ant.NoStatus ? Ant.status
                                  : (__percent >= 100 ? Ant.Success : Ant.NoStatus)
    readonly property int __current: Math.round(steps * __percent / 100)
    readonly property bool __small: Ant.size === Ant.Small

    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(strokeWidth, info.visible ? info.height : 0)

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.__t.marginXS

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.__t.marginXXS / 2
            Repeater {
                model: root.steps
                Rectangle {
                    required property int index
                    width: root.stepWidth
                    height: root.strokeWidth
                    color: index < root.__current ? root.strokeColor : root.railColor
                    Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }
                }
            }
        }

        Item {
            id: info
            readonly property bool showIcon: root.format.length === 0
                                             && (root.__status === Ant.Success || root.__status === Ant.Error)
            readonly property real fontSize: root.__small ? root.__t.fontSizeSM : root.__t.fontSize
            visible: root.showInfo
            anchors.verticalCenter: parent.verticalCenter
            width: showIcon ? statusIcon.width : label.implicitWidth
            height: Math.max(statusIcon.height, label.implicitHeight)

            Icon {
                id: statusIcon
                visible: info.showIcon
                anchors.verticalCenter: parent.verticalCenter
                name: root.__status === Ant.Error ? "CloseCircleFilled" : "CheckCircleFilled"
                size: info.fontSize
                color: root.__status === Ant.Error ? root.__t.colorError : root.__t.colorSuccess
            }
            Text {
                id: label
                visible: !info.showIcon
                anchors.verticalCenter: parent.verticalCenter
                text: root.format.length > 0 ? root.format : Math.round(root.__percent) + "%"
                font.pixelSize: info.fontSize
                color: root.__status === Ant.Error ? root.__t.colorError
                     : root.__status === Ant.Success ? root.__t.colorSuccess : root.__t.colorText
            }
        }
    }
}
