// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "anticons.h"

#include <QtCore/qhash.h>
#include <QtCore/qloggingcategory.h>
#include <QtGui/qfontdatabase.h>

#include <iterator>

Q_LOGGING_CATEGORY(lcFacetAntIcons, "facet.ant.icons")

namespace {

struct IconEntry
{
    const char *name;
    char32_t codepoint;
    bool twoTone;
};

constexpr IconEntry kIcons[] = {
#include "anticons_table.inc"
};

const QHash<QString, const IconEntry *> &iconTable()
{
    static const QHash<QString, const IconEntry *> table = [] {
        QHash<QString, const IconEntry *> t;
        t.reserve(std::size(kIcons));
        for (const IconEntry &e : kIcons)
            t.insert(QString::fromLatin1(e.name), &e);
        return t;
    }();
    return table;
}

struct Fonts
{
    QString family = QStringLiteral("facet-ant-icons");
    QString secondary = QStringLiteral("facet-ant-icons-secondary");
};

const Fonts &fonts()
{
    static const Fonts f = [] {
        Fonts r;
        auto load = [](const QString &file, QString &family) {
            const int id = QFontDatabase::addApplicationFont(file);
            const QStringList families = QFontDatabase::applicationFontFamilies(id);
            if (families.isEmpty())
                qCWarning(lcFacetAntIcons) << "could not load icon font" << file;
            else
                family = families.constFirst();
        };
        load(QStringLiteral(":/qt/qml/Facet/Ant/fonts/facet-ant-icons.ttf"), r.family);
        load(QStringLiteral(":/qt/qml/Facet/Ant/fonts/facet-ant-icons-secondary.ttf"), r.secondary);
        return r;
    }();
    return f;
}

} // namespace

AntIcons::AntIcons(QObject *parent) : QObject(parent)
{
    fonts();
}

QString AntIcons::family() const { return fonts().family; }
QString AntIcons::secondaryFamily() const { return fonts().secondary; }

QStringList AntIcons::names() const
{
    QStringList list;
    list.reserve(std::size(kIcons));
    for (const IconEntry &e : kIcons)
        list.append(QString::fromLatin1(e.name));
    return list;
}

QString AntIcons::glyph(const QString &name) const
{
    const IconEntry *e = iconTable().value(name);
    if (!e)
        return {};
    return QString::fromUcs4(&e->codepoint, 1);
}

bool AntIcons::contains(const QString &name) const
{
    return iconTable().contains(name);
}

bool AntIcons::isTwoTone(const QString &name) const
{
    const IconEntry *e = iconTable().value(name);
    return e && e->twoTone;
}
