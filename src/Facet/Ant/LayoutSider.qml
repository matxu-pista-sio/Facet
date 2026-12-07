// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Layout.Sider: the side bar of a page layout, usually holding a
// NavMenu. It can collapse to collapsedWidth with the trigger bar at its
// bottom.
//
//     RowLayout {
//         LayoutSider {
//             Layout.fillHeight: true
//             collapsible: true
//             onCollapse: collapsed => console.log("collapsed:", collapsed)
//             NavMenu { anchors.fill: parent; menuTheme: "dark"; ... }
//         }
//         LayoutContent { Layout.fillWidth: true; Layout.fillHeight: true }
//     }
//
// expandedWidth (antd `width`, 200) and collapsedWidth (80) set the widths;
// collapsedWidth 0 shows antd's zero-width trigger tab instead of the bar.
// siderTheme is "dark" (siderBg #001529, trigger #002140) or "light"
// (colorBgContainer). reverseArrow flips the trigger for right-hand siders.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Pane {
    id: control

    property real expandedWidth: 200
    property real collapsedWidth: 80
    property bool collapsible
    property bool collapsed
    property bool reverseArrow
    property string siderTheme: "dark"

    // Emitted when the trigger toggles `collapsed` (antd onCollapse).
    signal collapse(bool collapsed)

    readonly property AntToken __t: Ant.token
    readonly property bool __light: siderTheme === "light"
    readonly property bool __zeroWidth: collapsedWidth === 0
    readonly property bool __hasTrigger: collapsible && !__zeroWidth
    // controlHeightLG + 2 x marginXXS: 48px.
    readonly property real __triggerHeight: __t.controlHeightLG + 2 * __t.marginXXS
    readonly property color __background: __light ? __t.colorBgContainer : "#001529"

    function __toggle() {
        collapsed = !collapsed
        collapse(collapsed)
    }

    implicitWidth: collapsed ? collapsedWidth : expandedWidth
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: 0
    bottomPadding: __hasTrigger ? __triggerHeight : 0
    font.pixelSize: __t.fontSize

    Behavior on implicitWidth {
        NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
    }

    contentItem: Item {
        clip: true
    }

    background: Rectangle {
        color: control.__background

        // Trigger bar along the bottom.
        Rectangle {
            visible: control.__hasTrigger
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: control.__triggerHeight
            color: control.__light ? control.__t.colorBgContainer : "#002140"

            Icon {
                anchors.centerIn: parent
                name: control.collapsed !== control.reverseArrow ? "RightOutlined" : "LeftOutlined"
                color: control.__light ? control.__t.colorText : control.__t.colorTextLightSolid
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: control.__toggle()
            }
        }

        // Zero-width trigger: a tab next to the sider, headerHeight from the top.
        Rectangle {
            visible: control.collapsible && control.__zeroWidth
            x: control.reverseArrow ? -width : parent.width
            y: control.__t.controlHeight * 2
            width: control.__t.controlHeightLG
            height: control.__t.controlHeightLG
            topLeftRadius: control.reverseArrow ? control.__t.borderRadiusLG : 0
            bottomLeftRadius: topLeftRadius
            topRightRadius: control.reverseArrow ? 0 : control.__t.borderRadiusLG
            bottomRightRadius: topRightRadius
            color: control.__background
            border.width: control.__light ? control.__t.lineWidth : 0
            border.color: control.__t.colorBgLayout

            Icon {
                anchors.centerIn: parent
                name: "BarsOutlined"
                size: control.__t.fontSizeXL
                color: control.__light ? control.__t.colorText : control.__t.colorTextLightSolid
            }
            Rectangle {
                anchors.fill: parent
                radius: control.__t.borderRadiusLG
                color: zeroArea.containsMouse ? Qt.rgba(1, 1, 1, 0.2) : "transparent"
                Behavior on color {
                    ColorAnimation { duration: control.__t.motionDurationSlow }
                }
            }
            MouseArea {
                id: zeroArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: control.__toggle()
            }
        }
    }
}
