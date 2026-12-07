// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One notice of a FeedbackNoticeList: an antd message (icon + text pill) or
// an antd notification card (icon, title, description, actions, close
// button, optional progress bar). It owns its motion and its timer, which
// pauses while the notice (or, in a stack, the list) is hovered.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: notice

    required property FeedbackNoticeList list
    required property int index
    required property string key
    required property string type
    required property string title
    required property string content
    required property string description
    required property string icon
    required property bool closable
    required property real duration
    required property bool showProgress
    required property bool pauseOnHover
    required property string actions
    required property bool leaving
    required property int revision

    // 0 for the newest notice of the list, 1 for the one before, ...
    property int stackIndex: 0

    readonly property AntToken __t: Ant.token
    readonly property bool __message: list.kind === "message"
    readonly property bool __top: !list.placement.startsWith("bottom")
    readonly property bool __center: list.placement === "top" || list.placement === "bottom"
    readonly property bool __left: list.placement.endsWith("Left")
    readonly property bool __collapsed: !list.expanded
    readonly property real __distance: list.__positions[index] ?? 0
    readonly property real __maxWidth: Math.max(0, list.width - 2 * list.edgeMargin)
    readonly property var __actions: actions.length > 0 ? JSON.parse(actions) : []
    readonly property string __typeIcon: type === "success" ? "CheckCircleFilled"
                                       : type === "info" ? "InfoCircleFilled"
                                       : type === "warning" ? "ExclamationCircleFilled"
                                       : type === "error" ? "CloseCircleFilled"
                                       : type === "loading" ? "LoadingOutlined" : ""
    readonly property string __iconName: icon.length > 0 ? icon : __typeIcon
    readonly property color __iconColor: type === "success" ? __t.colorSuccess
                                       : type === "warning" ? __t.colorWarning
                                       : type === "error" ? __t.colorError : __t.colorInfo

    // Motion: 0 is the enter / leave state (transparent, motionOffset away), 1 in place.
    property real __motion: 0
    property bool __placed: false
    // Collapsed stack: older notices shrink by 6% per step (at most 2 steps).
    property real __scale: __collapsed ? 1 - Math.min(stackIndex, 2) * 0.06 : 1
    // Fraction of the duration still left.
    property real __remaining: 1
    readonly property bool __paused: pauseOnHover && (hover.hovered || (list.stack && list.listHovered))

    width: list.noticeWidth > 0 ? Math.min(list.noticeWidth, __maxWidth)
                                : Math.min(card.implicitWidth, __maxWidth)
    height: card.implicitHeight
    x: __center ? Math.round((list.width - width) / 2)
                : __left ? list.edgeMargin : list.width - list.edgeMargin - width
    y: __top ? list.offset + __distance : list.height - list.offset - __distance - height
    z: list.notices.count - stackIndex
    opacity: __motion * (__collapsed && stackIndex >= list.stackThreshold ? 0 : 1)
    enabled: !leaving

    transform: [
        Scale {
            origin.x: notice.width / 2
            origin.y: notice.__top ? notice.height : 0
            xScale: notice.__scale
            yScale: notice.__scale
        },
        Translate {
            x: (1 - notice.__motion) * (notice.__center ? 0 : notice.__left ? -notice.list.motionOffset : notice.list.motionOffset)
            y: (1 - notice.__motion) * (!notice.__center ? 0 : notice.__top ? -notice.list.motionOffset : notice.list.motionOffset)
        }
    ]

    Behavior on y {
        enabled: notice.__placed
        NumberAnimation { duration: notice.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: notice.__t.motionEaseInOut }
    }
    Behavior on __scale {
        NumberAnimation { duration: notice.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: notice.__t.motionEaseInOut }
    }

    onHeightChanged: list.relayout()
    onLeavingChanged: {
        if (leaving) {
            timer.stop()
            enter.stop()
            leave.start()
        }
    }
    onRevisionChanged: restartTimer()
    Component.onCompleted: {
        enter.start()
        restartTimer()
        Qt.callLater(() => { notice.__placed = true })
    }
    Component.onDestruction: {
        if (hover.hovered)
            --list.__hoveredCount
    }

    function restartTimer() {
        timer.stop()
        __remaining = 1
        if (duration > 0 && !leaving)
            timer.start()
    }

    NumberAnimation {
        id: enter
        target: notice
        property: "__motion"
        to: 1
        duration: notice.__t.motionDurationMid
        easing.type: Easing.Bezier
        easing.bezierCurve: notice.__t.motionEaseInOut
    }
    NumberAnimation {
        id: leave
        target: notice
        property: "__motion"
        to: 0
        duration: notice.__t.motionDurationMid
        easing.type: Easing.Bezier
        easing.bezierCurve: notice.__t.motionEaseInOut
        onFinished: {
            const key = notice.key
            const list = notice.list
            Qt.callLater(() => {
                const i = list.notices.count > notice.index && list.notices.get(notice.index).key === key
                        ? notice.index : -1
                if (i >= 0)
                    list.notices.remove(i)
                list.noticeClosed(key)
            })
        }
    }
    NumberAnimation {
        id: timer
        target: notice
        property: "__remaining"
        from: 1
        to: 0
        duration: Math.max(1, notice.duration * 1000)
        paused: running && notice.__paused
        onFinished: notice.list.dismiss(notice.key)
    }

    HoverHandler {
        id: hover
        // Bridges the gap between notices, like antd's ::after strip.
        margin: notice.list.gap / 2
        onHoveredChanged: notice.list.__hoveredCount += hovered ? 1 : -1
    }

    Item {
        id: card
        width: notice.width
        implicitWidth: notice.__message ? messageRow.implicitWidth + 2 * notice.__t.paddingSM
                                        : notice.list.noticeWidth
        implicitHeight: notice.__message ? messageRow.implicitHeight + 2 * card.__messagePaddingV
                                         : notificationLayout.implicitHeight + 2 * notice.__t.paddingMD

        // (controlHeightLG - fontSize * lineHeight) / 2: 9px for the defaults.
        readonly property real __messagePaddingV: (notice.__t.controlHeightLG - notice.__t.fontSize * notice.__t.lineHeight) / 2
        readonly property real __bodyLine: Math.round(notice.__t.fontSize * notice.__t.lineHeight)

        BoxShadow {
            anchors.fill: parent
            layers: notice.__t.boxShadow
            radius: notice.__t.borderRadiusLG
        }
        Rectangle {
            anchors.fill: parent
            radius: notice.__t.borderRadiusLG
            color: notice.__t.colorBgElevated
        }

        // Clicks on the notice itself (antd onClick); buttons above take theirs.
        MouseArea {
            anchors.fill: parent
            onClicked: notice.list.noticeClicked(notice.key)
        }

        // ---- message: [icon] content -----------------------------------
        Row {
            id: messageRow
            visible: notice.__message
            x: notice.__t.paddingSM
            y: card.__messagePaddingV
            spacing: notice.__t.marginXS

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: notice.__iconName.length > 0
                name: notice.__iconName
                size: notice.__t.fontSizeLG
                color: notice.__iconColor
                spin: notice.type === "loading" && notice.icon.length === 0
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, notice.__maxWidth - 2 * notice.__t.paddingSM
                                - (notice.__iconName.length > 0 ? notice.__t.fontSizeLG + notice.__t.marginXS : 0))
                text: notice.content
                color: notice.__t.colorText
                font.pixelSize: notice.__t.fontSize
                wrapMode: Text.Wrap
                lineHeightMode: Text.FixedHeight
                lineHeight: card.__bodyLine
                verticalAlignment: Text.AlignVCenter
            }
        }

        // ---- notification: [icon] title / description / actions --------
        RowLayout {
            id: notificationLayout
            visible: !notice.__message
            x: notice.__t.paddingContentHorizontalLG
            y: notice.__t.paddingMD
            width: card.width - 2 * notice.__t.paddingContentHorizontalLG
            spacing: notice.__t.marginSM

            // fontSizeLG x lineHeightLG: 24px.
            Icon {
                visible: notice.__iconName.length > 0
                Layout.alignment: Qt.AlignTop
                name: notice.__iconName
                size: Math.round(notice.__t.fontSizeLG * notice.__t.lineHeightLG)
                color: notice.__iconColor
                spin: notice.type === "loading" && notice.icon.length === 0
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: notice.__t.marginXS

                Text {
                    visible: notice.title.length > 0
                    Layout.fillWidth: true
                    // Room for the close button.
                    Layout.rightMargin: notice.closable ? notice.__t.paddingLG : 0
                    text: notice.title
                    color: notice.__t.colorTextHeading
                    font.pixelSize: notice.__t.fontSizeLG
                    wrapMode: Text.Wrap
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Math.round(notice.__t.fontSizeLG * notice.__t.lineHeightLG)
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    visible: notice.description.length > 0
                    Layout.fillWidth: true
                    Layout.rightMargin: notice.closable && notice.title.length === 0 ? notice.__t.paddingLG : 0
                    text: notice.description
                    color: notice.__t.colorText
                    font.pixelSize: notice.__t.fontSize
                    wrapMode: Text.Wrap
                    lineHeightMode: Text.FixedHeight
                    lineHeight: card.__bodyLine
                    verticalAlignment: Text.AlignVCenter
                }
                Row {
                    visible: notice.__actions.length > 0
                    Layout.alignment: Qt.AlignRight
                    Layout.topMargin: notice.__t.marginSM - notice.__t.marginXS
                    spacing: notice.__t.marginXS
                    Repeater {
                        model: notice.__actions
                        delegate: Button {
                            id: actionButton
                            required property var modelData
                            required property int index
                            text: modelData.text ?? ""
                            Ant.size: Ant.Small
                            Ant.type: modelData.type === "primary" ? Ant.Primary
                                    : modelData.type === "link" ? Ant.Link
                                    : modelData.type === "text" ? Ant.Text
                                    : modelData.type === "dashed" ? Ant.Dashed : Ant.Default
                            Ant.danger: modelData.danger === true
                            onClicked: notice.list.actionTriggered(notice.key, actionButton.index)
                        }
                    }
                }
            }
        }

        // Close button: 22px (controlHeightLG x 0.55), top-right inside the padding.
        T.AbstractButton {
            id: closeButton
            visible: !notice.__message && notice.closable
            width: Math.round(notice.__t.controlHeightLG * 0.55)
            height: width
            x: card.width - notice.__t.paddingLG - width
            y: notice.__t.paddingMD
            focusPolicy: Qt.TabFocus
            Accessible.name: qsTr("Close")
            onClicked: notice.list.dismiss(notice.key)

            contentItem: Item {
                Icon {
                    anchors.centerIn: parent
                    name: "CloseOutlined"
                    color: closeButton.hovered ? notice.__t.colorIconHover : notice.__t.colorIcon
                    Behavior on color {
                        ColorAnimation { duration: notice.__t.motionDurationMid }
                    }
                }
            }
            background: Rectangle {
                radius: notice.__t.borderRadiusSM
                color: closeButton.pressed ? notice.__t.colorBgTextActive
                     : closeButton.hovered ? notice.__t.colorBgTextHover : "transparent"
                Behavior on color {
                    ColorAnimation { duration: notice.__t.motionDurationMid }
                }
                FocusOutline {
                    visible: closeButton.visualFocus
                    targetRadius: notice.__t.borderRadiusSM
                    lineWidth: notice.__t.lineWidthFocus
                    border.color: notice.__t.colorPrimaryBorder
                }
            }
        }

        // showProgress: a 2px bar along the bottom, inset by the corner radius.
        Rectangle {
            visible: !notice.__message && notice.showProgress && notice.duration > 0
            x: notice.__t.borderRadiusLG
            width: card.width - 2 * notice.__t.borderRadiusLG
            height: 2
            y: card.height - height
            radius: notice.__t.borderRadiusLG
            color: Qt.rgba(0, 0, 0, 0.04)
            Rectangle {
                width: parent.width * notice.__remaining
                height: parent.height
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: notice.__t.colorPrimaryBorderHover }
                    GradientStop { position: 1; color: notice.__t.colorPrimary }
                }
            }
        }
    }
}
