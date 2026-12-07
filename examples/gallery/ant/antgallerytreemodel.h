// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtGui/qstandarditemmodel.h>
#include <QtQml/qqml.h>

// A small tree for the Ant gallery's TreeView demo. Rows expose the roles the
// Facet.Ant TreeViewDelegate understands: `display`, `decoration` (an Ant
// icon name) and `disabled`.
class AntGalleryTreeModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles { DisabledRole = Qt::UserRole + 1 };

    explicit AntGalleryTreeModel(QObject *parent = nullptr);
    QHash<int, QByteArray> roleNames() const override;
};

// A small table for the Ant gallery's TableView demo (Name, Age, Address).
class AntGalleryTableModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit AntGalleryTableModel(QObject *parent = nullptr);
};
