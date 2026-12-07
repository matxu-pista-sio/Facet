// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Progress, types "circle" and "dashboard".
//
//     ProgressCircle { percent: 75 }
//     ProgressCircle { percent: 70; Ant.status: Ant.Error }        // exception: red, close icon
//     ProgressCircle { percent: 100 }                              // success: green, check icon
//     ProgressCircle { percent: 75; type: "dashboard" }            // 75 degree gap at the bottom
//     ProgressCircle { percent: 60; successPercent: 30 }           // a green segment first
//     ProgressCircle { percent: 30; Ant.size: Ant.Small }          // 60px
//     ProgressCircle { percent: 40; size: 80; format: "4 / 10" }
//
// The ring follows rc-progress: a 100-unit viewBox, a stroke of
// max(3 / size * 100, 6) units with round caps, starting at 12 o'clock
// (dashboards start at the bottom gap), colorFillSecondary rail, colorInfo
// track (colorSuccess / colorError by status). The text is size * 0.15 + 6
// px colorText; sizes of 20px or less show no text.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    property real percent: 0
    property real successPercent: 0
    property string type: "circle"
    property int size: Ant.size === Ant.Small ? 60 : 120
    property real strokeWidth: Math.max(3 / size * 100, 6)
    property real gapDegree: type === "dashboard" ? 75 : 0
    property bool showInfo: true
    property string format
    property color strokeColor: __status === Ant.Success ? __t.colorSuccess
                              : __status === Ant.Error ? __t.colorError : __t.colorInfo
    property color railColor: __t.colorFillSecondary
    // antd uses the fixed preset green (#52c41a) for the success segment.
    property color successColor: Colors.green[5]

    readonly property AntToken __t: Ant.token
    readonly property real __percent: Math.max(0, Math.min(100, percent))
    readonly property real __success: Math.max(0, Math.min(__percent, successPercent))
    // antd: an unset status becomes "success" at 100%.
    readonly property int __status: Ant.status !== Ant.NoStatus ? Ant.status
                                  : (__percent >= 100 || __success >= 100 ? Ant.Success : Ant.NoStatus)
    // viewBox geometry (100 units), then pixels.
    readonly property real __scale: size / 100
    readonly property real __radius: (50 - strokeWidth / 2) * __scale
    readonly property real __stroke: strokeWidth * __scale
    readonly property real __startDeg: gapDegree > 0 ? 90 + gapDegree / 2 : -90
    readonly property real __spanDeg: 360 - gapDegree
    // rc-progress shortens round-capped segments by half a stroke.
    readonly property real __capDeg: (strokeWidth / 2) / (50 - strokeWidth / 2) * 180 / Math.PI

    function __sweep(ptg: real): real {
        let deg = ptg / 100 * __spanDeg
        if (ptg !== 100)
            deg -= __capDeg
        return Math.max(0.01, deg)
    }

    implicitWidth: size
    implicitHeight: size

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Rail.
        ShapePath {
            strokeColor: root.railColor
            strokeWidth: root.__stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.__radius; radiusY: root.__radius
                startAngle: root.__startDeg
                sweepAngle: root.gapDegree > 0 ? root.__spanDeg : 359.99
            }
        }
        // Main segment, after the success segment.
        ShapePath {
            id: mainPath
            property real ptg: root.__percent - root.__success
            strokeColor: ptg > 0 ? root.strokeColor : "transparent"
            strokeWidth: root.__stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            Behavior on ptg { NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] } }
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.__radius; radiusY: root.__radius
                startAngle: root.__startDeg + root.__success / 100 * root.__spanDeg
                sweepAngle: root.__sweep(mainPath.ptg)
            }
        }
        // Success segment from the start, drawn on top.
        ShapePath {
            id: successPath
            property real ptg: root.__success
            strokeColor: ptg > 0 ? root.successColor : "transparent"
            strokeWidth: root.__stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            Behavior on ptg { NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] } }
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.__radius; radiusY: root.__radius
                startAngle: root.__startDeg
                sweepAngle: root.__sweep(successPath.ptg)
            }
        }
    }

    // "75%", or CheckOutlined / CloseOutlined for success / exception.
    Item {
        anchors.centerIn: parent
        visible: root.showInfo && root.size > 20
        readonly property real fontSize: root.size * 0.15 + 6
        readonly property bool showIcon: root.format.length === 0
                                         && (root.__status === Ant.Success || root.__status === Ant.Error)
        width: showIcon ? statusIcon.width : label.implicitWidth
        height: showIcon ? statusIcon.height : label.implicitHeight

        Icon {
            id: statusIcon
            visible: parent.showIcon
            anchors.centerIn: parent
            name: root.__status === Ant.Error ? "CloseOutlined" : "CheckOutlined"
            size: Math.round(parent.fontSize * root.__t.fontSize / root.__t.fontSizeSM)
            color: root.__status === Ant.Error ? root.__t.colorError : root.__t.colorSuccess
        }
        Text {
            id: label
            visible: !parent.showIcon
            anchors.centerIn: parent
            text: root.format.length > 0 ? root.format : Math.round(root.__percent) + "%"
            font.pixelSize: parent.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: parent.fontSize
            color: root.__t.colorText
        }
    }
}
