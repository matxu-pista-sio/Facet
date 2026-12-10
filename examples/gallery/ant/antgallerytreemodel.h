// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtGui/qstandarditemmodel.h>
#include <QtQml/qqml.h>

// A small tree for the Ant gallery's TreeView demo. Rows expose the roles the
// Facet.Ant TreeViewDelegate understands: `display`, `decoration` (an Ant
// icon name), `disabled` and `checkState` (Qt::CheckStateRole). Disabled
// rows are also not Qt::ItemIsEnabled, so checking skips them.
class AntGalleryTreeModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles { DisabledRole = Qt::UserRole + 1 };

    explicit AntGalleryTreeModel(QObject *parent = nullptr);
    QHash<int, QByteArray> roleNames() const override;
};

// The same tree with check states, for the checkable TreeView demo: "leaf
// selected" and "sss" are checked, so "parent 1-1" is checked and "parent
// 1-0" and "parent 1" are partially checked.
class AntGalleryCheckTreeModel : public AntGalleryTreeModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit AntGalleryCheckTreeModel(QObject *parent = nullptr);
};

// A small table for the Ant gallery's TableView demo (Name, Age, Address).
class AntGalleryTableModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit AntGalleryTableModel(QObject *parent = nullptr);
};
