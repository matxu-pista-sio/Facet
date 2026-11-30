// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Compares AntThemeEngine with antd: every AntToken property against
// theme.getDesignToken() for several seeds, and Colors.generate() / the preset
// palettes against @ant-design/colors. Fixtures: tools/gen_ant_tokens.mjs.
#include "antcolors.h"
#include "anttoken.h"

#include <QtCore/qdir.h>
#include <QtCore/qfile.h>
#include <QtCore/qjsonarray.h>
#include <QtCore/qjsondocument.h>
#include <QtCore/qjsonobject.h>
#include <QtCore/qmetaobject.h>
#include <QtTest/qtest.h>

using namespace Qt::StringLiterals;

namespace {

QJsonObject loadJson(const QString &fileName)
{
    QFile file(QStringLiteral(FACET_ANT_FIXTURES) + u'/' + fileName);
    if (!file.open(QIODevice::ReadOnly))
        qFatal("cannot open fixture %s", qPrintable(file.fileName()));
    return QJsonDocument::fromJson(file.readAll()).object();
}

AntSeed seedFrom(const QJsonObject &json)
{
    AntSeed seed;
    seed.colorPrimary = QColor::fromString(json["colorPrimary"_L1].toString());
    seed.colorSuccess = QColor::fromString(json["colorSuccess"_L1].toString());
    seed.colorWarning = QColor::fromString(json["colorWarning"_L1].toString());
    seed.colorError = QColor::fromString(json["colorError"_L1].toString());
    seed.colorInfo = QColor::fromString(json["colorInfo"_L1].toString());
    seed.borderRadius = json["borderRadius"_L1].toInt();
    seed.fontSize = json["fontSize"_L1].toInt();
    seed.controlHeight = json["controlHeight"_L1].toInt();
    seed.dark = json["dark"_L1].toBool();
    seed.compact = json["compact"_L1].toBool();
    return seed;
}

QString describe(const QColor &c)
{
    return u"rgba(%1,%2,%3,%4)"_s.arg(c.red()).arg(c.green()).arg(c.blue()).arg(c.alphaF());
}

QString describe(const QJsonArray &rgba)
{
    return u"rgba(%1,%2,%3,%4)"_s.arg(rgba[0].toDouble()).arg(rgba[1].toDouble())
        .arg(rgba[2].toDouble()).arg(rgba[3].toDouble());
}

// Within 1/255 per channel and 0.005 alpha.
bool sameColor(const QColor &actual, const QJsonArray &expected)
{
    return expected.size() == 4 && std::abs(actual.red() - expected[0].toDouble()) <= 1
        && std::abs(actual.green() - expected[1].toDouble()) <= 1
        && std::abs(actual.blue() - expected[2].toDouble()) <= 1
        && std::abs(actual.alphaF() - expected[3].toDouble()) <= 0.005;
}

// Returns an empty string when `value` (an AntToken property) matches the
// fixture value of `kind`, otherwise a description of the difference.
QString mismatch(const QString &kind, const QVariant &value, const QJsonValue &expected)
{
    if (kind == "color"_L1) {
        if (value.metaType() != QMetaType::fromType<QColor>())
            return u"not a QColor"_s;
        const QColor c = value.value<QColor>();
        return sameColor(c, expected.toArray()) ? QString()
                                                : describe(c) + " != "_L1 + describe(expected.toArray());
    }
    if (kind == "int"_L1 || kind == "duration"_L1) {
        if (value.metaType() != QMetaType::fromType<int>())
            return u"not an int"_s;
        return value.toInt() == expected.toInt() && expected.toDouble() == expected.toInt()
            ? QString() : u"%1 != %2"_s.arg(value.toInt()).arg(expected.toDouble());
    }
    if (kind == "real"_L1) {
        if (value.metaType() != QMetaType::fromType<qreal>())
            return u"not a qreal"_s;
        return value.toDouble() == expected.toDouble()
            ? QString() : u"%1 != %2"_s.arg(value.toDouble(), 0, 'g', 17).arg(expected.toDouble(), 0, 'g', 17);
    }
    if (kind == "bezier"_L1) {
        const QList<qreal> list = value.value<QList<qreal>>();
        const QJsonArray e = expected.toArray();
        if (list.size() != e.size())
            return u"bezier size %1 != %2"_s.arg(list.size()).arg(e.size());
        for (qsizetype i = 0; i < list.size(); ++i) {
            if (list[i] != e[i].toDouble())
                return u"bezier[%1] %2 != %3"_s.arg(i).arg(list[i]).arg(e[i].toDouble());
        }
        return {};
    }
    if (kind == "shadow"_L1) {
        const QVariantList layers = value.toList();
        const QJsonArray e = expected.toArray();
        if (layers.size() != e.size())
            return u"%1 layers != %2"_s.arg(layers.size()).arg(e.size());
        for (qsizetype i = 0; i < layers.size(); ++i) {
            const QVariantMap l = layers[i].toMap();
            const QJsonObject x = e[i].toObject();
            for (const char *field : { "x", "y", "blur", "spread" }) {
                const QString f = QString::fromLatin1(field);
                if (l.value(f).toDouble() != x[f].toDouble())
                    return u"layer %1 %2: %3 != %4"_s.arg(i).arg(f).arg(l.value(f).toDouble()).arg(x[f].toDouble());
            }
            if (l.value(u"inset"_s).toBool() != x["inset"_L1].toBool())
                return u"layer %1 inset differs"_s.arg(i);
            const QColor c = l.value(u"color"_s).value<QColor>();
            if (!sameColor(c, x["color"_L1].toArray()))
                return u"layer %1 color %2 != %3"_s.arg(i).arg(describe(c), describe(x["color"_L1].toArray()));
        }
        return {};
    }
    if (kind == "string"_L1) {
        if (value.metaType() != QMetaType::fromType<QString>())
            return u"not a QString"_s;
        return value.toString() == expected.toString()
            ? QString() : u"\"%1\" != \"%2\""_s.arg(value.toString(), expected.toString());
    }
    if (kind == "bool"_L1) {
        if (value.metaType() != QMetaType::fromType<bool>())
            return u"not a bool"_s;
        return value.toBool() == expected.toBool() ? QString() : u"bool differs"_s;
    }
    return u"unknown kind "_s + kind;
}

QStringList hexList(const QList<QColor> &colors)
{
    QStringList list;
    for (const QColor &c : colors)
        list.append(c.name(QColor::HexRgb));
    return list;
}

QStringList hexList(const QJsonArray &colors)
{
    QStringList list;
    for (const QJsonValue &c : colors)
        list.append(c.toString().toLower());
    return list;
}

} // namespace

