// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Drawer: a colorBgElevated panel with the boxShadowDrawer* shadow of
// its edge, an optional header (close button, then the title, a colorSplit
// line below), paddingLG around the content, and antd's 300ms slide with a
// fade over a colorBgMask mask. It is 378px wide (or tall, for top / bottom
// drawers) and spans the window along its edge unless sized otherwise.
//
//     Drawer {
//         title: "Basic Drawer"
//         edge: Qt.RightEdge
//         Label { text: "Some contents..." }
//     }
//
// `title` and `closable` are Facet.Ant additions (antd's props of the same
// name): they work with `import QtQuick.Controls`, and `import Facet.Ant`
// also makes them known to qmllint.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Drawer {
    id: control

    // Header title; the header shows when there is a title or a close button.
    property string title
    // Show the close button in the header (antd `closable`).
    property bool closable: true

    readonly property AntToken __t: Ant.token
    readonly property bool __horizontal: edge === Qt.LeftEdge || edge === Qt.RightEdge
    readonly property bool __hasHeader: title.length > 0 || closable
    readonly property real __titleHeight: Math.round(__t.fontSizeLG * __t.lineHeightLG)
    readonly property real __headerHeight: __hasHeader ? 2 * __t.padding + __titleHeight + __t.lineWidth : 0
    // CSS `ease`, antd's drawer transition timing.
    readonly property list<real> __ease: [0.25, 0.1, 0.25, 1, 1, 1]

    parent: T.Overlay.overlay

    implicitWidth: __horizontal ? 378 : (parent ? parent.width : 378)
    implicitHeight: __horizontal ? (parent ? parent.height : 378) : 378

    // Popups attach to their window's Ant object, so a seed set on an item
    // (theme, primary color, ...) would not reach them. Follow the item the
    // popup belongs to instead; a binding on the popup itself still wins.
    Ant.theme: parent ? parent.Ant.theme : Ant.System
    Ant.compact: parent ? parent.Ant.compact : false
    Ant.primaryColor: parent ? parent.Ant.primaryColor : Colors.blue[5]
    Ant.borderRadius: parent ? parent.Ant.borderRadius : 6
    Ant.infoColor: parent ? parent.Ant.infoColor : "#1677ff"
    Ant.successColor: parent ? parent.Ant.successColor : "#52c41a"
    Ant.warningColor: parent ? parent.Ant.warningColor : "#faad14"
    Ant.errorColor: parent ? parent.Ant.errorColor : "#ff4d4f"
    Ant.fontSize: parent ? parent.Ant.fontSize : 14
    Ant.controlHeight: parent ? parent.Ant.controlHeight : 32
    Ant.size: parent ? parent.Ant.size : Ant.Middle
    Ant.wave: parent ? parent.Ant.wave : true

    topPadding: SafeArea.margins.top + __headerHeight + __t.paddingLG
    leftPadding: SafeArea.margins.left + __t.paddingLG
    rightPadding: SafeArea.margins.right + __t.paddingLG
    bottomPadding: SafeArea.margins.bottom + __t.paddingLG
    font.pixelSize: __t.fontSize

    enter: Transition {
        NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        NumberAnimation { property: "opacity"; from: 0.7; to: 1; duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    exit: Transition {
        NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        NumberAnimation { property: "opacity"; from: 1; to: 0.7; duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }

    background: Item {
        OverlaySurface {
            anchors.fill: parent
            color: control.__t.colorBgElevated
            radius: 0
            layers: control.edge === Qt.LeftEdge ? control.__t.boxShadowDrawerLeft
                  : control.edge === Qt.RightEdge ? control.__t.boxShadowDrawerRight
                  : control.edge === Qt.TopEdge ? control.__t.boxShadowDrawerUp
                  : control.__t.boxShadowDrawerDown
        }

        // Header: padding 16 24, the close button, then the title.
        Item {
            visible: control.__hasHeader
            y: SafeArea.margins.top
            width: parent.width
            height: control.__headerHeight

            Row {
                x: control.mirrored ? parent.width - width - control.__t.paddingLG : control.__t.paddingLG
                y: control.__t.padding
                height: control.__titleHeight
                spacing: control.__t.marginXS
                layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

                OverlayCloseButton {
                    visible: control.closable
                    anchors.verticalCenter: parent.verticalCenter
                    boxSize: control.__t.fontSizeLG + control.__t.paddingXS
                    onClicked: control.close()
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, control.width - 2 * control.__t.paddingLG
                                    - (control.closable ? control.__t.fontSizeLG + control.__t.paddingXS + control.__t.marginXS : 0))
                    text: control.title
                    elide: Text.ElideRight
                    color: control.__t.colorText
                    font.pixelSize: control.__t.fontSizeLG
                    font.weight: control.__t.fontWeightStrong
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: control.__t.lineWidth
                color: control.__t.colorSplit
            }
        }
    }

    T.Overlay.modal: Rectangle {
        color: control.__t.colorBgMask
    }
    T.Overlay.modeless: Rectangle {
        color: "transparent"
    }
}
