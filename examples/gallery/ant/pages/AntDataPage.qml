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
    description: "TreeView and TableView delegates drawn like antd's Tree and Table, plus the Table, "
               + "Descriptions, Timeline, Collapse, List and Skeleton components."

    readonly property real boxWidth: Math.max(320, page.width - 64 - 48)

    AntExample {
        title: "Tree"
        description: "TreeView with the style's TreeViewDelegate. The model's decoration role takes an Ant icon "
                   + "name; FolderOutlined opens when expanded. The second tree is a directory tree."

        RowLayout {
            spacing: 32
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
        }
    }

    AntExample {
        title: "TableView with HorizontalHeaderView"
        description: "Any TableView gets antd Table cells. size (\"large\", \"middle\", \"small\"), bordered and "
                   + "hoveredRow are optional properties declared on the TableView."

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
                    delegate: TableViewDelegate { }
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
}
