// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtGui/qstandarditemmodel.h>
#include <QtQml/qqml.h>

// A small file-system-like tree for the gallery's TreeView demo. Rows expose
// the roles the Blueprint TreeViewDelegate understands: `display`,
// `decoration` (a Blueprint icon name) and `secondaryLabel`.
class GalleryTreeModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles { SecondaryLabelRole = Qt::UserRole + 1 };

    explicit GalleryTreeModel(QObject *parent = nullptr);
    QHash<int, QByteArray> roleNames() const override;
};
