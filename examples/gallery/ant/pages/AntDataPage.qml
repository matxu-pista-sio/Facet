// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Data"
    description: "TreeView and TableView delegates drawn like antd's Tree (checkable, with lines) and Table, plus "
               + "the Table component with sorting, filters, paging and row selection, and Descriptions, Timeline, "
               + "Collapse, List and Skeleton."

    readonly property real boxWidth: Math.max(320, page.width - 64 - 48)

    readonly property var userColumns: [
        { title: "Name", key: "name", width: 180 },
        { title: "Age", key: "age", width: 100 },
        { title: "Address", key: "address" }
    ]
    readonly property var userRows: [
        { name: "John Brown", age: 32, address: "New York No. 1 Lake Park" },
        { name: "Jim Green", age: 42, address: "London No. 1 Lake Park" },
        { name: "Joe Black", age: 32, address: "Sydney No. 1 Lake Park" }
    ]
    readonly property var sortColumns: [
        { title: "Name", key: "name", width: 200, sorter: true, defaultSortOrder: "ascend" },
        { title: "Age", key: "age", width: 120, sorter: (a, b) => a.age - b.age },
        { title: "Address", key: "address" }
    ]
    readonly property var sortRows: [
        { name: "John Brown", age: 32, address: "New York No. 1 Lake Park" },
        { name: "Jim Green", age: 42, address: "London No. 1 Lake Park" },
        { name: "Joe Black", age: 28, address: "Sydney No. 1 Lake Park" },
        { name: "Jim Red", age: 36, address: "London No. 2 Lake Park" }
    ]

    readonly property var manyRows: {
        const list = []
        for (let i = 0; i < 46; ++i)
            list.push({ name: "Edward King " + i, age: 20 + (i * 7) % 30, address: "London, Park Lane no. " + i })
        return list
    }

    AntExample {
        title: "Table: pagination"
        description: "pagination takes antd's options: pageSize, showSizeChanger, showQuickJumper, showTotal, "
                   + "position. Paging happens after sorting and filtering, and the header checkbox selects "
                   + "the current page."

        ColumnLayout {
            width: page.boxWidth
            spacing: 24
            Table {
                Layout.fillWidth: true
                columns: page.sortColumns
                rows: page.manyRows
                size: "small"
                rowSelection: true
                pagination: ({
                    pageSize: 5,
                    showSizeChanger: true,
                    pageSizeOptions: [5, 10, 20],
                    showQuickJumper: true,
                    showTotal: (total, range) => `${range[0]}-${range[1]} of ${total} items`
                })
            }
        }
    }

    AntExample {
        title: "Table"
        description: "Table takes columns and plain JS rows. bordered, size (\"large\", \"middle\", \"small\"), "
                   + "title, footer and rowSelection match antd's props; rows highlight on hover. Like antd, a Table "
                   + "pages its rows (10 per page) unless pagination is false."

        ColumnLayout {
            width: page.boxWidth
            spacing: 24
            Table {
                Layout.fillWidth: true
                columns: page.userColumns
                rows: page.userRows
            }
            Table {
                Layout.fillWidth: true
                columns: page.userColumns
                rows: page.userRows
                bordered: true
                size: "small"
                title: "Header"
                footer: "Footer"
                pagination: false
            }
            Table {
                Layout.fillWidth: true
                columns: page.userColumns
                rows: page.userRows
                size: "middle"
                rowSelection: true
                selectedRows: [1]
                pagination: false
            }
            Table {
                Layout.fillWidth: true
                columns: page.userColumns
                rows: []
                size: "middle"
            }
        }
    }

    AntExample {
        title: "Table: sorting"
        description: "sorter: true sorts a column by its values, sorter: (a, b) => ... with a comparator; "
                   + "defaultSortOrder sets the first order. Clicking a header cycles ascend, descend and off; "
                   + "the sorted column is tinted and the selection follows its rows."

        ColumnLayout {
            width: page.boxWidth
            spacing: 24
            Table {
                Layout.fillWidth: true
                columns: page.sortColumns
                rows: page.sortRows
            }
            Table {
                Layout.fillWidth: true
                columns: page.sortColumns
                rows: page.sortRows
                size: "small"
                bordered: true
                rowSelection: true
                selectedRows: [1]
                sortKey: "age"
                sortOrder: "descend"
                pagination: false
            }
        }
    }

    readonly property var filterColumns: [
        { title: "Name", key: "name",
          filters: [ { text: "Joe", value: "Joe" }, { text: "Jim", value: "Jim" } ],
          onFilter: (value, row) => row.name.indexOf(value) === 0,
          sorter: (a, b) => a.name.length - b.name.length, sortDirections: ["descend"] },
        { title: "Age", key: "age", width: 140, defaultSortOrder: "descend", sorter: (a, b) => a.age - b.age },
        { title: "Address", key: "address",
          filters: [ { text: "London", value: "London" }, { text: "New York", value: "New York" } ],
          filterMultiple: false,
          onFilter: (value, row) => row.address.indexOf(value) === 0 }
    ]

    AntExample {
        title: "Table: filters"
        description: "Columns with filters get antd's filter dropdown (radios with filterMultiple: false); onFilter "
                   + "decides which rows stay. OK or closing the dropdown applies the selection, Reset clears it."

        ColumnLayout {
            width: page.boxWidth
            spacing: 24
            Table {
                Layout.fillWidth: true
                columns: page.filterColumns
                rows: page.sortRows
                filteredValues: ({ name: ["Jim"] })
            }
        }
    }

    AntExample {
        title: "Descriptions"
        description: "Label / content pairs in a grid of `column` columns: DescriptionsItem children or an items "
                   + "array. bordered, layout (\"horizontal\", \"vertical\") and size match antd's props."

        ColumnLayout {
            width: page.boxWidth
            spacing: 32
            Descriptions {
                Layout.fillWidth: true
                title: "User Info"
                extra: Button { text: "Edit"; Ant.type: Ant.Primary }
                DescriptionsItem { label: "UserName"; text: "Zhou Maomao" }
                DescriptionsItem { label: "Telephone"; text: "1810000000" }
                DescriptionsItem { label: "Live"; text: "Hangzhou, Zhejiang" }
                DescriptionsItem { label: "Remark"; text: "empty" }
                DescriptionsItem { label: "Address"; span: 2; text: "No. 18, Wantang Road, Xihu District, Hangzhou, Zhejiang, China" }
            }
            Descriptions {
                Layout.fillWidth: true
                title: "User Info"
                bordered: true
                items: [
                    { label: "Product", text: "Cloud Database" },
                    { label: "Billing Mode", text: "Prepaid" },
                    { label: "Automatic Renewal", text: "YES" },
                    { label: "Order time", text: "2018-04-24 18:00:00" },
                    { label: "Usage Time", span: 2, text: "2019-04-24 18:00:00" },
                    { label: "Config Info", span: 3, text: "Data disk type: MongoDB; Database version: 3.4; Package: dds.mongo.mid; "
                                                         + "Storage space: 10 GB; Replication factor: 3; Region: East China 1" }
                ]
            }
            Descriptions {
                Layout.fillWidth: true
                title: "Vertical, small"
                layout: "vertical"
                bordered: true
                size: "small"
                items: [
                    { label: "UserName", text: "Zhou Maomao" },
                    { label: "Telephone", text: "1810000000" },
                    { label: "Live", text: "Hangzhou, Zhejiang" }
                ]
            }
        }
    }

    AntExample {
        title: "Tree"
        description: "TreeView with the style's TreeViewDelegate. The model's decoration role takes an Ant icon "
                   + "name; FolderOutlined opens when expanded. The second tree is a directory tree. checkable "
                   + "adds antd's checkboxes from the model's checkState role, conducting to children and parents; "
                   + "showLine draws the connector lines."

        GridLayout {
            columns: 2
            columnSpacing: 32
            rowSpacing: 24
            TreeView {
                id: tree
                implicitWidth: 300
                implicitHeight: 8 * 28
                clip: true
                columnWidthProvider: () => tree.width
                model: AntGalleryTreeModel { }
                selectionModel: ItemSelectionModel { }
                delegate: TreeViewDelegate { }
                Component.onCompleted: {
                    expandRecursively()
                    selectionModel.select(index(3, 0), ItemSelectionModel.ClearAndSelect | ItemSelectionModel.Rows)
                }
            }
            TreeView {
                id: dirTree
                property bool directory: true
                implicitWidth: 300
                implicitHeight: 8 * 28
                clip: true
                columnWidthProvider: () => dirTree.width
                model: AntGalleryTreeModel { }
                selectionModel: ItemSelectionModel { }
                delegate: TreeViewDelegate { }
                Component.onCompleted: {
                    expandRecursively()
                    selectionModel.select(index(3, 0), ItemSelectionModel.ClearAndSelect | ItemSelectionModel.Rows)
                }
            }
            TreeView {
                id: checkTree
                property bool checkable: true
                implicitWidth: 300
                implicitHeight: 8 * 28
                clip: true
                columnWidthProvider: () => checkTree.width
                model: AntGalleryCheckTreeModel { }
                selectionModel: ItemSelectionModel { }
                delegate: TreeViewDelegate { }
                Component.onCompleted: expandRecursively()
            }
            TreeView {
                id: lineTree
                property bool showLine: true
                implicitWidth: 300
                implicitHeight: 8 * 28
                clip: true
                columnWidthProvider: () => lineTree.width
                model: AntGalleryTreeModel { }
                selectionModel: ItemSelectionModel { }
                delegate: TreeViewDelegate { }
                Component.onCompleted: {
                    expandRecursively()
                    collapse(4)
                }
            }
        }
    }

    AntExample {
        title: "TableView with HorizontalHeaderView"
        description: "Any TableView gets antd Table cells. size (\"large\", \"middle\", \"small\"), bordered and "
                   + "hoveredRow are optional properties declared on the TableView. Drag over the first table to "
                   + "select cells: SelectionRectangle's handles use antd's slider handle."

        ColumnLayout {
            spacing: 24
            ColumnLayout {
                spacing: 0
                HorizontalHeaderView {
                    syncView: plainTable
                    clip: true
                }
                TableView {
                    id: plainTable
                    property int hoveredRow: -1
                    implicitWidth: 560
                    implicitHeight: contentHeight
                    clip: true
                    columnWidthProvider: column => [160, 100, 300][column]
                    model: AntGalleryTableModel { }
                    selectionModel: ItemSelectionModel { }
                    delegate: TableViewDelegate { }

                    SelectionRectangle {
                        target: plainTable
                    }
                }
            }
            ColumnLayout {
                spacing: 0
                HorizontalHeaderView {
                    syncView: borderedTable
                    clip: true
                }
                TableView {
                    id: borderedTable
                    property string size: "small"
                    property bool bordered: true
                    property int hoveredRow: -1
                    implicitWidth: 560
                    implicitHeight: contentHeight
                    clip: true
                    columnWidthProvider: column => [160, 100, 300][column]
                    model: AntGalleryTableModel { }
                    delegate: TableViewDelegate { }
                }
            }
        }
    }

    AntExample {
        title: "Timeline"
        description: "items take title, content, color (\"blue\", \"green\", \"red\", \"gray\" or any color), icon "
                   + "and loading; mode is \"left\", \"right\" or \"alternate\"; pending adds a loading item."

        RowLayout {
            width: page.boxWidth
            spacing: 32
            Timeline {
                Layout.preferredWidth: 300
                Layout.alignment: Qt.AlignTop
                items: [
                    { content: "Create a services site 2015-09-01" },
                    { content: "Solve initial network problems 2015-09-01", color: "green" },
                    { content: "Technical testing 2015-09-01", color: "red" },
                    { content: "Network problems being solved", color: "gray" },
                    { content: "Custom icon dot", icon: "ClockCircleOutlined" }
                ]
                pending: "Recording..."
            }
            Timeline {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                mode: "alternate"
                items: [
                    { title: "2015-09-01", content: "Create a services site" },
                    { title: "2015-09-01", content: "Solve initial network problems", color: "green" },
                    { title: "2015-09-01", content: "Technical testing", color: "red" },
                    { title: "2015-09-01", content: "Network problems being solved", icon: "ClockCircleOutlined" }
                ]
            }
        }
    }

    AntExample {
        title: "Collapse"
        description: "Collapse holds CollapsePanels: bordered (default), borderless or ghost; accordion keeps one "
                   + "panel open; collapsible: \"disabled\" locks a panel. Ant.size sets small and large headers."

        RowLayout {
            width: page.boxWidth
            spacing: 32
            Collapse {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                CollapsePanel {
                    title: "This is panel header 1"
                    expanded: true
                    Label { width: parent.width; wrapMode: Text.Wrap; text: "A dog is a type of domesticated animal." }
                }
                CollapsePanel {
                    title: "This is panel header 2"
                    Label { text: "Known for its loyalty and faithfulness." }
                }
                CollapsePanel {
                    title: "This is panel header 3"
                    collapsible: "disabled"
                    Label { text: "Disabled" }
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 12
                Collapse {
                    Layout.fillWidth: true
                    bordered: false
                    accordion: true
                    CollapsePanel {
                        title: "Borderless panel"
                        expanded: true
                        extra: Icon { name: "SettingOutlined" }
                        Label { text: "Content of the borderless panel." }
                    }
                    CollapsePanel { title: "Second panel"; Label { text: "Second" } }
                }
                Collapse {
                    Layout.fillWidth: true
                    ghost: true
                    CollapsePanel { title: "Ghost panel"; Label { text: "Ghost" } }
                    CollapsePanel { title: "Second ghost"; Label { text: "Ghost" } }
                }
                Collapse {
                    Layout.fillWidth: true
                    Ant.size: Ant.Small
                    expandIconPosition: "end"
                    CollapsePanel { title: "Small panel, arrow at the end"; Label { text: "Small" } }
                }
            }
        }
    }

    AntExample {
        title: "List"
        description: "List with a header, footer and bordered rows, from a model and delegate; ListItem takes "
                   + "actions and an extra item, and ListItemMeta lays out an avatar, title and description."

        RowLayout {
            width: page.boxWidth
            spacing: 32
            List {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                header: "Header"
                footer: "Footer"
                bordered: true
                model: ["Racing car sprays burning fuel into crowd.", "Japanese princess to wed commoner.",
                        "Australian walks 100km after outback crash."]
                delegate: ListItem {
                    required property string modelData
                    text: modelData
                }
            }
            List {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                model: ["Ant Design Title 1", "Ant Design Title 2", "Ant Design Title 3"]
                delegate: ListItem {
                    id: metaItem
                    required property string modelData
                    actions: [
                        Label { text: "edit"; color: metaItem.Ant.token.colorLink },
                        Label { text: "more"; color: metaItem.Ant.token.colorLink }
                    ]
                    ListItemMeta {
                        title: metaItem.modelData
                        description: "Ant Design, a design language for background applications"
                        avatar: Rectangle {
                            implicitWidth: 32
                            implicitHeight: 32
                            radius: 16
                            color: metaItem.Ant.token.colorTextPlaceholder
                            Icon {
                                anchors.centerIn: parent
                                name: "UserOutlined"
                                size: 18
                                color: metaItem.Ant.token.colorTextLightSolid
                            }
                        }
                    }
                }
            }
        }
    }

    AntExample {
        title: "Skeleton"
        description: "Skeleton draws a title and paragraph lines, optionally with an avatar; active adds the "
                   + "shimmer. SkeletonButton, SkeletonInput and SkeletonAvatar mimic single controls."

        ColumnLayout {
            width: page.boxWidth
            spacing: 24
            RowLayout {
                spacing: 48
                Skeleton {
                    Layout.preferredWidth: 420
                    Layout.alignment: Qt.AlignTop
                }
                Skeleton {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    avatar: true
                    rows: 4
                    active: true
                }
            }
            Skeleton {
                Layout.preferredWidth: 420
                round: true
                active: true
            }
            RowLayout {
                spacing: 8
                SkeletonButton { active: true }
                SkeletonButton { shape: "round"; active: true }
                SkeletonButton { shape: "circle"; active: true }
                SkeletonInput { active: true }
                SkeletonAvatar { active: true }
                SkeletonAvatar { shape: "square"; active: true }
            }
        }
    }
}