class tst_AntTokens : public QObject
{
    Q_OBJECT

private slots:
    void tokenListMatchesAntd();
    void tokens_data();
    void tokens();
    void tokensAreShared();
    void generate_data();
    void generate();
    void presets();

private:
    QJsonObject m_types = loadJson(u"types.json"_s)["types"_L1].toObject();
};

void tst_AntTokens::tokenListMatchesAntd()
{
    QStringList properties;
    const QMetaObject &mo = AntToken::staticMetaObject;
    for (int i = mo.propertyOffset(); i < mo.propertyCount(); ++i)
        properties.append(QString::fromLatin1(mo.property(i).name()));
    properties.removeOne(u"dark"_s);
    properties.removeOne(u"compact"_s);
    properties.sort();
    QStringList antd = m_types.keys();
    antd.sort();
    QCOMPARE(properties, antd);
    QCOMPARE(properties.size(), 406);
}

void tst_AntTokens::tokens_data()
{
    QTest::addColumn<QString>("fixture");
    const QStringList files = QDir(QStringLiteral(FACET_ANT_FIXTURES))
                                  .entryList({ u"tokens-*.json"_s }, QDir::Files, QDir::Name);
    QVERIFY(files.size() >= 8);
    for (const QString &file : files)
        QTest::newRow(qPrintable(file)) << file;
}

