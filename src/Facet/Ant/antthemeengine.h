// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// AntThemeEngine: a C++ port of Ant Design's theme derivation (antd 6.7.2,
// theme/themes/{default,dark,compact,shared}, theme/util/alias) and of
// @ant-design/colors' generate(), built on a port of @ant-design/fast-color.
//
// The port keeps antd's arithmetic step by step (including its rounding and
// the HSV saturation it feeds into HSL darken/lighten), so the results match
// antd exactly; tests/ant_tokens checks every token against antd's output.
#pragma once

#include <QtCore/qhash.h>
#include <QtCore/qlist.h>
#include <QtCore/qstring.h>
#include <QtCore/qvariant.h>
#include <QtGui/qcolor.h>

struct AntSeed;

namespace AntThemeEngine {

// A color the way @ant-design/fast-color holds it: 0-255 channels and a 0-1
// alpha, all doubles.
struct Rgba
{
    double r = 0;
    double g = 0;
    double b = 0;
    double a = 1;
};

struct ShadowLayer
{
    double x = 0;
    double y = 0;
    double blur = 0;
    double spread = 0;
    Rgba color;
    bool inset = false;
};

// One token value, as antd computes it.
struct Value
{
    enum Kind { Empty, Number, Bool, String, Color, Duration, Bezier, Shadow };
    Kind kind = Empty;
    double number = 0;          // Number; Duration in seconds
    bool boolean = false;
    QString string;
    Rgba color;
    QList<double> bezier;
    QList<ShadowLayer> shadow;
};

// The alias token set for one seed (antd's theme.getDesignToken()).
class TokenSet
{
public:
    QHash<QString, Value> values;

    // Typed readers used by AntToken; a missing or mistyped token logs a
    // warning and returns a default value.
    QColor color(const QString &name) const;
    int integer(const QString &name) const;
    qreal real(const QString &name) const;
    int durationMs(const QString &name) const;
    QList<qreal> bezier(const QString &name) const;
    QVariantList shadows(const QString &name) const;
    QString string(const QString &name) const;
    bool boolean(const QString &name) const;

private:
    const Value *find(const QString &name, Value::Kind kind) const;
};

// Runs antd's algorithms (default, plus dark and/or compact) on `seed`.
TokenSet derive(const AntSeed &seed);

// @ant-design/colors generate(): the 10-step palette of `color`. With `dark`,
// the dark-theme palette blended over `background` (default #141414).
QList<QColor> generate(const QColor &color, bool dark = false,
                       const QColor &background = QColor());

} // namespace AntThemeEngine
