// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Dialog drawn as an antd Modal: 520px wide, colorBgElevated,
// borderRadiusLG, boxShadow, 20px 24px padding, a fontSizeHeading5 /
// fontWeightStrong title, the close "X" in the top-right corner, and footer
// buttons on the right with the accept button primary. Opens with antd's
// "zoom" motion (scale 0.2 -> 1) over a colorBgMask mask.
//
//     Dialog {
//         title: "Basic Modal"
//         modal: true
//         anchors.centerIn: Overlay.overlay
//         standardButtons: Dialog.Ok | Dialog.Cancel
//         Label { text: "Some contents..." }
//     }
//
// `closable` (show the close button, antd's `closable`) is a Facet.Ant
// addition: it works with `import QtQuick.Controls`, and `import Facet.Ant`
// also makes it known to qmllint.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Dialog {
    id: control

    // Show the close button (antd `closable`).
    property bool closable: true

    // ModalConfirm shows the title in its body instead of the header.
    property bool __titleInHeader: true

    readonly property AntToken __t: Ant.token
    readonly property bool __hasTitle: __titleInHeader && title.length > 0
    readonly property bool __hasFooter: footer !== null && footer.visible
    // Header line: fontSizeHeading5 * lineHeightHeading5 (24px).
    readonly property real __titleHeight: Math.round(__t.fontSizeHeading5 * __t.lineHeightHeading5)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            implicitHeaderWidth,
                            implicitFooterWidth)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding
                             + (implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0)
                             + (implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0))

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

    // The header carries the top padding and the footer the bottom padding.
    leftPadding: __t.paddingContentHorizontalLG
    rightPadding: __t.paddingContentHorizontalLG
    topPadding: 0
    bottomPadding: __hasFooter ? 0 : __t.paddingMD
    spacing: 0
    font.pixelSize: __t.fontSize

    // antd's modal zooms in over motionDurationSlow and out over motionDurationMid.
    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.2; to: 1; duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
    }
    exit: Transition {
        NumberAnimation { property: "scale"; from: 1; to: 0.2; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
    }

    background: OverlaySurface {
        implicitWidth: 520
        color: control.__t.colorBgElevated
        radius: control.__t.borderRadiusLG
        layers: control.__t.boxShadow
    }

    header: Item {
        implicitWidth: titleText.implicitWidth + 2 * control.__t.paddingContentHorizontalLG
                       + (control.closable ? control.__t.controlHeight : 0)
        // paddingMD on top, then the title and marginXS below it.
        implicitHeight: control.__hasTitle ? control.__t.paddingMD + control.__titleHeight + control.__t.marginXS
                                           : control.__t.paddingMD

        Text {
            id: titleText
            visible: control.__hasTitle
            x: control.__t.paddingContentHorizontalLG
            y: control.__t.paddingMD
            width: parent.width - 2 * control.__t.paddingContentHorizontalLG
                   - (control.closable ? control.__t.controlHeight : 0)
            height: control.__titleHeight
            verticalAlignment: Text.AlignVCenter
            text: control.title
            elide: Text.ElideRight
            color: control.__t.colorTextHeading
            font.pixelSize: control.__t.fontSizeHeading5
            font.weight: control.__t.fontWeightStrong
        }

        // (modalHeaderHeight - controlHeight) / 2 from the top-right corner.
        OverlayCloseButton {
            readonly property real inset: (control.__t.paddingMD * 2 + control.__titleHeight - control.__t.controlHeight) / 2
            visible: control.closable
            x: control.mirrored ? inset : parent.width - width - inset
            y: inset
            onClicked: control.reject()
        }
    }

    footer: DialogButtonBox {
        visible: count > 0
    }

    T.Overlay.modal: Rectangle {
        color: control.__t.colorBgMask
    }
    T.Overlay.modeless: Rectangle {
        color: "transparent"
    }
}
