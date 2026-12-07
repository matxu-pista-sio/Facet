// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// One panel of a Collapse: a header (arrow, title, extra) and a body that
// opens and closes with a height animation (motionDurationMid).
//
//     CollapsePanel {
//         title: "Panel header"
//         expanded: true
//         extra: Icon { name: "SettingOutlined" }
//         Label { text: "Panel body" }               // the body content
//     }
//
// collapsible: "" (the whole header toggles, default), "icon" (only the
// arrow) or "disabled". showArrow: false hides the arrow.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: panel

    property string title
    property bool expanded: false
    property string collapsible: ""
    property bool showArrow: true
    // Right side of the header, e.g. an Icon or a Button.
    property Item extra: null
    default property alias content: bodyContent.data

    // The owning Collapse (the panel's parent is its Column). Untyped on
    // purpose: Collapse refers to CollapsePanel, not the other way round.
    readonly property var __column: parent
    readonly property var __collapse: __column && __column.parent && __column.parent.__isAntCollapse ? __column.parent : null
    readonly property AntToken __t: Ant.token
    readonly property bool __bordered: __collapse ? __collapse.bordered : true
    readonly property bool __ghost: __collapse ? __collapse.ghost : false
    readonly property bool __framed: __bordered && !__ghost
    readonly property bool __iconAtEnd: !!__collapse && __collapse.expandIconPosition === "end"
    readonly property bool __disabled: collapsible === "disabled" || !enabled
    readonly property bool __last: {
        const siblings = __column ? __column.children : []
        let last = null
        for (let i = siblings.length - 1; i >= 0; --i) {
            if (siblings[i].visible && siblings[i].__isAntCollapsePanel === true) {
                last = siblings[i]
                break
            }
        }
        return last === panel
    }
    readonly property bool __isAntCollapsePanel: true

    // Sizes: header padding 12 16 (small 8 12 8 8, large 16 24 16 16),
    // body padding 16 (small 12, large 24).
    readonly property int __size: Ant.size
    readonly property real __headerPadV: __size === Ant.Small ? __t.paddingXS : __size === Ant.Large ? __t.padding : __t.paddingSM
    readonly property real __headerPadStart: __size === Ant.Small ? __t.paddingXS : __t.padding
    readonly property real __headerPadEnd: __size === Ant.Small ? __t.paddingSM : __size === Ant.Large ? __t.paddingLG : __t.padding
    readonly property real __arrowExtraStart: __size === Ant.Small ? __t.paddingSM - __t.paddingXS
                                            : __size === Ant.Large ? __t.paddingLG - __t.padding : 0
    readonly property real __lineHeight: __size === Ant.Large ? __t.fontHeightLG : __t.fontHeight
    readonly property real __fontSize: __size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    readonly property real __bodyPadV: __ghost ? __t.paddingSM
                                     : !__bordered ? __t.paddingXXS
                                     : __size === Ant.Small ? __t.paddingSM : __size === Ant.Large ? __t.paddingLG : __t.padding
    readonly property real __bodyPadBottom: !__ghost && !__bordered ? __t.padding : __bodyPadV
    readonly property real __bodyPadH: __ghost || !__bordered ? 16
                                     : __size === Ant.Small ? __t.paddingSM : __size === Ant.Large ? __t.paddingLG : 16

    function toggle() {
        if (panel.__disabled)
            return
        panel.expanded = !panel.expanded
        if (panel.__collapse)
            panel.__collapse.__panelToggled(panel, panel.expanded)
    }

    width: parent ? parent.width : implicitWidth
    implicitWidth: header.implicitWidth
    implicitHeight: header.height + body.height
                    + (!__last && !__ghost ? __t.lineWidth : 0)

    // ---- Header
    T.AbstractButton {
        id: header
        width: parent.width
        height: topPadding + panel.__lineHeight + bottomPadding
        implicitWidth: leftPadding + implicitContentWidth + rightPadding
        topPadding: panel.__headerPadV
        bottomPadding: panel.__headerPadV
        leftPadding: panel.__headerPadStart
        rightPadding: panel.__headerPadEnd
        enabled: !panel.__disabled
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        font.pixelSize: panel.__fontSize
        onClicked: {
            if (panel.collapsible !== "icon")
                panel.toggle()
        }

        HoverHandler {
            cursorShape: panel.__disabled ? Qt.ForbiddenCursor
                       : panel.collapsible === "icon" ? Qt.ArrowCursor : Qt.PointingHandCursor
        }

        contentItem: Item {
            implicitWidth: (panel.showArrow ? arrow.width + panel.__t.marginSM : 0) + titleText.implicitWidth
                           + (panel.extra ? panel.extra.implicitWidth + panel.__t.marginSM : 0)
            implicitHeight: panel.__lineHeight

            // The arrow: RightOutlined (fontSizeIcon), turned 90deg when open.
            Item {
                id: arrow
                visible: panel.showArrow
                x: panel.__iconAtEnd ? parent.width - width : panel.__arrowExtraStart
                width: panel.__t.fontSizeIcon
                height: panel.__lineHeight
                Icon {
                    anchors.centerIn: parent
                    name: "RightOutlined"
                    size: panel.__t.fontSizeIcon
                    color: panel.__disabled ? panel.__t.colorTextDisabled : panel.__t.colorTextHeading
                    rotation: panel.expanded ? 90 : 0
                    Behavior on rotation {
                        NumberAnimation { duration: panel.__t.motionDurationSlow; easing.type: Easing.InOutQuad }
                    }
                }
                TapHandler {
                    enabled: panel.collapsible === "icon" && !panel.__disabled
                    cursorShape: Qt.PointingHandCursor
                    onTapped: panel.toggle()
                }
            }
            Text {
                id: titleText
                x: panel.showArrow && !panel.__iconAtEnd ? arrow.x + arrow.width + panel.__t.marginSM : 0
                width: parent.width - x
                       - (panel.showArrow && panel.__iconAtEnd ? arrow.width + panel.__t.marginSM : 0)
                       - (panel.extra ? extraHolder.width + panel.__t.marginSM : 0)
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: panel.title
                font: header.font
                color: panel.__disabled ? panel.__t.colorTextDisabled : panel.__t.colorTextHeading
                elide: Text.ElideRight
            }
            Item {
                id: extraHolder
                anchors.verticalCenter: parent.verticalCenter
                x: parent.width - width - (panel.showArrow && panel.__iconAtEnd ? arrow.width + panel.__t.marginSM : 0)
                width: panel.extra ? panel.extra.implicitWidth : 0
                height: panel.extra ? panel.extra.implicitHeight : 0
                Component.onCompleted: panel.__placeExtra()
            }
        }

        background: Item {
            FocusOutline {
                visible: header.visualFocus
                offset: -panel.__t.lineWidthFocus
                targetRadius: 0
                lineWidth: panel.__t.lineWidthFocus
                border.color: panel.__t.colorPrimaryBorder
            }
        }
    }

    function __placeExtra() {
        if (panel.extra) {
            panel.extra.parent = extraHolder
            panel.extra.anchors.centerIn = extraHolder
        }
    }
    onExtraChanged: __placeExtra()

    // ---- Body: contentBg with a colorBorder line on top (bordered),
    // transparent otherwise; the height animates.
    Item {
        id: body
        y: header.height
        width: parent.width
        height: panel.expanded ? bodyFrame.implicitHeight : 0
        clip: true
        opacity: panel.expanded ? 1 : 0
        visible: height > 0

        Behavior on height {
            NumberAnimation { duration: panel.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: panel.__t.motionEaseInOut }
        }
        Behavior on opacity {
            NumberAnimation { duration: panel.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: panel.__t.motionEaseInOut }
        }

        Rectangle {
            id: bodyFrame
            width: parent.width
            implicitHeight: (panel.__framed ? panel.__t.lineWidth : 0) + panel.__bodyPadV
                            + bodyContent.childrenRect.height + panel.__bodyPadBottom
            height: implicitHeight
            color: panel.__framed ? panel.__t.colorBgContainer : "transparent"
            bottomLeftRadius: panel.__framed && panel.__last ? panel.__t.borderRadiusLG - panel.__t.lineWidth : 0
            bottomRightRadius: bottomLeftRadius

            Rectangle {
                visible: panel.__framed
                width: parent.width
                height: panel.__t.lineWidth
                color: panel.__t.colorBorder
            }
            Item {
                id: bodyContent
                x: panel.__bodyPadH
                y: (panel.__framed ? panel.__t.lineWidth : 0) + panel.__bodyPadV
                width: parent.width - 2 * panel.__bodyPadH
                height: childrenRect.height
            }
        }
    }

    // Line between panels (bordered and borderless).
    Rectangle {
        visible: !panel.__last && !panel.__ghost
        anchors.bottom: parent.bottom
        width: parent.width
        height: panel.__t.lineWidth
        color: panel.__t.colorBorder
    }
}
