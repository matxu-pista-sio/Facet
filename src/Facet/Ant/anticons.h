// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtCore/qobject.h>
#include <QtCore/qstringlist.h>
#include <QtQml/qqml.h>

// `AntIcons` singleton: the 848 Ant Design icons by React component name
// ("SearchOutlined", "HeartFilled", "HeartTwoTone").
//
//     Text { font.family: AntIcons.family; text: AntIcons.glyph("SearchOutlined") }
//
// Most code uses the `Icon` item or `icon.name` on buttons instead.
class AntIcons : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString family READ family CONSTANT FINAL)
    Q_PROPERTY(QString secondaryFamily READ secondaryFamily CONSTANT FINAL)
    Q_PROPERTY(QStringList names READ names CONSTANT FINAL)
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit AntIcons(QObject *parent = nullptr);

    QString family() const;
    QString secondaryFamily() const;
    QStringList names() const;

    // Glyph for `name` (primary layer), or an empty string for unknown names.
    Q_INVOKABLE QString glyph(const QString &name) const;
    Q_INVOKABLE bool contains(const QString &name) const;
    // True for TwoTone icons, which also have a glyph in secondaryFamily.
    Q_INVOKABLE bool isTwoTone(const QString &name) const;
};
