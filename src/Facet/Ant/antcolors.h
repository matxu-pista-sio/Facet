// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtCore/qlist.h>
#include <QtCore/qobject.h>
#include <QtCore/qstringlist.h>
#include <QtGui/qcolor.h>
#include <QtQml/qqml.h>

// The `Colors` singleton: Ant Design's color palettes (@ant-design/colors).
//
//     Rectangle { color: Colors.blue[5] }                  // #1677ff
//     Rectangle { color: Colors.volcanoDark[5] }           // dark-theme palette
//     Rectangle { color: Colors.generate("#00b96b")[1] }   // any color's palette
//
// Every palette has 10 steps; index 5 is the base color. For the colors of
// the current theme prefer the tokens, e.g. `Ant.token.blue6`, which follow
// light/dark automatically.
class AntColors : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Colors)
    QML_SINGLETON

    Q_PROPERTY(QStringList presetNames READ presetNames CONSTANT FINAL)

    Q_PROPERTY(QList<QColor> blue READ blue CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> purple READ purple CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> cyan READ cyan CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> green READ green CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> magenta READ magenta CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> pink READ pink CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> red READ red CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> orange READ orange CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> yellow READ yellow CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> volcano READ volcano CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> geekblue READ geekblue CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> gold READ gold CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> lime READ lime CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> grey READ grey CONSTANT FINAL)

    Q_PROPERTY(QList<QColor> blueDark READ blueDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> purpleDark READ purpleDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> cyanDark READ cyanDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> greenDark READ greenDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> magentaDark READ magentaDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> pinkDark READ pinkDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> redDark READ redDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> orangeDark READ orangeDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> yellowDark READ yellowDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> volcanoDark READ volcanoDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> geekblueDark READ geekblueDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> goldDark READ goldDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> limeDark READ limeDark CONSTANT FINAL)
    Q_PROPERTY(QList<QColor> greyDark READ greyDark CONSTANT FINAL)

public:
    explicit AntColors(QObject *parent = nullptr);

    // The 10-step palette of `color` (@ant-design/colors generate()). With
    // `dark`, the dark-theme palette blended over `background` (#141414 by
    // default).
    Q_INVOKABLE QList<QColor> generate(const QColor &color, bool dark = false,
                                       const QColor &background = QColor()) const;

    // A preset palette by name ("blue", ..., "grey"); empty for unknown names.
    Q_INVOKABLE QList<QColor> palette(const QString &name, bool dark = false) const;

    QStringList presetNames() const;

    QList<QColor> blue() const { return palette(QStringLiteral("blue")); }
    QList<QColor> purple() const { return palette(QStringLiteral("purple")); }
    QList<QColor> cyan() const { return palette(QStringLiteral("cyan")); }
    QList<QColor> green() const { return palette(QStringLiteral("green")); }
    QList<QColor> magenta() const { return palette(QStringLiteral("magenta")); }
    QList<QColor> pink() const { return palette(QStringLiteral("pink")); }
    QList<QColor> red() const { return palette(QStringLiteral("red")); }
    QList<QColor> orange() const { return palette(QStringLiteral("orange")); }
    QList<QColor> yellow() const { return palette(QStringLiteral("yellow")); }
    QList<QColor> volcano() const { return palette(QStringLiteral("volcano")); }
    QList<QColor> geekblue() const { return palette(QStringLiteral("geekblue")); }
    QList<QColor> gold() const { return palette(QStringLiteral("gold")); }
    QList<QColor> lime() const { return palette(QStringLiteral("lime")); }
    QList<QColor> grey() const { return palette(QStringLiteral("grey")); }

    QList<QColor> blueDark() const { return palette(QStringLiteral("blue"), true); }
    QList<QColor> purpleDark() const { return palette(QStringLiteral("purple"), true); }
    QList<QColor> cyanDark() const { return palette(QStringLiteral("cyan"), true); }
    QList<QColor> greenDark() const { return palette(QStringLiteral("green"), true); }
    QList<QColor> magentaDark() const { return palette(QStringLiteral("magenta"), true); }
    QList<QColor> pinkDark() const { return palette(QStringLiteral("pink"), true); }
    QList<QColor> redDark() const { return palette(QStringLiteral("red"), true); }
    QList<QColor> orangeDark() const { return palette(QStringLiteral("orange"), true); }
    QList<QColor> yellowDark() const { return palette(QStringLiteral("yellow"), true); }
    QList<QColor> volcanoDark() const { return palette(QStringLiteral("volcano"), true); }
    QList<QColor> geekblueDark() const { return palette(QStringLiteral("geekblue"), true); }
    QList<QColor> goldDark() const { return palette(QStringLiteral("gold"), true); }
    QList<QColor> limeDark() const { return palette(QStringLiteral("lime"), true); }
    QList<QColor> greyDark() const { return palette(QStringLiteral("grey"), true); }
};
