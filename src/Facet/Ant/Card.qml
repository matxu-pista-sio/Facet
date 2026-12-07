// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Card: a bordered container with an optional header, cover and
// action bar.
//
//     Card {
//         width: 300
//         title: "Default size card"
//         extra: Link { text: "More" }
//         Label { text: "Card content" }
//         Label { text: "Card content" }
//     }
//     Card { title: "Small"; Ant.size: Ant.Small; Label { text: "Card content" } }
//     Card { Ant.variant: Ant.Borderless; title: "Borderless"; Label { text: "..." } }
//     Card {
//         hoverable: true
//         cover: Image { source: "cover.png"; fillMode: Image.PreserveAspectCrop; height: 160 }
//         actions: [ Icon { name: "SettingOutlined" }, Icon { name: "EditOutlined" }, Icon { name: "EllipsisOutlined" } ]
//         CardMeta { title: "Europe Street beat"; description: "www.instagram.com" }
//     }
//
// The body stacks its children in a column (use Layout.fillWidth to stretch
// them). Ant.size: Ant.Small is antd's size="small"; Ant.variant:
// Ant.Borderless drops the border for a soft shadow. hoverable lifts the card
// on hover; clicked() fires on clicks. `loading` shows placeholder bars
// instead of the body.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: control

    property string title
    property alias extra: extraHolder.data
    property alias cover: coverHolder.data
    property alias actions: actionsRow.data
    property bool hoverable
    property bool loading
    default property alias content: body.data

    readonly property AntToken __t: Ant.token
    readonly property bool __small: Ant.size === Ant.Small
    readonly property bool __borderless: Ant.variant === Ant.Borderless
    readonly property bool __hasHead: title.length > 0 || extraHolder.children.length > 0
    readonly property bool __hasCover: coverHolder.children.length > 0
    readonly property bool __hasActions: actionsRow.children.length > 0
    readonly property real __radius: __t.borderRadiusLG
    readonly property real __bodyPadding: __small ? 12 : __t.paddingLG
    readonly property real __headPadding: __small ? 12 : __t.paddingLG

    signal clicked()

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: __borderless ? 0 : __t.lineWidth
    hoverEnabled: hoverable

    font.pixelSize: __t.fontSize

    TapHandler {
        onTapped: control.clicked()
    }

    // Mask that rounds the cover's top corners (outside the layout).
    Rectangle {
        id: coverMask
        visible: false
        layer.enabled: true
        width: coverHolder.width
        height: coverHolder.height
        topLeftRadius: control.__radius - control.__t.lineWidth
        topRightRadius: control.__radius - control.__t.lineWidth
        color: "black"
    }
    HoverHandler {
        enabled: control.hoverable
        cursorShape: Qt.PointingHandCursor
    }

    contentItem: ColumnLayout {
        spacing: 0

        // Head: title on the left, extra on the right, a rule below.
        Item {
            id: head
            visible: control.__hasHead
            Layout.fillWidth: true
            implicitWidth: titleLabel.implicitWidth + extraHolder.implicitWidth + 2 * control.__headPadding
                           + (extraHolder.children.length > 0 ? control.__t.marginXS : 0)
            implicitHeight: control.__small
                            ? control.__t.fontSize * control.__t.lineHeight + control.__t.paddingXS * 2
                            : control.__t.fontSizeLG * control.__t.lineHeightLG + control.__t.padding * 2

            Text {
                id: titleLabel
                anchors.left: parent.left
                anchors.right: extraHolder.left
                anchors.leftMargin: control.__headPadding
                anchors.rightMargin: extraHolder.children.length > 0 ? control.__t.marginXS : 0
                anchors.verticalCenter: parent.verticalCenter
                text: control.title
                elide: Text.ElideRight
                color: control.__t.colorTextHeading
                font.pixelSize: control.__small ? control.__t.fontSize : control.__t.fontSizeLG
                font.weight: control.__t.fontWeightStrong
            }
            Row {
                id: extraHolder
                anchors.right: parent.right
                anchors.rightMargin: control.__headPadding
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: control.__t.lineWidth
                color: control.__t.colorBorderSecondary
            }
        }

        // Cover: full width, top corners rounded when there is no head.
        Item {
            id: coverHolder
            visible: control.__hasCover
            Layout.fillWidth: true
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            onWidthChanged: {
                for (let i = 0; i < children.length; ++i)
                    children[i].width = width
            }
            // Round the cover's top corners when it starts the card.
            layer.enabled: !control.__hasHead
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: coverMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.margins: control.__bodyPadding
            spacing: 0
            visible: !control.loading
        }

        // loading: four placeholder bars like antd's active Skeleton.
        ColumnLayout {
            visible: control.loading
            Layout.fillWidth: true
            Layout.margins: control.__bodyPadding
            spacing: control.__t.marginSM
            Repeater {
                model: [0.38, 1, 1, 0.61]
                delegate: Rectangle {
                    required property real modelData
                    Layout.preferredWidth: (control.availableWidth - 2 * control.__bodyPadding) * modelData
                    implicitHeight: control.__t.fontSize + 2
                    radius: control.__t.borderRadiusSM
                    color: control.__t.colorFillContent
                    SequentialAnimation on opacity {
                        running: control.loading && control.visible
                        loops: Animation.Infinite
                        NumberAnimation { from: 1; to: 0.45; duration: 700; easing.type: Easing.InOutQuad }
                        NumberAnimation { from: 0.45; to: 1; duration: 700; easing.type: Easing.InOutQuad }
                    }
                }
            }
        }

        // Actions: equal columns split by 1px rules, on a top rule.
        Item {
            visible: control.__hasActions
            Layout.fillWidth: true
            implicitHeight: 2 * control.__t.paddingSM + Math.round(control.__t.fontSize * control.__t.lineHeight)
                            + control.__t.lineWidth

            Rectangle {
                width: parent.width
                height: control.__t.lineWidth
                color: control.__t.colorBorderSecondary
            }
            Item {
                id: actionsRow
                y: control.__t.lineWidth
                width: parent.width
                height: parent.height - y

                readonly property real cell: children.length > 0 ? width / children.length : 0

                onChildrenChanged: layoutActions()
                onWidthChanged: layoutActions()
                function layoutActions() {
                    // Center each action in its cell; antd colors them colorTextDescription.
                    for (let i = 0; i < children.length; ++i) {
                        const item = children[i]
                        const index = i
                        item.x = Qt.binding(() => index * actionsRow.cell + (actionsRow.cell - item.width) / 2)
                        item.y = Qt.binding(() => (actionsRow.height - item.height) / 2)
                        const icon = item as Icon
                        if (icon)
                            icon.color = Qt.binding(() => control.__t.colorTextDescription)
                    }
                }
            }
            Repeater {
                model: Math.max(0, actionsRow.children.length - 1)
                delegate: Rectangle {
                    required property int index
                    x: (index + 1) * actionsRow.cell
                    y: actionsRow.y + control.__t.paddingSM
                    width: control.__t.lineWidth
                    height: Math.round(control.__t.fontSize * control.__t.lineHeight)
                    color: control.__t.colorBorderSecondary
                }
            }
        }
    }

    background: Item {
        BoxShadow {
            anchors.fill: parent
            visible: control.__borderless || (control.hoverable && control.hovered)
            radius: control.__radius
            layers: control.hoverable && control.hovered ? control.__t.boxShadowCard : control.__t.boxShadowTertiary
        }
        Rectangle {
            anchors.fill: parent
            radius: control.__radius
            color: control.__t.colorBgContainer
            border.width: control.__borderless ? 0 : control.__t.lineWidth
            border.color: control.hoverable && control.hovered ? "transparent" : control.__t.colorBorderSecondary

            Behavior on border.color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }
}
