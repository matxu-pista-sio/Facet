// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Spin: a loading indicator, or a loading state over content.
//
//     Spin { }                                       // the indicator alone
//     Spin { tip: "Loading"; Ant.size: Ant.Large }
//     Spin {                                         // covers its content while spinning
//         spinning: model.busy
//         tip: "Loading..."
//         Card { ... }
//     }
//
// While spinning, the content fades to 0.5 under a colorBgContainer veil at
// 0.4 and ignores input; the four colorPrimary dots and the tip (12px
// below, colorPrimary) sit in the middle. Like antd, `delay` (ms) waits
// before showing the spinner to avoid flashing on short loads.
import QtQuick
import Facet.Ant

Item {
    id: root

    property bool spinning: true
    property string tip
    property int delay: 0
    default property alias content: container.data

    readonly property AntToken __t: Ant.token
    readonly property bool __nested: container.children.length > 0
    readonly property bool __shown: spinning && (delay <= 0 || delayTimer.elapsed)

    implicitWidth: __nested ? container.childrenRect.width : section.implicitWidth
    implicitHeight: __nested ? container.childrenRect.height : section.implicitHeight

    Timer {
        id: delayTimer
        property bool elapsed: false
        interval: root.delay
        running: root.spinning && root.delay > 0
        onTriggered: elapsed = true
        onRunningChanged: if (!running && !root.spinning) elapsed = false
    }

    Item {
        id: container
        anchors.fill: parent
        opacity: root.__nested && root.__shown ? 0.5 : 1
        Behavior on opacity { NumberAnimation { duration: root.__t.motionDurationSlow } }
    }

    // The veil over the content; it also swallows input while spinning.
    Rectangle {
        visible: root.__nested
        anchors.fill: parent
        color: root.__t.colorBgContainer
        opacity: root.__shown ? 0.4 : 0
        Behavior on opacity { NumberAnimation { duration: root.__t.motionDurationSlow } }

        MouseArea {
            anchors.fill: parent
            enabled: root.__shown
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onWheel: wheel => wheel.accepted = true
        }
    }

    Column {
        id: section
        anchors.centerIn: parent
        spacing: root.__t.paddingSM
        visible: !root.__nested || root.__shown

        SelectionSpinDots {
            anchors.horizontalCenter: parent.horizontalCenter
            token: root.__t
            size: root.Ant.size === Ant.Small ? root.__t.controlHeightLG * 0.35
                : root.Ant.size === Ant.Large ? root.__t.controlHeight
                : root.__t.controlHeightLG / 2
            running: root.__shown
        }
        Text {
            visible: root.tip.length > 0 && root.__shown
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.tip
            font.pixelSize: root.__t.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: root.__t.fontSize
            color: root.__t.colorPrimary
        }
    }
}
