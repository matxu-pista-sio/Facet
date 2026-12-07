// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design FloatButton.Group: several FloatButtons stacked vertically.
//
//     FloatButtonGroup {
//         anchors.right: parent.right; anchors.bottom: parent.bottom
//         anchors.rightMargin: 24; anchors.bottomMargin: 48
//         shape: "square"
//         FloatButton { icon.name: "QuestionCircleOutlined" }
//         FloatButton { icon.name: "SyncOutlined" }
//         BackTop { target: page }
//     }
//     FloatButtonGroup {                       // a menu behind a trigger button
//         trigger: "click"                     // or "hover"
//         icon: "CustomerServiceOutlined"
//         Ant.type: Ant.Primary
//         FloatButton { icon.name: "CommentOutlined" }
//         FloatButton { }
//     }
//
// Circle groups keep each button's shadow, 16px apart. Square groups join the
// buttons into one list with a single shadow and dividers. With a trigger the
// list opens above the trigger button, sliding in over motionDurationSlow.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property string shape: "circle"
    // "" (always open), "click" or "hover".
    property string trigger
    property bool open: false
    // Trigger button icon and the icon it shows while open.
    property string icon: "FileTextOutlined"
    property string closeIcon: "CloseOutlined"
    property string content
    default property alias buttons: list.data

    readonly property AntToken __t: Ant.token
    readonly property bool __hasTrigger: trigger.length > 0
    readonly property bool __joined: shape === "square"
    readonly property bool __expanded: !__hasTrigger || open
    // 0 closed, 1 open: the list fades and slides up by one button size.
    property real __openness: __expanded ? 1 : 0

    implicitWidth: __t.controlHeightLG
    implicitHeight: __hasTrigger ? triggerButton.height : list.height

    Behavior on __openness {
        NumberAnimation { duration: root.__t.motionDurationSlow }
    }

    function __configure() {
        const items = []
        for (let i = 0; i < list.children.length; ++i) {
            const button = list.children[i] as FloatButton
            if (button && button.visible)
                items.push(button)
        }
        for (let i = 0; i < items.length; ++i) {
            const button = items[i]
            button.shape = root.shape
            button.individual = !root.__joined
            const radius = root.__joined ? root.__t.borderRadiusLG : button.__radius
            button.topRadius = root.__joined && i > 0 ? 0 : radius
            button.bottomRadius = root.__joined && i < items.length - 1 ? 0 : radius
            button.divider = root.__joined && i < items.length - 1
        }
    }
    onShapeChanged: __configure()

    HoverHandler {
        enabled: root.trigger === "hover"
        onHoveredChanged: root.open = hovered
    }

    Item {
        id: listHolder
        width: list.width
        height: list.height
        y: root.__hasTrigger ? -(height + root.__t.padding) + (1 - root.__openness) * root.__t.controlHeightLG : 0
        opacity: root.__openness
        visible: opacity > 0

        BoxShadow {
            visible: root.__joined
            anchors.fill: parent
            layers: root.__t.boxShadowSecondary
            radius: root.__t.borderRadiusLG
        }
        Column {
            id: list
            spacing: root.__joined ? 0 : root.__t.padding
            onChildrenChanged: root.__configure()
            onHeightChanged: Qt.callLater(root.__configure)
        }
    }

    FloatButton {
        id: triggerButton
        visible: root.__hasTrigger
        shape: root.shape
        content: root.content
        icon.name: root.open ? root.closeIcon : root.icon
        Ant.type: root.Ant.type
        onClicked: {
            if (root.trigger === "click")
                root.open = !root.open
        }
    }
}
