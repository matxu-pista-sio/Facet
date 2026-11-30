// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "antcolors.h"
#include "antthemeengine.h"

#include <QtCore/qhash.h>

namespace {

struct Preset
{
    const char *name;
    const char *primary;   // @ant-design/colors presetPrimaryColors
};

// The palettes are generate(primary) (light) and generate(primary, dark),
// which is exactly how @ant-design/colors builds presetPalettes and
// presetDarkPalettes; tests/ant_tokens checks them against the package.
// pink is antd's deprecated alias of magenta.
constexpr Preset kPresets[] = {
    { "blue", "#1677FF" },    { "purple", "#722ED1" }, { "cyan", "#13C2C2" },
    { "green", "#52C41A" },   { "magenta", "#EB2F96" }, { "pink", "#EB2F96" },
    { "red", "#F5222D" },     { "orange", "#FA8C16" }, { "yellow", "#FADB14" },
    { "volcano", "#FA541C" }, { "geekblue", "#2F54EB" }, { "gold", "#FAAD14" },
    { "lime", "#A0D911" },    { "grey", "#666666" },
};

const QHash<QString, QList<QColor>> &presetCache(bool dark)
{
    static const auto build = [](bool darkPalette) {
        QHash<QString, QList<QColor>> h;
        for (const Preset &p : kPresets) {
            h.insert(QString::fromLatin1(p.name),
                     AntThemeEngine::generate(QColor::fromString(QLatin1StringView(p.primary)), darkPalette));
        }
        return h;
    };
    static const QHash<QString, QList<QColor>> light = build(false);
    static const QHash<QString, QList<QColor>> darkPalettes = build(true);
    return dark ? darkPalettes : light;
}

} // namespace

AntColors::AntColors(QObject *parent) : QObject(parent) { }

QList<QColor> AntColors::generate(const QColor &color, bool dark, const QColor &background) const
{
    if (!color.isValid())
        return {};
    return AntThemeEngine::generate(color, dark, background);
}

QList<QColor> AntColors::palette(const QString &name, bool dark) const
{
    return presetCache(dark).value(name);
}

QStringList AntColors::presetNames() const
{
    QStringList names;
    for (const Preset &p : kPresets)
        names.append(QString::fromLatin1(p.name));
    return names;
}
