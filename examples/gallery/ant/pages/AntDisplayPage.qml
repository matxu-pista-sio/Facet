// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Display"
    description: "Ant Design's data display components that Qt Quick Controls does not have: Typography "
               + "(Title, Typography, Paragraph, Link), Divider, Tag, Badge, Avatar, Card, Statistic, Empty and Result, "
               + "and Qt's GroupBox and SwipeDelegate drawn as an antd Card and list row."

    AntExample {
        title: "Typography"
        description: "Title levels 1–5; Typography is antd's Typography.Text (QtQuick already has a Text type)."

        ColumnLayout {
            width: page.width - 112
            spacing: 4

            RowLayout {
                spacing: 24
                Title { text: "h1. Ant Design" }
                Title { level: 2; text: "h2. Ant Design" }
                Title { level: 3; text: "h3. Ant Design" }
            }
            RowLayout {
                spacing: 24
                Title { level: 4; text: "h4. Ant Design" }
                Title { level: 5; text: "h5. Ant Design" }
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 12
                spacing: 12
                Typography { text: "Ant Design (default)" }
                Typography { text: "Ant Design (secondary)"; type: Typography.Secondary }
                Typography { text: "Ant Design (success)"; type: Typography.Success }
                Typography { text: "Ant Design (warning)"; type: Typography.Warning }
                Typography { text: "Ant Design (danger)"; type: Typography.Danger }
                Typography { text: "Ant Design (disabled)"; disabled: true }
                Typography { text: "Ant Design (mark)"; mark: true }
                Typography { text: "Ant Design (code)"; code: true }
                Typography { text: "Ant Design (keyboard)"; keyboard: true }
                Typography { text: "Ant Design (underline)"; underline: true }
                Typography { text: "Ant Design (delete)"; deleted: true }
                Typography { text: "Ant Design (strong)"; strong: true }
                Typography { text: "Ant Design (italic)"; italic: true }
                Typography { text: "Copy me"; copyable: true }
                Link { text: "Ant Design (Link)"; href: "https://ant.design" }
                Link { text: "Disabled link"; enabled: false }
            }
            Paragraph {
                Layout.fillWidth: true
                Layout.topMargin: 12
                text: "Ant Design, a design language for background applications, is refined by Ant UED Team. "
                      + "Ant Design aims to uniform the user interface specs for internal background projects, "
                      + "lower the unnecessary cost of design differences and implementation and liberate the "
                      + "resources of design and front-end development."
            }
            Paragraph {
                Layout.preferredWidth: 420
                rows: 2
                type: Typography.Secondary
                text: "Paragraph with rows: 2. In the process of internal desktop applications development, many "
                      + "different design specs and implementations would be involved, which might cause designers "
                      + "and developers difficulties and duplication and reduce the efficiency of development."
            }
        }
    }

    AntExample {
        title: "Divider"
        description: "Horizontal with an optional title (left, center, right), plain and dashed; vertical between inline items."

        ColumnLayout {
            width: page.width - 112
            spacing: 0
            Paragraph { Layout.fillWidth: true; text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit."; bottomMargin: 0 }
            Divider { Layout.fillWidth: true }
            Paragraph { Layout.fillWidth: true; text: "Sed nonne merninisti licere mihi ista probare."; bottomMargin: 0 }
            Divider { Layout.fillWidth: true; dashed: true }
            Divider { Layout.fillWidth: true; text: "Text" }
            Divider { Layout.fillWidth: true; text: "Left Text"; titlePlacement: Qt.AlignLeft }
            Divider { Layout.fillWidth: true; text: "Right Text"; titlePlacement: Qt.AlignRight }
            Divider { Layout.fillWidth: true; text: "Plain Text"; plain: true }
            RowLayout {
                spacing: 0
                Typography { text: "Text" }
                Divider { orientation: Qt.Vertical }
                Link { text: "Link" }
                Divider { orientation: Qt.Vertical }
                Link { text: "Link" }
            }
        }
    }

    AntExample {
        title: "Tag"
        description: "Filled by default as in antd 6; variant Ant.Outlined or Ant.Solid; preset, status and custom colors; closable."

        ColumnLayout {
            spacing: 12
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Tag { text: "Tag 1" }
                Tag { text: "Outlined"; variant: Ant.Outlined }
                Tag { text: "Solid"; variant: Ant.Solid }
                Tag { text: "Closable"; closable: true }
                Tag { text: "Link"; icon.name: "LinkOutlined" }
                Tag { text: "Disabled"; enabled: false }
            }
            Repeater {
                model: [Ant.Filled, Ant.Outlined, Ant.Solid]
                delegate: Flow {
                    id: presetRow
                    required property int modelData
                    Layout.preferredWidth: page.width - 112
                    spacing: 8
                    Repeater {
                        model: ["magenta", "red", "volcano", "orange", "gold", "lime", "green", "cyan", "blue", "geekblue", "purple"]
                        delegate: Tag {
                            required property string modelData
                            text: modelData
                            color: modelData
                            variant: presetRow.modelData
                        }
                    }
                }
            }
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Tag { text: "success"; color: "success"; icon.name: "CheckCircleOutlined" }
                Tag { text: "processing"; color: "processing"; icon.name: "SyncOutlined" }
                Tag { text: "error"; color: "error"; icon.name: "CloseCircleOutlined" }
                Tag { text: "warning"; color: "warning"; icon.name: "ExclamationCircleOutlined" }
                Tag { text: "success"; color: "success"; variant: Ant.Outlined }
                Tag { text: "processing"; color: "processing"; variant: Ant.Solid }
                Tag { text: "#f50"; color: "#f50" }
                Tag { text: "#2db7f5"; color: "#2db7f5"; variant: Ant.Solid }
                Tag { text: "#87d068"; color: "#87d068"; variant: Ant.Outlined }
                Tag { text: "#108ee9"; color: "#108ee9"; variant: Ant.Solid; closable: true }
            }
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Typography { text: "Categories:" }
                Repeater {
                    model: ["Movies", "Books", "Music", "Sports"]
                    delegate: CheckableTag {
                        required property string modelData
                        required property int index
                        text: modelData
                        checked: index === 1
                    }
                }
            }
        }
    }

    AntExample {
        title: "Badge"
        description: "Counts and dots on the corner of a child, standalone counts, overflow, small size, colors, and status dots."

        ColumnLayout {
            spacing: 24
            RowLayout {
                spacing: 28
                Badge { count: 5; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { count: 0; showZero: true; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { count: 100; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { count: 1000; overflowCount: 999; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { dot: true; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { count: 5; Ant.size: Ant.Small; Avatar { shape: "square"; Ant.size: Ant.Large } }
                Badge { dot: true; Icon { name: "NotificationOutlined"; size: 16 } }
                Badge { count: 25 }
                Badge { count: 4; color: "#faad14" }
                Badge { count: 109; color: "#52c41a" }
                Badge { countText: "hot"; color: "volcano" }
            }
            RowLayout {
                spacing: 20
                Badge { status: "success"; text: "Success" }
                Badge { status: "error"; text: "Error" }
                Badge { status: "default"; text: "Default" }
                Badge { status: "processing"; text: "Processing" }
                Badge { status: "warning"; text: "Warning" }
                Badge { color: "magenta"; text: "magenta" }
                Badge { color: "#87d068"; text: "#87d068" }
            }
            RowLayout {
                spacing: 32
                BadgeRibbon {
                    text: "Hippies"
                    Card {
                        width: 260
                        title: "Pushes open the window"
                        Ant.size: Ant.Small
                        Typography { text: "and raises the spyglass." }
                    }
                }
                BadgeRibbon {
                    text: "Volcano"
                    color: "volcano"
                    placement: "start"
                    Card {
                        width: 260
                        title: "Ribbon at the start"
                        Ant.size: Ant.Small
                        Typography { text: "placement: \"start\"" }
                    }
                }
            }
        }
    }

    AntExample {
        title: "Avatar"
        description: "Sizes (Ant.size or pixels), circle and square shapes, icons, scaled text and groups with a \"+N\" overflow."

        ColumnLayout {
            spacing: 16
            RowLayout {
                spacing: 16
                Avatar { icon: "UserOutlined"; size: 64 }
                Avatar { icon: "UserOutlined"; Ant.size: Ant.Large }
                Avatar { icon: "UserOutlined" }
                Avatar { icon: "UserOutlined"; Ant.size: Ant.Small }
                Avatar { icon: "UserOutlined"; shape: "square"; size: 64 }
                Avatar { icon: "UserOutlined"; shape: "square"; Ant.size: Ant.Large }
                Avatar { icon: "UserOutlined"; shape: "square" }
                Avatar { icon: "UserOutlined"; shape: "square"; Ant.size: Ant.Small }
            }
            RowLayout {
                spacing: 16
                Avatar { text: "U"; color: "#fde3cf"; textColor: "#f56a00" }
                Avatar { text: "USER" }
                Avatar { text: "Kevin"; color: "#f56a00" }
                Avatar { text: "Lucy"; color: "#7265e6"; Ant.size: Ant.Large }
                Avatar { icon: "UserOutlined"; color: "#87d068" }
                Avatar { icon: "AntDesignOutlined"; color: "#1677ff" }
                Item { implicitWidth: 16 }
                AvatarGroup {
                    maxCount: 2
                    maxColor: "#fde3cf"
                    maxTextColor: "#f56a00"
                    Avatar { text: "A"; color: "#fde3cf"; textColor: "#f56a00" }
                    Avatar { text: "K"; color: "#87d068" }
                    Avatar { icon: "UserOutlined"; color: "#1677ff" }
                    Avatar { icon: "AntDesignOutlined" }
                }
                AvatarGroup {
                    Ant.size: Ant.Large
                    Avatar { text: "A"; color: "#fde3cf"; textColor: "#f56a00" }
                    Avatar { text: "K"; color: "#f56a00" }
                    Avatar { icon: "UserOutlined"; color: "#87d068" }
                    Avatar { icon: "AntDesignOutlined"; color: "#1677ff" }
                }
            }
        }
    }

    AntExample {
        title: "Card"
        description: "Header with title and extra, small size, borderless, hoverable with actions and Card.Meta, and a loading card."

        Card {
            width: 300
            title: "Default size card"
            extra: Link { text: "More" }
            Typography { text: "Card content" }
            Typography { text: "Card content" }
            Typography { text: "Card content" }
        }
        Card {
            width: 300
            title: "Small size card"
            extra: Link { text: "More" }
            Ant.size: Ant.Small
            Typography { text: "Card content" }
            Typography { text: "Card content" }
        }
        Rectangle {
            width: 340
            height: borderless.implicitHeight + 40
            radius: page.Ant.token.borderRadiusLG
            color: page.Ant.token.colorBgLayout
            Card {
                id: borderless
                x: 20
                y: 20
                width: 300
                title: "Borderless card"
                Ant.variant: Ant.Borderless
                Typography { text: "Card content" }
                Typography { text: "Card content" }
            }
        }
        Card {
            width: 300
            hoverable: true
            actions: [
                Icon { name: "SettingOutlined" },
                Icon { name: "EditOutlined" },
                Icon { name: "EllipsisOutlined" }
            ]
            CardMeta {
                Layout.fillWidth: true
                avatar: Avatar { text: "U"; color: "#1677ff" }
                title: "Card title"
                description: "This is the description"
            }
        }
        Card {
            width: 300
            title: "Loading card"
            loading: true
        }
    }

    AntExample {
        title: "GroupBox"
        description: "Qt's GroupBox is drawn as an antd Card with a title: default and small size, borderless, "
                   + "and without a title."

        GroupBox {
            width: 300
            title: "Default size card"
            ColumnLayout {
                spacing: 0
                Typography { text: "Card content" }
                Typography { text: "Card content" }
            }
        }
        GroupBox {
            width: 300
            title: "Small size card"
            Ant.size: Ant.Small
            Typography { text: "Card content" }
        }
        Rectangle {
            width: 340
            height: borderlessGroup.implicitHeight + 40
            radius: page.Ant.token.borderRadiusLG
            color: page.Ant.token.colorBgLayout
            GroupBox {
                id: borderlessGroup
                x: 20
                y: 20
                width: 300
                title: "Borderless"
                Ant.variant: Ant.Borderless
                Typography { text: "Card content" }
            }
        }
        GroupBox {
            width: 300
            Typography { text: "A GroupBox without a title has no head." }
        }
    }

    AntExample {
        title: "SwipeDelegate"
        description: "SwipeDelegate rows look like ItemDelegate (antd menu rows). Swipe a row left to delete it "
                   + "or right to archive it."

        Rectangle {
            width: 360
            height: mails.contentHeight + 8
            radius: page.Ant.token.borderRadiusLG
            color: page.Ant.token.colorBgContainer
            border.width: page.Ant.token.lineWidth
            border.color: page.Ant.token.colorBorderSecondary
            clip: true

            ListView {
                id: mails
                anchors.fill: parent
                anchors.margins: 4
                interactive: false
                model: ListModel {
                    ListElement { subject: "Quarterly report"; iconName: "MailOutlined" }
                    ListElement { subject: "Design review notes"; iconName: "MailOutlined" }
                    ListElement { subject: "Team offsite plan"; iconName: "MailOutlined" }
                    ListElement { subject: "Invoice #2026-114"; iconName: "MailOutlined" }
                }
                delegate: SwipeDelegate {
                    id: row
                    required property string subject
                    required property string iconName
                    required property int index
                    width: ListView.view.width
                    text: subject
                    icon.name: iconName
                    highlighted: index === 0

                    swipe.right: Rectangle {
                        width: 88
                        height: row.height
                        anchors.right: parent.right
                        radius: row.Ant.token.borderRadiusLG
                        color: row.Ant.token.colorError
                        Typography {
                            anchors.centerIn: parent
                            text: "Delete"
                            color: row.Ant.token.colorTextLightSolid
                        }
                        TapHandler { onTapped: mails.model.remove(row.index) }
                    }
                    swipe.left: Rectangle {
                        width: 88
                        height: row.height
                        radius: row.Ant.token.borderRadiusLG
                        color: row.Ant.token.colorPrimary
                        Typography {
                            anchors.centerIn: parent
                            text: "Archive"
                            color: row.Ant.token.colorTextLightSolid
                        }
                        TapHandler { onTapped: row.swipe.close() }
                    }
                }
            }
        }
    }

    AntExample {
        title: "Statistic"
        description: "Group separators, precision, prefix and suffix, and a value color."

        RowLayout {
            spacing: 48
            Statistic { title: "Active Users"; value: 112893 }
            Statistic { title: "Account Balance (CNY)"; value: 112893; precision: 2 }
            Statistic {
                title: "Active"
                value: 11.28
                precision: 2
                valueColor: "#3f8600"
                prefixIcon: "ArrowUpOutlined"
                suffix: "%"
            }
            Statistic {
                title: "Idle"
                value: 9.3
                precision: 2
                valueColor: "#cf1322"
                prefixIcon: "ArrowDownOutlined"
                suffix: "%"
            }
            Statistic { title: "Feedback"; value: 1128; prefixIcon: "LikeOutlined" }
            Statistic { title: "Unmerged"; value: 93; suffix: "/ 100" }
        }
    }

    AntExample {
        title: "Empty and Result"
        description: "The default and simple Empty images (theme-aware), and Result with the success and error statuses."

        RowLayout {
            spacing: 48
            Empty { }
            Empty { image: "simple" }
            Empty {
                description: "Customize Description"
                Button { text: "Create Now"; Ant.type: Ant.Primary }
            }
        }
        RowLayout {
            width: page.width - 112
            spacing: 24
            Result {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                status: "success"
                title: "Successfully Purchased Cloud Server ECS!"
                subTitle: "Order number: 2017182818828182881 Cloud server configuration takes 1-5 minutes, please wait."
                extra: [
                    Button { text: "Go Console"; Ant.type: Ant.Primary },
                    Button { text: "Buy Again" }
                ]
            }
            Result {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                status: "error"
                title: "Submission Failed"
                subTitle: "Please check and modify the following information before resubmitting."
                Typography { text: "The content you submitted has the following error:"; strong: true }
                Typography { text: "Your account has been frozen."; type: Typography.Danger }
            }
        }
    }
}
