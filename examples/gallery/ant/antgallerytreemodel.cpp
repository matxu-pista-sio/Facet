// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "antgallerytreemodel.h"

namespace {

QStandardItem *node(const QString &label, const QString &icon = {}, bool disabled = false)
{
    auto *item = new QStandardItem(label);
    if (!icon.isEmpty())
        item->setData(icon, Qt::DecorationRole);
    if (disabled) {
        item->setData(true, AntGalleryTreeModel::DisabledRole);
        item->setEnabled(false);
    }
    item->setEditable(false);
    return item;
}

void setCheckStates(QStandardItem *item, const QStringList &checked)
{
    for (int r = 0; r < item->rowCount(); ++r) {
        QStandardItem *child = item->child(r);
        child->setData(checked.contains(child->text()) ? Qt::Checked : Qt::Unchecked, Qt::CheckStateRole);
        setCheckStates(child, checked);
    }
}

} // namespace

AntGalleryTreeModel::AntGalleryTreeModel(QObject *parent) : QStandardItemModel(parent)
{
    QStandardItem *root = invisibleRootItem();

    QStandardItem *parent1 = node(QStringLiteral("parent 1"), QStringLiteral("FolderOutlined"));
    QStandardItem *parent10 = node(QStringLiteral("parent 1-0"), QStringLiteral("FolderOutlined"));
    parent10->appendRow(node(QStringLiteral("leaf"), QStringLiteral("FileOutlined")));
    parent10->appendRow(node(QStringLiteral("leaf selected"), QStringLiteral("FileOutlined")));
    parent1->appendRow(parent10);
    QStandardItem *parent11 = node(QStringLiteral("parent 1-1"), QStringLiteral("FolderOutlined"));
    parent11->appendRow(node(QStringLiteral("sss"), QStringLiteral("FileTextOutlined")));
    parent1->appendRow(parent11);
    parent1->appendRow(node(QStringLiteral("disabled leaf"), QStringLiteral("FileOutlined"), true));
    root->appendRow(parent1);

    QStandardItem *parent2 = node(QStringLiteral("parent 2"), QStringLiteral("FolderOutlined"));
    parent2->appendRow(node(QStringLiteral("README.md"), QStringLiteral("FileMarkdownOutlined")));
    root->appendRow(parent2);
}

QHash<int, QByteArray> AntGalleryTreeModel::roleNames() const
{
    QHash<int, QByteArray> roles = QStandardItemModel::roleNames();
    roles.insert(DisabledRole, QByteArrayLiteral("disabled"));
    roles.insert(Qt::CheckStateRole, QByteArrayLiteral("checkState"));
    return roles;
}

AntGalleryCheckTreeModel::AntGalleryCheckTreeModel(QObject *parent) : AntGalleryTreeModel(parent)
{
    QStandardItem *root = invisibleRootItem();
    setCheckStates(root, {QStringLiteral("leaf selected"), QStringLiteral("sss"), QStringLiteral("parent 1-1")});
    // Parents follow their children, like antd's conduction.
    QStandardItem *parent1 = root->child(0);
    parent1->setData(Qt::PartiallyChecked, Qt::CheckStateRole);
    parent1->child(0)->setData(Qt::PartiallyChecked, Qt::CheckStateRole);
}

AntGalleryTableModel::AntGalleryTableModel(QObject *parent) : QStandardItemModel(parent)
{
    setHorizontalHeaderLabels({QStringLiteral("Name"), QStringLiteral("Age"), QStringLiteral("Address")});
    const struct { const char *name; const char *age; const char *address; } rows[] = {
        {"John Brown", "32", "New York No. 1 Lake Park"},
        {"Jim Green", "42", "London No. 1 Lake Park"},
        {"Joe Black", "32", "Sydney No. 1 Lake Park"},
    };
    for (const auto &r : rows) {
        appendRow({new QStandardItem(QString::fromLatin1(r.name)),
                   new QStandardItem(QString::fromLatin1(r.age)),
                   new QStandardItem(QString::fromLatin1(r.address))});
    }
}
