// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Progress (type "line").
//
//     ProgressBar { value: 0.3 }                              // 30%, with the "30%" info
//     ProgressBar { value: 0.5; Ant.status: Ant.Validating }  // antd status "active": shine
//     ProgressBar { value: 0.7; Ant.status: Ant.Error }       // "exception": red, close icon
//     ProgressBar { value: 1 }                                // 100% turns "success" by itself
//     ProgressBar { indeterminate: true }                     // full track with the shine
//     ProgressBar { value: 0.3; Ant.size: Ant.Small }         // 6px, 12px text
//
// The rail is colorFillSecondary, the track colorInfo (antd's default
// Progress color: it follows the `colorInfo` seed, not colorPrimary),
// colorSuccess or colorError. Facet additions: `showInfo` (default true, like
// antd) hides the percentage or status icon, and `infoText` replaces the
// percentage text. They work at run time with `import QtQuick.Controls`;
// `import Facet.Ant` also makes them known to qmllint.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ProgressBar {
    id: control

    property bool showInfo: true
    property string infoText

    readonly property AntToken __t: Ant.token
    readonly property bool __small: Ant.size === Ant.Small
    readonly property real __stroke: __small ? 6 : 8
    readonly property int __percent: Math.round(position * 100)
    // antd: an unset status becomes "success" at 100%.
    readonly property int __status: Ant.status !== Ant.NoStatus ? Ant.status
                                  : (!indeterminate && position >= 1 ? Ant.Success : Ant.NoStatus)
    readonly property bool __active: indeterminate || __status === Ant.Validating
    readonly property color __trackColor: __status === Ant.Success ? __t.colorSuccess
                                        : __status === Ant.Error ? __t.colorError : __t.colorInfo

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    font.pixelSize: __small ? __t.fontSizeSM : __t.fontSize

    contentItem: Item {
        implicitWidth: 200
        implicitHeight: Math.max(control.__stroke, info.visible ? Math.ceil(control.font.pixelSize * control.__t.lineHeight) : 0)

        // The rail, then the info on the right with a marginXS gap.
        Rectangle {
            id: rail
            x: control.mirrored && info.visible ? info.width + control.__t.marginXS : 0
            width: parent.width - (info.visible ? info.width + control.__t.marginXS : 0)
            height: control.__stroke
            anchors.verticalCenter: parent.verticalCenter
            radius: height / 2
            color: control.__t.colorFillSecondary

            Rectangle {
                id: track
                readonly property real fraction: control.indeterminate ? 1 : control.position
                x: control.mirrored ? rail.width - width : 0
                width: fraction > 0 ? Math.max(height, fraction * rail.width) : 0
                height: rail.height
                radius: rail.radius
                color: control.__trackColor
                Behavior on width {
                    NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
                }
                Behavior on color { ColorAnimation { duration: control.__t.motionDurationSlow } }

                // antd's "active" shine (antProgressActive keyframes): a
                // colorBgContainer overlay that sweeps in from -100% while
                // fading out, every 2.4s with motionEaseOutQuint.
                Rectangle {
                    id: shine
                    property real k: 0
                    readonly property real w: track.width
                    readonly property real leftEdge: -w / 2 + w * k / 2
                    readonly property real rightEdge: leftEdge + w * k
                    visible: control.__active && control.visible && rightEdge > Math.max(0, leftEdge)
                    x: Math.max(0, leftEdge)
                    width: Math.min(w, rightEdge) - x
                    height: track.height
                    radius: track.radius
                    color: control.__t.colorBgContainer
                    opacity: 0

                    SequentialAnimation {
                        running: control.__active && control.visible
                        loops: Animation.Infinite
                        onStopped: shine.opacity = 0
                        ParallelAnimation {
                            NumberAnimation { target: shine; property: "k"; to: 0; duration: 0 }
                            NumberAnimation { target: shine; property: "opacity"; from: 0.1; to: 0.5; duration: 480; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
                        }
                        ParallelAnimation {
                            NumberAnimation { target: shine; property: "k"; from: 0; to: 1; duration: 1920; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
                            NumberAnimation { target: shine; property: "opacity"; from: 0.5; to: 0; duration: 1920; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
                        }
                    }
                }
            }
        }

        // "30%", or the status icon (CheckCircleFilled / CloseCircleFilled).
        Item {
            id: info
            readonly property bool showIcon: control.infoText.length === 0
                                             && (control.__status === Ant.Success || control.__status === Ant.Error)
            visible: control.showInfo && !control.indeterminate
            x: control.mirrored ? 0 : parent.width - width
            anchors.verticalCenter: parent.verticalCenter
            width: showIcon ? statusIcon.width : infoLabel.implicitWidth
            height: Math.max(statusIcon.height, infoLabel.implicitHeight)

            Icon {
                id: statusIcon
                visible: info.showIcon
                anchors.verticalCenter: parent.verticalCenter
                name: control.__status === Ant.Error ? "CloseCircleFilled" : "CheckCircleFilled"
                size: control.font.pixelSize
                color: control.__status === Ant.Error ? control.__t.colorError : control.__t.colorSuccess
            }
            Text {
                id: infoLabel
                visible: !info.showIcon
                anchors.verticalCenter: parent.verticalCenter
                text: control.infoText.length > 0 ? control.infoText : control.__percent + "%"
                font: control.font
                color: control.__status === Ant.Error ? control.__t.colorError
                     : control.__status === Ant.Success ? control.__t.colorSuccess : control.__t.colorText
            }
        }
    }
}
