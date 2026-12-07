// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Feedback"
    description: "Alert, the message and notification APIs (MessageHost, NotificationHost), FloatButton and "
               + "the Layout pieces. Messages and notifications below live in framed demo areas; the buttons "
               + "open more of them."

    readonly property var types: ["success", "info", "warning", "error"]

    // A framed area that hosts messages, notifications or floating buttons.
    component DemoArea: Rectangle {
        width: parent ? parent.width : 0
        radius: page.Ant.token.borderRadiusLG
        color: page.Ant.token.colorFillQuaternary
        border.width: page.Ant.token.lineWidth
        border.color: page.Ant.token.colorBorderSecondary
        clip: true
    }

    AntExample {
        title: "Alert types"
        description: "type is success, info (the default), warning or error."
        ColumnLayout {
            width: parent.width
            spacing: 16
            Repeater {
                model: page.types
                delegate: Alert {
                    required property string modelData
                    Layout.fillWidth: true
                    type: modelData
                    title: modelData.charAt(0).toUpperCase() + modelData.slice(1) + " Text"
                }
            }
        }
    }

    AntExample {
        title: "Icon and description"
        description: "showIcon adds the type's icon; a description makes the title larger and the icon 24px."
        ColumnLayout {
            width: parent.width
            spacing: 16
            Repeater {
                model: page.types
                delegate: Alert {
                    required property string modelData
                    Layout.fillWidth: true
                    type: modelData
                    showIcon: true
                    title: modelData.charAt(0).toUpperCase() + modelData.slice(1) + " Tips"
                }
            }
            Repeater {
                model: page.types
                delegate: Alert {
                    required property string modelData
                    Layout.fillWidth: true
                    type: modelData
                    showIcon: true
                    title: modelData.charAt(0).toUpperCase() + modelData.slice(1) + " Tips"
                    description: "Detailed description and advice about the " + modelData
                                 + " copywriting. It wraps onto several lines when the alert is narrow."
                }
            }
        }
    }

    AntExample {
        title: "Closable, banner, action and variants"
        description: "closable adds the close button and collapses the alert; banner is a full-width bar; "
                   + "action holds buttons; Ant.variant: Ant.Filled drops the border; icon picks another icon."
        ColumnLayout {
            width: parent.width
            spacing: 16
            Alert {
                Layout.fillWidth: true
                type: "warning"
                closable: true
                title: "Warning text, closable. Click the cross to collapse it."
            }
            Alert {
                Layout.fillWidth: true
                type: "error"
                closable: true
                showIcon: true
                title: "Error Text"
                description: "Error description, with a close button in the top right corner."
            }
            Alert {
                Layout.fillWidth: true
                banner: true
                title: "A banner: warning type with an icon, no border and no radius."
            }
            Alert {
                Layout.fillWidth: true
                type: "success"
                showIcon: true
                closable: true
                title: "Success with an action"
                action: Button { text: "UNDO"; Ant.size: Ant.Small; Ant.type: Ant.Text }
            }
            Alert {
                Layout.fillWidth: true
                showIcon: true
                title: "Info with actions"
                description: "Additional description and information about copywriting."
                action: [
                    Button { text: "Accept"; Ant.size: Ant.Small; Ant.type: Ant.Primary },
                    Button { text: "Decline"; Ant.size: Ant.Small; Ant.danger: true; Ant.ghost: true }
                ]
            }
            Alert {
                Layout.fillWidth: true
                Ant.variant: Ant.Filled
                showIcon: true
                icon: "SmileOutlined"
                title: "Filled variant with a custom icon"
            }
        }
    }

    AntExample {
        title: "Message"
        description: "MessageHost { id: message } then message.success(\"…\"). These have duration 0 and stay; "
                   + "the buttons add messages that close after 3 seconds."
        ColumnLayout {
            width: parent.width
            spacing: 12
            RowLayout {
                spacing: 8
                Button { text: "Info"; onClicked: message.info("This is a normal message") }
                Button { text: "Success"; onClicked: message.success("This is a success message") }
                Button { text: "Warning"; onClicked: message.warning("This is a warning message") }
                Button { text: "Error"; onClicked: message.error("This is an error message") }
                Button {
                    text: "Loading, then done"
                    onClicked: {
                        message.loading({ key: "save", content: "Saving…", duration: 0 })
                        doneTimer.restart()
                    }
                    Timer {
                        id: doneTimer
                        interval: 1500
                        onTriggered: message.success({ key: "save", content: "Saved!", duration: 2 })
                    }
                }
            }
            DemoArea {
                Layout.fillWidth: true
                implicitHeight: 300
                MessageHost {
                    id: message
                    anchors.fill: parent
                    Component.onCompleted: {
                        message.info("This is a normal message", 0)
                        message.success("This is a success message", 0)
                        message.warning("This is a warning message", 0)
                        message.error("This is an error message", 0)
                        message.loading("Action in progress…", 0)
                    }
                }
            }
        }
    }

    AntExample {
        title: "Notification"
        description: "NotificationHost { id: notification } then notification.open({ title, description, … }). "
                   + "More than three in one corner collapse into a stack that expands on hover."
        ColumnLayout {
            width: parent.width
            spacing: 12
            RowLayout {
                spacing: 8
                Repeater {
                    model: page.types
                    delegate: Button {
                        required property string modelData
                        text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                        onClicked: notification.open({
                            type: modelData,
                            title: "Notification Title",
                            description: "This is the content of the notification. This is the content of the notification.",
                            showProgress: true
                        })
                    }
                }
                Button {
                    text: "Bottom left"
                    onClicked: notification.info({
                        placement: "bottomLeft",
                        title: "Notification bottomLeft",
                        description: "Placements: topLeft, topRight, bottomLeft, bottomRight, top and bottom."
                    })
                }
            }
            DemoArea {
                Layout.fillWidth: true
                implicitHeight: 520
                NotificationHost {
                    id: notification
                    anchors.fill: parent
                    Component.onCompleted: {
                        notification.open({
                            title: "Notification Title",
                            description: "This is the content of the notification. This is the content of the notification. This is the content of the notification.",
                            duration: 0
                        })
                        notification.success({
                            title: "Upload complete",
                            description: "3 files were uploaded to /reports.",
                            duration: 0,
                            actions: [ { text: "Undo", type: "link" }, { text: "Open folder", type: "primary" } ]
                        })
                        notification.warning({
                            placement: "bottomLeft",
                            title: "Storage almost full",
                            description: "Delete old snapshots to free up space.",
                            duration: 0
                        })
                    }
                }
            }
        }
    }

    AntExample {
        title: "FloatButton"
        description: "40px circle or square buttons with the elevated shadow; FloatButtonGroup joins square buttons "
                   + "and can hide a menu behind a trigger button."
        DemoArea {
            implicitHeight: 280
            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 32
                spacing: 40
                FloatButton { Layout.alignment: Qt.AlignBottom }
                FloatButton { Layout.alignment: Qt.AlignBottom; Ant.type: Ant.Primary; icon.name: "CustomerServiceOutlined" }
                FloatButton { Layout.alignment: Qt.AlignBottom; shape: "square"; icon.name: "QuestionCircleOutlined" }
                FloatButton { Layout.alignment: Qt.AlignBottom; shape: "square"; content: "HELP"; icon.name: "FileTextOutlined" }
                FloatButtonGroup {
                    Layout.alignment: Qt.AlignBottom
                    FloatButton { icon.name: "QuestionCircleOutlined" }
                    FloatButton { Ant.type: Ant.Primary; icon.name: "SyncOutlined" }
                }
                FloatButtonGroup {
                    Layout.alignment: Qt.AlignBottom
                    shape: "square"
                    FloatButton { icon.name: "QuestionCircleOutlined" }
                    FloatButton { }
                    FloatButton { icon.name: "SyncOutlined" }
                }
                FloatButtonGroup {
                    Layout.alignment: Qt.AlignBottom
                    trigger: "click"
                    open: true
                    icon: "CustomerServiceOutlined"
                    Ant.type: Ant.Primary
                    FloatButton { }
                    FloatButton { icon.name: "CommentOutlined" }
                }
                Item { Layout.fillWidth: true }
            }
        }
    }

    AntExample {
        title: "Layout"
        description: "LayoutHeader, LayoutSider, LayoutContent and LayoutFooter, arranged with RowLayout and "
                   + "ColumnLayout, with dark NavMenus in the header and the sider. The sider collapses with its trigger bar."
        Rectangle {
            width: parent.width
            implicitHeight: 420
            color: page.Ant.token.colorBgLayout
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                LayoutHeader {
                    Layout.fillWidth: true
                    RowLayout {
                        anchors.fill: parent
                        spacing: 24
                        Rectangle {
                            implicitWidth: 120
                            implicitHeight: 32
                            radius: page.Ant.token.borderRadius
                            color: Qt.rgba(1, 1, 1, 0.2)
                        }
                        NavMenu {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            mode: NavMenu.Horizontal
                            menuTheme: "dark"
                            selectedKeys: ["2"]
                            items: [ { key: "1", label: "nav 1" },
                                     { key: "2", label: "nav 2" },
                                     { key: "3", label: "nav 3" } ]
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 0

                    LayoutSider {
                        id: sider
                        Layout.fillHeight: true
                        collapsible: true
                        NavMenu {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.topMargin: 4
                            menuTheme: "dark"
                            inlineCollapsed: sider.collapsed
                            selectedKeys: ["user"]
                            items: [ { key: "user", label: "User", icon: "UserOutlined" },
                                     { key: "videos", label: "Videos", icon: "VideoCameraOutlined" },
                                     { key: "uploads", label: "Uploads", icon: "UploadOutlined" } ]
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        LayoutContent {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            padding: 24
                            Rectangle {
                                anchors.fill: parent
                                radius: page.Ant.token.borderRadiusLG
                                color: page.Ant.token.colorBgContainer
                                Label {
                                    anchors.centerIn: parent
                                    text: "Content"
                                    color: page.Ant.token.colorTextSecondary
                                }
                            }
                        }
                        LayoutFooter {
                            Layout.fillWidth: true
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Facet ©2026 · LayoutFooter"
                                color: page.Ant.token.colorTextSecondary
                            }
                        }
                    }
                }
            }
        }
    }
}
