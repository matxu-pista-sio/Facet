// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "gallerytreemodel.h"

namespace {

QStandardItem *node(const QString &label, const QString &icon, const QString &secondary = {})
{
    auto *item = new QStandardItem(label);
    item->setData(icon, Qt::DecorationRole);
    if (!secondary.isEmpty())
        item->setData(secondary, GalleryTreeModel::SecondaryLabelRole);
    item->setEditable(false);
    return item;
}

} // namespace

GalleryTreeModel::GalleryTreeModel(QObject *parent) : QStandardItemModel(parent)
{
    QStandardItem *root = invisibleRootItem();

    QStandardItem *src = node(QStringLiteral("src"), QStringLiteral("folder-close"));
    QStandardItem *facet = node(QStringLiteral("Facet"), QStringLiteral("folder-close"));
    facet->appendRow(node(QStringLiteral("Button.qml"), QStringLiteral("document"), QStringLiteral("4 KB")));
    facet->appendRow(node(QStringLiteral("Tokens.qml"), QStringLiteral("document"), QStringLiteral("9 KB")));
    facet->appendRow(node(QStringLiteral("blueprint.cpp"), QStringLiteral("code"), QStringLiteral("5 KB")));
    src->appendRow(facet);
    src->appendRow(node(QStringLiteral("main.cpp"), QStringLiteral("code"), QStringLiteral("2 KB")));
    root->appendRow(src);

    QStandardItem *docs = node(QStringLiteral("docs"), QStringLiteral("folder-close"));
    docs->appendRow(node(QStringLiteral("blueprint-spec.md"), QStringLiteral("document")));
    docs->appendRow(node(QStringLiteral("images"), QStringLiteral("folder-close")));
    root->appendRow(docs);

    root->appendRow(node(QStringLiteral("README.md"), QStringLiteral("document"), QStringLiteral("12 KB")));
    root->appendRow(node(QStringLiteral("LICENSE"), QStringLiteral("document")));
}

QHash<int, QByteArray> GalleryTreeModel::roleNames() const
{
    QHash<int, QByteArray> roles = QStandardItemModel::roleNames();
    roles.insert(SecondaryLabelRole, QByteArrayLiteral("secondaryLabel"));
    return roles;
}
