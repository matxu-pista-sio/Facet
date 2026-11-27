// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtCore/qobject.h>
#include <QtCore/qstringlist.h>
#include <QtQml/qqml.h>

// `BlueprintIcons` singleton: looks up Blueprint icon glyphs by name.
//
//     Text { font.family: BlueprintIcons.family16; text: BlueprintIcons.glyph("cog") }
//
// Most code should use the `Icon` item or `icon.name` on buttons instead.
class BlueprintIcons : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString family16 READ family16 CONSTANT FINAL)
    Q_PROPERTY(QString family20 READ family20 CONSTANT FINAL)
    Q_PROPERTY(QStringList names READ names CONSTANT FINAL)
    Q_PROPERTY(QStringList groups READ groups CONSTANT FINAL)
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit BlueprintIcons(QObject *parent = nullptr);

    QString family16() const;
    QString family20() const;
    QStringList names() const;
    QStringList groups() const;

    // The glyph string for `name`, or an empty string for unknown names.
    Q_INVOKABLE QString glyph(const QString &name) const;
    Q_INVOKABLE bool contains(const QString &name) const;
    Q_INVOKABLE QStringList namesInGroup(const QString &group) const;
};
