// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// GroupBox drawn as an antd Card with a title (card/style): a 1px
// colorBorderSecondary frame with borderRadiusLG corners on colorBgContainer,
// a 56px head (headerHeight: fontSizeLG * lineHeightLG + 2 * padding) with the
// title in fontSizeLG / fontWeightStrong colorTextHeading 24px in, a 1px rule
// under it that the body overlaps (antd's margin-bottom: -1px), and a 24px
// body padding.
//
//     GroupBox {
//         title: "Default size card"
//         ColumnLayout { Label { text: "Card content" } Label { text: "Card content" } }
//     }
//     GroupBox { title: "Small size card"; Ant.size: Ant.Small; Label { text: "Card content" } }
//     GroupBox { title: "Borderless"; Ant.variant: Ant.Borderless; Label { text: "Card content" } }
//
// Ant.size: Ant.Small is antd's size="small" (38px head, 12px paddings);
// Ant.variant: Ant.Borderless drops the frame for boxShadowTertiary. Without
// a title there is no head. For a card with an extra, cover or actions, use
// the Card component.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.GroupBox {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property bool __small: Ant.size === Ant.Small
    readonly property bool __borderless: Ant.variant === Ant.Borderless
    readonly property bool __hasTitle: title.length > 0
    readonly property real __border: __borderless ? 0 : __t.lineWidth
    // card token: headerHeight / headerHeightSM, headerPadding / headerPaddingSM, bodyPadding / bodyPaddingSM.
    readonly property real __headerHeight: __small ? __t.fontSize * __t.lineHeight + 2 * __t.paddingXS
                                                   : __t.fontSizeLG * __t.lineHeightLG + 2 * __t.padding
    readonly property real __headerPadding: __small ? 12 : __t.paddingLG
    readonly property real __bodyPadding: __small ? 12 : __t.paddingLG

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            implicitLabelWidth + 2 * (__border + __headerPadding))
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    spacing: 0
    leftPadding: __border + __bodyPadding
    rightPadding: __border + __bodyPadding
    bottomPadding: __border + __bodyPadding
    // The head is headerHeight tall including its rule, which the body overlaps.
    topPadding: __border + (__hasTitle ? __headerHeight - __t.lineWidth : 0) + __bodyPadding

    font.pixelSize: __t.fontSize

    label: Text {
        x: control.__border + control.__headerPadding
        y: control.__border
        width: control.width - 2 * (control.__border + control.__headerPadding)
        height: control.__headerHeight - control.__t.lineWidth
        visible: control.__hasTitle
        text: control.title
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
        color: control.enabled ? control.__t.colorTextHeading : control.__t.colorTextDisabled
        font.family: control.font.family
        font.pixelSize: control.__small ? control.__t.fontSize : control.__t.fontSizeLG
        font.weight: control.__t.fontWeightStrong
    }

    background: Item {
        implicitWidth: 2 * (control.__border + control.__bodyPadding)
        implicitHeight: 2 * (control.__border + control.__bodyPadding)

        BoxShadow {
            anchors.fill: parent
            visible: control.__borderless
            radius: control.__t.borderRadiusLG
            layers: control.__t.boxShadowTertiary
        }
        Rectangle {
            anchors.fill: parent
            radius: control.__t.borderRadiusLG
            color: control.__t.colorBgContainer
            border.width: control.__border
            border.color: control.__t.colorBorderSecondary
        }
        // The head's bottom rule.
        Rectangle {
            visible: control.__hasTitle
            x: control.__border
            y: control.__border + control.__headerHeight - height
            width: parent.width - 2 * control.__border
            height: control.__t.lineWidth
            color: control.__t.colorBorderSecondary
        }
    }
}
