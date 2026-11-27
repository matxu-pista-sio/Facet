// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "blueprinticons.h"

#include <QtCore/qhash.h>
#include <QtCore/qloggingcategory.h>
#include <QtGui/qfontdatabase.h>

#include <algorithm>
#include <iterator>

Q_LOGGING_CATEGORY(lcFacetIcons, "facet.blueprint.icons")

namespace {

struct IconEntry
{
    const char *name;
    char32_t codepoint;
    const char *group;
};

constexpr IconEntry kIcons[] = {
#include "blueprinticons_table.inc"
};

const QHash<QString, char32_t> &iconTable()
{
    static const QHash<QString, char32_t> table = [] {
        QHash<QString, char32_t> t;
        t.reserve(std::size(kIcons));
        for (const IconEntry &e : kIcons)
            t.insert(QString::fromLatin1(e.name), e.codepoint);
        return t;
    }();
    return table;
}

// Registers the bundled fonts once and returns the family names Qt assigned.
struct Fonts
{
    QString family16 = QStringLiteral("blueprint-icons-16");
    QString family20 = QStringLiteral("blueprint-icons-20");
};

const Fonts &fonts()
{
    static const Fonts f = [] {
        Fonts r;
        auto load = [](const QString &file, QString &family) {
            const int id = QFontDatabase::addApplicationFont(file);
            const QStringList families = QFontDatabase::applicationFontFamilies(id);
            if (families.isEmpty())
                qCWarning(lcFacetIcons) << "could not load icon font" << file;
            else
                family = families.constFirst();
        };
        load(QStringLiteral(":/qt/qml/Facet/Blueprint/fonts/blueprint-icons-16.ttf"), r.family16);
        load(QStringLiteral(":/qt/qml/Facet/Blueprint/fonts/blueprint-icons-20.ttf"), r.family20);
        return r;
    }();
    return f;
}

} // namespace

BlueprintIcons::BlueprintIcons(QObject *parent) : QObject(parent)
{
    fonts();
}

QString BlueprintIcons::family16() const { return fonts().family16; }
QString BlueprintIcons::family20() const { return fonts().family20; }

QStringList BlueprintIcons::names() const
{
    QStringList list;
    list.reserve(std::size(kIcons));
    for (const IconEntry &e : kIcons)
        list.append(QString::fromLatin1(e.name));
    return list;
}

QStringList BlueprintIcons::groups() const
{
    QStringList list;
    for (const IconEntry &e : kIcons) {
        const QString g = QString::fromLatin1(e.group);
        if (!list.contains(g))
            list.append(g);
    }
    std::sort(list.begin(), list.end());
    return list;
}

QStringList BlueprintIcons::namesInGroup(const QString &group) const
{
    QStringList list;
    for (const IconEntry &e : kIcons) {
        if (group == QLatin1String(e.group))
            list.append(QString::fromLatin1(e.name));
    }
    return list;
}

QString BlueprintIcons::glyph(const QString &name) const
{
    const auto it = iconTable().constFind(name);
    if (it == iconTable().cend())
        return {};
    const char32_t cp = *it;
    return QString::fromUcs4(&cp, 1);
}

bool BlueprintIcons::contains(const QString &name) const
{
    return iconTable().contains(name);
}