void tst_AntTokens::tokens()
{
    QFETCH(QString, fixture);
    const QJsonObject json = loadJson(fixture);
    const AntSeed seed = seedFrom(json["seed"_L1].toObject());
    const AntToken *token = AntToken::get(seed);
    QVERIFY(token);
    QCOMPARE(token->dark(), seed.dark);
    QCOMPARE(token->compact(), seed.compact);

    const QJsonObject expected = json["tokens"_L1].toObject();
    QStringList problems;
    for (auto it = expected.begin(); it != expected.end(); ++it) {
        const QString kind = m_types[it.key()].toString();
        const int index = token->metaObject()->indexOfProperty(it.key().toLatin1().constData());
        if (index < 0) {
            problems.append(it.key() + ": missing property"_L1);
            continue;
        }
        const QVariant value = token->metaObject()->property(index).read(token);
        const QString why = mismatch(kind, value, it.value());
        if (!why.isEmpty())
            problems.append(it.key() + ": "_L1 + why);
    }
    QVERIFY2(problems.isEmpty(), qPrintable(u"\n  "_s + problems.join(u"\n  "_s)));
}

void tst_AntTokens::tokensAreShared()
{
    AntSeed a;
    AntSeed b;
    QCOMPARE(AntToken::get(a), AntToken::get(b));
    b.colorPrimary = QColor(0x00, 0xb9, 0x6b);
    QVERIFY(AntToken::get(a) != AntToken::get(b));
    QCOMPARE(AntToken::get(b)->colorPrimary(), QColor(0x00, 0xb9, 0x6b));
    b = a;
    b.dark = true;
    QVERIFY(AntToken::get(b)->dark());
    QCOMPARE(AntToken::get(b)->colorBgContainer(), QColor(0x14, 0x14, 0x14));
}

void tst_AntTokens::generate_data()
{
    QTest::addColumn<QString>("color");
    QTest::addColumn<bool>("dark");
    QTest::addColumn<QString>("background");
    QTest::addColumn<QStringList>("expected");
    const QJsonArray cases = loadJson(u"palettes.json"_s)["generate"_L1].toArray();
    QVERIFY(!cases.isEmpty());
    for (const QJsonValue &v : cases) {
        const QJsonObject c = v.toObject();
        const QString color = c["color"_L1].toString();
        const bool dark = c["dark"_L1].toBool();
        const QString background = c["background"_L1].toString();
        QTest::addRow("%s %s %s", qPrintable(color), dark ? "dark" : "light", qPrintable(background))
            << color << dark << background << hexList(c["result"_L1].toArray());
    }
}

void tst_AntTokens::generate()
{
    QFETCH(QString, color);
    QFETCH(bool, dark);
    QFETCH(QString, background);
    QFETCH(QStringList, expected);
    AntColors colors;
    const QColor bg = background.isEmpty() ? QColor() : QColor::fromString(background);
    QCOMPARE(hexList(colors.generate(QColor::fromString(color), dark, bg)), expected);
}

void tst_AntTokens::presets()
{
    const QJsonObject json = loadJson(u"palettes.json"_s);
    AntColors colors;
    QStringList names;
    for (const QJsonValue &n : json["presetNames"_L1].toArray())
        names.append(n.toString());
    QCOMPARE(colors.presetNames(), names);
    for (const QString &name : std::as_const(names)) {
        const QStringList light = hexList(json["presets"_L1].toObject()[name].toArray());
        const QStringList dark = hexList(json["presetsDark"_L1].toObject()[name].toArray());
        QCOMPARE(hexList(colors.palette(name)), light);
        QCOMPARE(hexList(colors.palette(name, true)), dark);
        // and through the QML properties (Colors.blue, Colors.blueDark)
        QCOMPARE(hexList(colors.property(name.toLatin1().constData()).value<QList<QColor>>()), light);
        QCOMPARE(hexList(colors.property((name + "Dark"_L1).toLatin1().constData()).value<QList<QColor>>()), dark);
    }
}

QTEST_GUILESS_MAIN(tst_AntTokens)
#include "tst_ant_tokens.moc"
